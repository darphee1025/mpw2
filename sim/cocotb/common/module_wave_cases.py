"""Run and archive independently selectable module waveform cases."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

from common.run_output import run_with_log
from common.wave_archive import archive_artifacts, git_provenance, replace_relative_link


def main(available, test_module, arguments=None):
    selected = (sys.argv[1:] if arguments is None else arguments) or available
    if any(name not in available for name in selected):
        raise SystemExit('Invalid CASE; use one of: ' + ', '.join(available))
    stamp = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
    build = f'sim_build_wave/{stamp}'
    wave, result = Path('dump.vcd'), Path('results_wave.xml')
    if wave.exists() or result.exists():
        raise SystemExit('dump.vcd or results_wave.xml already exists; archive it before running wave cases')
    overall = 0
    for case in selected:
        root = Path('results/module/waves') / case
        archive = root / 'verilator' / stamp
        archive.mkdir(parents=True, exist_ok=False)
        command = ['make', 'sim', 'VERILATOR_TRACE=1', f'SIM_BUILD={build}',
                   'COCOTB_RESULTS_FILE=results_wave.xml']
        env = dict(os.environ)
        env['COCOTB_TEST_FILTER'] = rf'^{re.escape(test_module)}\.{re.escape(case)}$'
        print(f'Running {case} (verilator); live log: {archive / "simulation.log"}', flush=True)
        with (archive / 'simulation.log').open('w') as log:
            returncode = run_with_log(command, log, env=env)
        missing = archive_artifacts(archive, ((wave, 'dump.vcd'), (result, 'results.xml')))
        status, sim_time, seed = 'FAIL', None, env.get('COCOTB_RANDOM_SEED')
        try:
            xml = ET.parse(archive / 'results.xml')
            cases = xml.findall('.//testcase')
            props = [{p.get('name'): p.get('value') for p in c.findall('./properties/property')} for c in cases]
            sim_time = sum(float(p.get('sim_time_duration', 0)) for p in props)
            if not seed and props:
                seed = props[0].get('random_seed')
            if (returncode == 0 and len(cases) == 1 and cases[0].get('name') == case
                    and all(cases[0].find(tag) is None for tag in ('failure', 'error', 'skipped'))
                    and not missing):
                status = 'PASS'
        except (FileNotFoundError, ET.ParseError, ValueError):
            pass
        commit, dirty = git_provenance()
        metadata = {'case': case, 'simulator': 'verilator',
                    'invocation': 'make wave' if len(selected) > 1 else f'make wave-case CASE={case}',
                    'command': command, 'command_exit_code': returncode, 'result': status, 'seed': seed,
                    'simulation_time_ns': sim_time, 'git_commit': commit, 'dirty_worktree': dirty,
                    'waveform': 'dump.vcd' if 'dump.vcd' not in missing else None,
                    'missing_artifacts': missing}
        (archive / 'run.json').write_text(json.dumps(metadata, indent=2) + '\n')
        for name in ('latest', 'latest-verilator'):
            try:
                replace_relative_link(root / name, archive)
            except FileExistsError as error:
                print(error, file=sys.stderr)
        print(f'{case}: {status}: {archive}; missing={missing}', flush=True)
        if returncode != 0:
            overall = returncode
        elif status != 'PASS' and overall == 0:
            overall = 1
    return overall
