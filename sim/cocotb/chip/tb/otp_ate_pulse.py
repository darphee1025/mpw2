"""Reusable manual ATE pulse driver and observation."""
import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer, with_timeout
from cocotb.utils import get_sim_time


async def pulse(dut, *, write, width_ns):
    dut.A2D_OTP_SEL_VDD1P8V.value = 1
    dut.A2D_OTP_WE_VDD1P8V.value = int(write)
    await Timer(200, unit='ns')
    assert int(dut.dbg_otp_macro_sel.value), 'ATE select did not reach macro'
    assert int(dut.dbg_otp_macro_we.value) == int(write), 'ATE WE mismatch at macro'
    async def observe_macro_pulse():
        await RisingEdge(dut.dbg_otp_macro_ck)
        start_ps = int(get_sim_time(unit='ps'))
        await FallingEdge(dut.dbg_otp_macro_ck)
        return int(get_sim_time(unit='ps')) - start_ps
    observer = cocotb.start_soon(observe_macro_pulse())
    await Timer(1, unit='ns')
    dut.A2D_OTP_CK_VDD1P8V.value = 1
    await Timer(width_ns, unit='ns')
    dut.A2D_OTP_CK_VDD1P8V.value = 0
    await Timer(200, unit='ns')
    dut.A2D_OTP_SEL_VDD1P8V.value = 0
    dut.A2D_OTP_WE_VDD1P8V.value = 0
    await Timer(10, unit='ns')
    elapsed_ps = await with_timeout(observer, 10, 'us')
    assert elapsed_ps == width_ns * 1000, f'ATE macro CK pulse width mismatch: {elapsed_ps} ps'
    return elapsed_ps

