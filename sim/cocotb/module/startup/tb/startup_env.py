"""Reusable module verification fixtures, drivers and monitors."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer


async def cycle(dut, count=1):
    for _ in range(count):
        await RisingEdge(dut.clk)
        await Timer(2, unit="ns")

async def setup(dut, config):
    dut.por_n.value = 0
    dut.scan_mode.value = 0
    dut.scan_rst_n.value = 0
    dut.otp_done.value = 0
    dut.lbist_cfg.value = config
    dut.engine_done.value = 0
    dut.engine_fail.value = 0
    cocotb.start_soon(Clock(dut.clk, 35.72, unit="ns").start())
    await cycle(dut, 3)
    await FallingEdge(dut.clk)
    dut.por_n.value = 1
    for _ in range(60):
        await cycle(dut)
        if int(dut.sys_rst_n.value):
            break
    assert int(dut.sys_rst_n.value), "startup-domain reset failed to release"
    await cycle(dut, 5)
    assert not int(dut.core_rst_n.value), "core released before OTP load"
    assert int(dut.lbist_parity_ok.value) and not int(dut.lbist_st_err.value), "LBIST controller falsely reported FSM error"

async def wait_until(dut, signal, limit, label):
    for _ in range(limit):
        await cycle(dut)
        if int(signal.value):
            return
    raise AssertionError(f"timed out waiting for {label} after {limit} clocks")
