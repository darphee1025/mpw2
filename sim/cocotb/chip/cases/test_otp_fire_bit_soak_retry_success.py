"""Chip OTP FIRE bit retry_success."""
import cocotb
from cases.scenarios.otp_retry_cases import retry_case


@cocotb.test()
async def test_otp_fire_bit_soak_retry_success(dut):
    await retry_case(dut, byte_mode=False, succeeds=True)
