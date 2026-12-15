"""Chip OTP FIRE bit max_failure."""
import cocotb
from cases.scenarios.otp_retry_cases import retry_case


@cocotb.test()
async def test_otp_fire_bit_soak_max_failure(dut):
    await retry_case(dut, byte_mode=False, succeeds=False)
