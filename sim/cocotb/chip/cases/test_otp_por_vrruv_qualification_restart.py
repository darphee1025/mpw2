"""Restart chip OTP qualification when VRRUV reasserts during its wait."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize, startup


@cocotb.test()
async def test_otp_por_vrruv_qualification_restart(dut):
    dut._log.info('OTP POR: reassert VRRUV during qualification')
    await initialize(dut, vrruv=1, complete=False)
    await Timer(20, unit='us')
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 0
    await Timer(70, unit='us')
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'OTP selected before qualification'
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 1
    await Timer(10, unit='us')
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 0
    await Timer(100, unit='us')
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'qualification did not restart after VRRUV'
    assert not int(dut.dbg_core_rst_n.value)
    await startup(dut)
    dut._log.info('PASS: qualification restarted, then valid OTP image and core released')
