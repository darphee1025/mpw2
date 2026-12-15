"""Run one named cocotb case without overwriting the full regression result."""
import ast
from datetime import datetime, timezone
import os
from pathlib import Path
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

if len(sys.argv) != 2:
    raise SystemExit("Usage: make test-case CASE=test_otp_buffer_indirect")
case = sys.argv[1]
module = ast.parse(Path("cases/test_reg_banks.py").read_text())
cases = {node.name for node in module.body
         if isinstance(node, ast.AsyncFunctionDef) and node.name.startswith("test_")}
if case not in cases or case == "test_coverage_summary":
    raise SystemExit("Invalid CASE: " + case + "; valid cases: " + ", ".join(sorted(cases - {"test_coverage_summary"})))
stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
out = Path("results/single") / case / stamp
out.mkdir(parents=True)
result = out / "results.xml"
env = dict(os.environ)
env["COCOTB_TEST_FILTER"] = rf"^test_reg_banks\.{re.escape(case)}$"
command = ["make", "sim", f"COCOTB_RESULTS_FILE={result}"]
with (out / "simulation.log").open("w") as log:
    proc = subprocess.run(command, stdout=log, stderr=subprocess.STDOUT, env=env)
try:
    xml = ET.parse(result)
    rows = xml.findall(".//testcase")
    passed = proc.returncode == 0 and len(rows) == 1 and not xml.findall(".//failure") and not xml.findall(".//error")
except (FileNotFoundError, ET.ParseError):
    passed = False
print(f"{case}: {'PASS' if passed else 'FAIL'}; {out}")
sys.exit(proc.returncode if proc.returncode else (0 if passed else 1))
