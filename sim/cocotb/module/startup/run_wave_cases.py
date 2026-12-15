"""Archive each independently selectable module case."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from common.module_wave_cases import main

CASES = ["test_skip_and_repeat_por", "test_lbist_pass", "test_lbist_fail", "test_lbist_timeout", "test_scan_override"]

if __name__ == "__main__":
    raise SystemExit(main(CASES, "test_startup"))
