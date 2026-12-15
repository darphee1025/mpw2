"""Chip OTP ECC/CRC scenario page2_correct."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page2_correct(dut):
    await check_ecc(dut, 2, True, 'single_bit')
