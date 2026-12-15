"""Chip OTP ECC/CRC scenario page2_crc_error."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page2_crc_error(dut):
    await check_ecc(dut, 2, True, 'crc_bit')
