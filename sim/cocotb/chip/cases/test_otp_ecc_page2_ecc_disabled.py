"""Chip OTP ECC/CRC scenario page2_ecc_disabled."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page2_ecc_disabled(dut):
    await check_ecc(dut, 2, False, 'nominal')
