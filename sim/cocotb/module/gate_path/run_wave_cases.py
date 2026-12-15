"""Archive each independently selectable module case."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from common.module_wave_cases import main

CASES = ["test_ih1_n_gh1", "test_ih2_n_gh2", "test_ih3_n_gh3", "test_il1_gl1", "test_il2_gl2", "test_il3_gl3"]

if __name__ == "__main__":
    raise SystemExit(main(CASES, "test_gate_path"))
