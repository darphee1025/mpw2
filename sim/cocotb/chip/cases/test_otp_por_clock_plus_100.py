"""Observe chip OTP POR qualification at +100% clock offset."""
import cocotb
from cases.scenarios.otp_clock_cases import check_offset


@cocotb.test()
async def test_otp_por_clock_plus_100(dut):
    await check_offset(dut, 100)
