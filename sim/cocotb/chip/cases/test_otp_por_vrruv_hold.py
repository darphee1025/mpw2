"""Hold and release OTP VRR undervoltage across chip startup."""
import cocotb
from cocotb.triggers import Timer

from tb.chip_env import initialize, startup
from tb.spi_bfm import read


@cocotb.test()
async def test_otp_por_vrruv_hold(dut):
    dut._log.info('OTP POR: assert VRR undervoltage through qualification')
    await initialize(dut, vrruv=1, complete=False)
    await Timer(150, unit='us')
    assert not int(dut.dbg_otp_done.value), 'OTP load must wait while VRRUV is active'
    assert not int(dut.dbg_core_rst_n.value), 'core must remain reset during VRRUV'
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'automatic OTP select active during VRRUV'
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 0
    await Timer(50, unit='us')
    assert not int(dut.dbg_otp_done.value), 'OTP load completed before qualification interval'
    assert not int(dut.dbg_core_rst_n.value), 'core released before OTP qualification'
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'automatic OTP select active before qualification'
    await startup(dut)
    image = await read(dut, 0x7a)
    assert image & 0x0b == 0x02, f'expected valid CRC-clean Page1 image, got {image:02x}'
    dut._log.info('PASS: undervoltage held POR and recovery loaded a valid image')
