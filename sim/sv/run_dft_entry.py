"""Compile and run independent SPI DFT entry checks; retain every failure."""
import json
import resource
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CASES = ("scan_mode", "scan_fast", "iddq_en", "pll_bypass")
selected = sys.argv[1:] or list(CASES)
if any(case not in CASES for case in selected):
    raise SystemExit("Usage: python sim/sv/run_dft_entry.py [scan_mode|scan_fast|iddq_en|pll_bypass ...]")
stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
out = ROOT / "sim/results/dft_entry" / stamp
build = out / "build"
out.mkdir(parents=True)
resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
command = ["verilator", "--binary", "--timing", "-Wno-fatal", "--top-module",
           "tb_lbist_spi_integration", "--Mdir", str(build), "-f", "filelist/dig_top.f",
           "sim/sv/tb_lbist_spi_integration.sv"]
with (out / "build.log").open("w") as log:
    compiled = subprocess.run(command, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)
if compiled.returncode:
    print(f"Build FAIL: {out / 'build.log'}", flush=True)
    sys.exit(compiled.returncode)
results = {}
for case in selected:
    command = [str(build / "Vtb_lbist_spi_integration"), f"+DFT_MODE={case}"]
    with (out / f"{case}.log").open("w") as log:
        result = subprocess.run(command, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)
    results[case] = {"result": "PASS" if result.returncode == 0 else "FAIL", "returncode": result.returncode}
    print(f"{case}: {results[case]['result']} ({out / (case + '.log')})", flush=True)
(out / "summary.json").write_text(json.dumps(results, indent=2) + "\n")
sys.exit(int(any(item["result"] != "PASS" for item in results.values())))
