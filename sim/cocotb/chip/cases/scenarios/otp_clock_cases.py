"""Chip POR qualification with fixed clock offsets from 28 MHz."""
import math
from cocotb.triggers import RisingEdge, with_timeout
from cocotb.utils import get_sim_time
from tb.chip_env import initialize, startup
from tb.otp_bfm import otp_read


async def check_offset(dut, offset):
    target_hz = 28_000_000 * (1 + offset / 100)
    period_ps = math.ceil((1e12 / target_hz) / 20) * 20
    period_ns = period_ps / 1000
    dut._log.info('OTP POR clock offset=%+d%% period=%d ps', offset, period_ps)
    await initialize(dut, complete=False, clk_period_ns=period_ns)
    start = float(get_sim_time(unit='ns'))
    await with_timeout(RisingEdge(dut.D2A_OTP_SEL_VDD1P8V), 1200, 'us')
    elapsed = float(get_sim_time(unit='ns')) - start
    assert 4100 * period_ns <= elapsed <= 4400 * period_ns, f'qualification {elapsed:.2f} ns at {offset:+d}%'
    if offset > 50:
        assert elapsed < 100000, f'{offset:+d}% expected sub-100us observation, got {elapsed:.2f} ns'
    elif offset == -60:
        assert elapsed > 300000, f'-60% expected >300us observation, got {elapsed:.2f} ns'
    else:
        assert elapsed >= 100000, f'qualification under 100us at {offset:+d}%: {elapsed:.2f} ns'
    await startup(dut, timeout_us=12000)
    # Slow SPI in low-system-clock cases so the CDC path has several sys cycles.
    page = await otp_read(dut, 0x12, half_period_ns=250, gap_ns=5000)
    assert page == 0x05, f'Page1 status {page:02x} at clock offset {offset:+d}%'
    dut._log.info('PASS: offset=%+d%% qualification=%.2f us Page1 status=%02x', offset, elapsed / 1000, page)
