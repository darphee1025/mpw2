"""Check the user register controls the DADC clock at the chip interface."""
import cocotb
from cocotb.triggers import RisingEdge, Timer, with_timeout
from cocotb.result import SimTimeoutError
from cocotb.utils import get_sim_time

from tb.chip_env import initialize
from tb.spi_bfm import page1, read, write


async def clock_period_ps(dut):
    await with_timeout(RisingEdge(dut.D2A_DADC_CLK_VDD1P8V), 2, 'us')
    start = get_sim_time(unit='ps')
    await with_timeout(RisingEdge(dut.D2A_DADC_CLK_VDD1P8V), 2, 'us')
    return get_sim_time(unit='ps') - start


async def check_clock_stopped(dut):
    await Timer(1, unit='us')
    assert int(dut.D2A_DADC_CLK_VDD1P8V.value) == 0, 'disabled DADC clock must be low'
    try:
        await with_timeout(RisingEdge(dut.D2A_DADC_CLK_VDD1P8V), 1, 'us')
    except SimTimeoutError:
        return
    raise AssertionError('disabled DADC clock had a rising edge')


@cocotb.test()
async def test_dadc_clk_select(dut):
    dut._log.info('Check user 0x12[7] gates and 0x35[1:0] selects the DADC clock')
    await initialize(dut)
    await page1(dut)
    assert (await read(dut, 0x12) & 0x80) == 0, 'DADC enable reset value must be zero'
    await check_clock_stopped(dut)
    for selection, divisor in enumerate((1, 2, 4, 8)):
        await write(dut, 0x12, 0x00)
        await check_clock_stopped(dut)
        dut._log.info('Write user 0x35 = 0x%02x; expect divide by %d', selection, divisor)
        await write(dut, 0x35, selection)
        actual = await read(dut, 0x35)
        assert actual == selection, f'user 0x35: expected {selection}, got {actual}'
        await write(dut, 0x12, 0x80)
        assert (await read(dut, 0x12) & 0x80) != 0, 'DADC enable write did not stick'
        await Timer(1, unit='us')
        period = await clock_period_ps(dut)
        expected = 35720 * divisor
        dut._log.info('selection=%d period=%d ps expected=%d ps', selection, period, expected)
        assert period == expected, f'selection {selection}: expected {expected} ps, got {period} ps'
    await write(dut, 0x12, 0x00)
    await check_clock_stopped(dut)
    dut._log.info('PASS: reset, disable, re-enable and all four DADC clock divisors')
