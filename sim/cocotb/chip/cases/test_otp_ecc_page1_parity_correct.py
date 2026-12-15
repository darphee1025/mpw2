"""Chip OTP ECC/CRC scenario parity_correct."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page1_parity_correct(dut):
    await check_ecc(dut, 1, True, 'ecc_parity')
