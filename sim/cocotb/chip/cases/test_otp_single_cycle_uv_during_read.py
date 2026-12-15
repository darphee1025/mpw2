"""Observe a single-cycle VRRUV interruption during OTP POR read."""
import cocotb
from cocotb.triggers import FallingEdge, Timer
from tb.chip_env import initialize, startup


@cocotb.test()
async def test_otp_single_cycle_uv_during_read(dut):
    dut._log.info('OTP POR: one clock of VRRUV near macro read high phase')
    await initialize(dut, complete=False)
    for _ in range(5000):
        await FallingEdge(dut.A2D_CLK28M_VV1P8V)
        if int(dut.dbg_otp_fsm_state.value) == 1 and int(dut.dbg_otp_phase_done.value):
            break
    else:
        raise AssertionError('OTP read setup phase did not complete')
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 1
    await FallingEdge(dut.A2D_CLK28M_VV1P8V)
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 0
    seen_uv_high = False
    seen_held = False
    for _ in range(12):
        await FallingEdge(dut.A2D_CLK28M_VV1P8V)
        seen_uv_high |= int(dut.dbg_otp_fsm_state.value) == 3 and bool(int(dut.dbg_otp_load_uv.value))
        seen_held |= bool(int(dut.dbg_otp_load_fault.value))
        assert not int(dut.dbg_otp_done.value) and not int(dut.dbg_otp_image_valid.value)
    assert seen_uv_high and seen_held, 'UV was not retained during OTP read high'
    assert int(dut.dbg_otp_fsm_state.value) == 30 and int(dut.dbg_otp_load_index.value) == 0
    await startup(dut)
    dut._log.info('PASS: one-cycle VRRUV retained and POR load restarted')
