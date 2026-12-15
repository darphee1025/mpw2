"""Chip OTP ECC/CRC scenario block3_correct."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page1_block3_correct(dut):
    await check_ecc(dut, 1, True, 'single_bit_block3')
