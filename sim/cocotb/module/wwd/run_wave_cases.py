"""Archive each independently selectable module case."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from common.module_wave_cases import main

CASES = ["test_window_boundaries", "test_timeout_and_priority", "test_fault_recovery", "test_configuration_commit", "test_interval_counter", "test_disable_reset_and_reenable", "test_production_periods", "test_production_open_boundary", "test_random_reference"]

if __name__ == "__main__":
    raise SystemExit(main(CASES, "test_wwd"))
