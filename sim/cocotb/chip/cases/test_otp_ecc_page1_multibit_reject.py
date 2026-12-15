"""Chip OTP ECC/CRC scenario page1_multibit_reject."""
import cocotb
from cases.scenarios.otp_ecc_cases import check_ecc


@cocotb.test()
async def test_otp_ecc_page1_multibit_reject(dut):
    await check_ecc(dut, 1, True, 'double_bit')
