"""Chip OTP FIRE byte max_failure."""
import cocotb
from cases.scenarios.otp_retry_cases import retry_case


@cocotb.test()
async def test_otp_fire_byte_soak_max_failure(dut):
    await retry_case(dut, byte_mode=True, succeeds=False)
