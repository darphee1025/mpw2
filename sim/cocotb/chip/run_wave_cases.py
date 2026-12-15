"""Run each case independently and archive matching waveform and evidence."""
import json
import os
from pathlib import Path
import sys
from datetime import datetime, timezone
import xml.etree.ElementTree as ET

from tools.discover_cases import discover
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common.run_output import run_with_log
from common.wave_archive import archive_artifacts, git_provenance, replace_relative_link

cases = discover()
selected = sys.argv[1:] or list(cases)
if any(case not in cases for case in selected) or len(set(selected)) != len(selected):
    raise SystemExit('Invalid CASE; use make list-cases')
sim = os.environ.get('SIM', 'verilator')
if sim not in ('verilator', 'vcs'):
    raise SystemExit(f'Unsupported simulator: {sim}')
root = Path('../../results/chip/waves').resolve()
stamp = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
build = f'sim_build_wave_{sim}/{stamp}'
wave = Path('dump.fsdb' if sim == 'vcs' else 'dump.vcd')
result = Path('results_wave.xml')
if wave.exists() or result.exists():
    raise SystemExit(f'{wave} or {result} exists; preserve it before running')
lock = Path('.chip_wave.lock')
try:
    lock_fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
except FileExistsError:
    raise SystemExit(f'{lock} exists; another waveform run may be active')
os.close(lock_fd)

overall = 0
try:
    for case in selected:
        archive = root / case / sim / stamp
        archive.mkdir(parents=True, exist_ok=False)
        command = ['make', 'sim', 'WAVES=1', f'SIM={sim}', f'SIM_BUILD={build}',
                   f'COCOTB_TEST_MODULES={cases[case]}', 'COCOTB_RESULTS_FILE=results_wave.xml']
        print(f'Running {case} ({sim}); live log: {archive / "simulation.log"}', flush=True)
        with (archive / 'simulation.log').open('w', encoding='utf-8') as log:
            returncode = run_with_log(command, log)
        missing = archive_artifacts(archive, ((wave, 'wave.fsdb' if sim == 'vcs' else 'wave.vcd'),
                                              (result, 'results.xml')))
        status, sim_time, seed = 'FAIL', None, os.environ.get('COCOTB_RANDOM_SEED')
        try:
            xml = ET.parse(archive / 'results.xml')
            tests = xml.findall('.//testcase')
            props = {p.get('name'): p.get('value') for p in tests[0].findall('./properties/property')} if tests else {}
            sim_time = props.get('sim_time_duration')
            seed = seed or props.get('random_seed')
            if (returncode == 0 and len(tests) == 1 and tests[0].get('name') == case
                    and all(tests[0].find(tag) is None for tag in ('failure', 'error', 'skipped')) and not missing):
                status = 'PASS'
        except (FileNotFoundError, ET.ParseError):
            pass
        commit, dirty = git_provenance()
        meta = {'case': case, 'simulator': sim, 'invocation': f'make wave-case CASE={case} SIM={sim}',
                'command': command, 'command_exit_code': returncode, 'result': status, 'seed': seed,
                'simulation_time_ns': sim_time, 'git_commit': commit,
                'dirty_worktree': dirty,
                'waveform': None if wave.name in missing else ('wave.fsdb' if sim == 'vcs' else 'wave.vcd'),
                'missing_artifacts': missing}
        (archive / 'run.json').write_text(json.dumps(meta, indent=2) + '\n')
        for parent in (Path('.').resolve(), root / case):
            for name in ('latest', f'latest-{sim}'):
                replace_relative_link(parent / name, archive)
        print(f'{case}: {status}: {archive}; missing={missing}', flush=True)
        if returncode != 0:
            overall = overall or returncode
        elif status != 'PASS':
            overall = overall or 1
finally:
    lock.unlink(missing_ok=True)
sys.exit(overall)
