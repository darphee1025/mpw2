"""Reusable module verification fixtures, drivers and monitors."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


def outputs(d):
    return {name: int(getattr(d, name).value) for name in (
        'loop_o', 'error_o', 'error_pulse_o', 'ok_pulse_o',
        'timeout_pulse_o', 'fault_pulse_o', 'fault_o',
        'cc_low_o', 'cc_mid_o', 'cc_high_o')}

async def start(d):
    cocotb.start_soon(Clock(d.clk_i, 35.72, unit='ns').start())
    await reset(d)

async def reset(d):
    await FallingEdge(d.clk_i)
    d.rst_n_i.value = 0
    d.enable_i.value = 0
    d.service_i.value = 0
    d.always_open_i.value = 0
    d.period_i.value = 0
    d.ratio_i.value = 0
    d.count_i.value = 0
    for _ in range(3): await RisingEdge(d.clk_i)
    await FallingEdge(d.clk_i)
    d.rst_n_i.value = 1
    await RisingEdge(d.clk_i)
    await Timer(2, unit='ns')

async def tick(d, **changes):
    await FallingEdge(d.clk_i)
    for name, value in changes.items(): getattr(d, name).value = value
    await Timer(2, unit='ns')
    before = outputs(d)
    await RisingEdge(d.clk_i)
    await Timer(2, unit='ns')
    return before, outputs(d)

async def configure(d, period=0, ratio=0, count=0, always_open=0):
    await reset(d)
    await tick(d, period_i=period, ratio_i=ratio, count_i=count, always_open_i=always_open)
    # First enabled edge advances elapsed window count from 0 to 1.
    await tick(d, enable_i=1)

async def advance(d, n):
    for _ in range(n): await tick(d)
