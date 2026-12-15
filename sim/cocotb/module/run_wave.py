"""Run one cocotb suite with tracing and archive its exact run artifacts."""
import json
import os
from pathlib import Path
import sys
from datetime import datetime, timezone
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common.run_output import run_with_log
from common.wave_archive import archive_artifacts, git_provenance, replace_relative_link

scope = Path.cwd().name
root = Path('results/module/waves') / scope
archive = root / 'verilator' / datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
archive.mkdir(parents=True)
wave = Path('dump.vcd')
result_file = Path('results_wave.xml')
for path in (wave, result_file):
    if path.exists():
        path.unlink()
command = ['make', 'sim', 'VERILATOR_TRACE=1', 'SIM_BUILD=sim_build_wave',
           'COCOTB_RESULTS_FILE=results_wave.xml']
with (archive / 'simulation.log').open('w') as log:
    returncode = run_with_log(command, log)
missing = archive_artifacts(archive, ((wave, wave.name), (result_file, 'results.xml')))
result = 'FAIL'
sim_time = None
seed = os.environ.get('COCOTB_RANDOM_SEED')
try:
    doc = ET.parse(archive / 'results.xml')
    cases = doc.findall('.//testcase')
    properties = [{p.get('name'): p.get('value') for p in c.findall('./properties/property')} for c in cases]
    sim_time = sum(float(p.get('sim_time_duration', 0)) for p in properties)
    if not seed and properties:
        seed = properties[0].get('random_seed')
    if returncode == 0 and cases and not doc.findall('.//failure') and not doc.findall('.//error') and not missing:
        result = 'PASS'
except (FileNotFoundError, ET.ParseError, ValueError):
    pass
commit, dirty = git_provenance()
manifest = {'scope': scope, 'simulator': 'verilator', 'invocation': 'make wave',
            'command': command, 'command_exit_code': returncode, 'result': result,
            'seed': seed, 'simulation_time_ns': sim_time,
            'git_commit': commit, 'dirty_worktree': dirty, 'waveform': 'dump.vcd', 'missing_artifacts': missing}
(archive / 'run.json').write_text(json.dumps(manifest, indent=2) + '\n')
for name in ('latest', 'latest-verilator'):
    try:
        replace_relative_link(root / name, archive)
    except FileExistsError as error:
        print(error, file=sys.stderr)
print(f'{result}: {archive}; missing={missing}')
sys.exit(returncode if returncode else (0 if result == 'PASS' else 1))
