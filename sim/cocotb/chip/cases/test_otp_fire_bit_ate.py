"""Exercise chip ATE manual programming and factory-mode WE/VPP gating."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_write, read_physical


@cocotb.test()
async def test_otp_fire_bit_ate(dut):
    dut._log.info('OTP ATE: factory gating, manual program pulse and SPI readback')
    await initialize(dut, vpp=1)
    await factory(dut, True)
    address, data = 0xa2, 0x08
    assert await read_physical(dut, address) == 0, 'ATE test byte was not blank'
    await otp_write(dut, 0x04, address)
    await otp_write(dut, 0x05, data)
    await otp_write(dut, 0x00, 1)
    await otp_write(dut, 0x01, 3)
    assert int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'factory manual VPP request not asserted'
    await factory(dut, False)
    dut.A2D_OTP_SEL_VDD1P8V.value = 1
    dut.A2D_OTP_WE_VDD1P8V.value = 1
    await Timer(200, unit='ns')
    assert not int(dut.dbg_otp_macro_we.value), 'manual macro WE active without factory permission'
    assert not int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'manual VPP active without factory permission'
    dut.A2D_OTP_WE_VDD1P8V.value = 0
    dut.A2D_OTP_SEL_VDD1P8V.value = 0
    await factory(dut, True)
    dut.A2D_OTP_SEL_VDD1P8V.value = 1
    dut.A2D_OTP_WE_VDD1P8V.value = 1
    await Timer(200, unit='ns')
    assert int(dut.dbg_otp_macro_we.value) and int(dut.D2A_OTP_VPP_EN_VDD1P8V.value)
    dut.A2D_OTP_CK_VDD1P8V.value = 1
    await Timer(100100, unit='ns')
    dut.A2D_OTP_CK_VDD1P8V.value = 0
    await Timer(200, unit='ns')
    dut.A2D_OTP_SEL_VDD1P8V.value = 0
    dut.A2D_OTP_WE_VDD1P8V.value = 0
    await otp_write(dut, 0x00, 0)
    await otp_write(dut, 0x01, 0)
    assert await read_physical(dut, address) == data, 'ATE FIRE bit readback mismatch'
    dut._log.info('PASS: unauthorized ATE WE/VPP blocked and authorized bit programmed')
