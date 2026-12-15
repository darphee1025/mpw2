"""Interrupt the chip's automatic OTP load using the VRRUV input."""
import cocotb
from cocotb.triggers import Timer

from tb.chip_env import initialize, startup
from tb.spi_bfm import read


@cocotb.test()
async def test_otp_por_vrruv_interrupt(dut):
    dut._log.info('OTP POR: interrupt automatic load and verify restart')
    await initialize(dut, complete=False)
    for _ in range(250):
        await Timer(1, unit='us')
        if int(dut.D2A_OTP_SEL_VDD1P8V.value):
            break
    else:
        raise AssertionError('automatic OTP load did not start within 250 us')
    assert not int(dut.dbg_otp_done.value), 'OTP POR already complete before interruption'
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 1
    await Timer(20, unit='us')
    assert not int(dut.dbg_otp_done.value), 'interrupted OTP load must not complete'
    assert not int(dut.dbg_otp_image_valid.value), 'interrupted image must not be valid'
    assert not int(dut.dbg_core_rst_n.value), 'core released after interrupted load'
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'OTP load did not stop under VRRUV'
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 0
    await Timer(50, unit='us')
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'reload started before renewed qualification'
    await startup(dut)
    page = await read(dut, 0x7c)
    assert page == 0x05, f'expected Page1 valid and CRC passed after retry, got {page:02x}'
    dut._log.info('PASS: mid-load VRRUV aborted and restarted a CRC-clean image')
