"""Run all or one case and report XML-derived directed scenario coverage."""
import json
import os
import sys
from pathlib import Path
import xml.etree.ElementTree as ET

from tools.discover_cases import discover
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common.run_output import run_with_log

cases = discover()
selected = ([name for name in cases if name.startswith('test_otp_')]
            if sys.argv[1:] == ['--otp'] else (sys.argv[1:] or [
                'test_spi_rw_crc_reset', 'test_gate_safe_off', 'test_otp_buffer_write_reload']))
if any(name not in cases for name in selected) or len(selected) != len(set(selected)):
    raise SystemExit('Invalid CASE; use make list-cases')
out = Path(os.environ.get('FPGA_RESULTS_DIR', 'results'))
out.mkdir(parents=True, exist_ok=True)
xml = Path(os.environ.get('COCOTB_RESULTS_FILE', 'results.xml'))
xml.parent.mkdir(parents=True, exist_ok=True)
xml.unlink(missing_ok=True)
print(f'Running {len(selected)} FPGA case(s); live log: {out / "simulation.log"}', flush=True)
with (out / 'simulation.log').open('w', encoding='utf-8') as log:
    returncode = run_with_log(['make', 'sim', 'COCOTB_TEST_MODULES=' + ','.join(cases[name] for name in selected)], log)
passed = set()
try:
    tree = ET.parse(xml)
    for case in tree.findall('.//testcase'):
        if all(case.find(tag) is None for tag in ('failure', 'error', 'skipped')):
            passed.add(case.get('name'))
except (FileNotFoundError, ET.ParseError):
    pass
bins = {name: name in passed for name in selected}
data = {'scope': 'FPGA wrapper directed scenario coverage; not code coverage', 'hit': sum(bins.values()), 'total': len(bins), 'bins': bins}
(out / 'coverage.json').write_text(json.dumps(data, indent=2) + '\n')
(out / 'coverage.md').write_text('# FPGA wrapper directed scenario coverage\n\n' + f"Hit: {data['hit']}/{data['total']}\n\n| Case | Result |\n|---|---|\n" + ''.join(f"| {k} | {'PASS' if v else 'MISS'} |\n" for k, v in bins.items()))
print((out / 'coverage.md').read_text())
print(f'Detailed stimulus and simulator output: {out / "simulation.log"}')
raise SystemExit(returncode or (0 if all(bins.values()) else 1))
