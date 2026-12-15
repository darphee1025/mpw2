"""Archive each independently selectable module case."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from common.module_wave_cases import main

CASES = [
    "test_79803_defaults", "test_user_defaults", "test_79803_write_patterns",
    "test_79803_read_write_and_access", "test_user_read_write_and_access", "test_user_dadc_registers",
    "test_page_control_register_permissions", "test_bus_select_and_bank_isolation",
    "test_live_read_only_status",
    "test_reset_restores_defaults", "test_otp_defaults_and_register_rw",
    "test_otp_buffer_direct", "test_otp_buffer_indirect",
]

if __name__ == "__main__":
    raise SystemExit(main(CASES, "test_reg_banks"))
