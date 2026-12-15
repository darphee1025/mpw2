"""Chip OTP ECC/CRC scenario page1_ecc_disabled_error."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page1_ecc_disabled_error(dut):
    await check_ecc(dut, 1, False, 'data_error')
