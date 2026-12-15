"""Chip OTP POR qualification at -20% clock offset."""
import cocotb
from cases.scenarios.otp_clock_cases import check_offset


@cocotb.test()
async def test_otp_por_clock_minus_20(dut):
    await check_offset(dut, -20)
