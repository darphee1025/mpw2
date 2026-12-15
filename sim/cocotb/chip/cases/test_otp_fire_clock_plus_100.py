"""Observe short FIRE and retry widths at +100% clock offset."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_write, set_programmability, monitor_program_pulses


@cocotb.test()
async def test_otp_fire_clock_plus_100(dut):
    dut._log.info('OTP FIRE: +100%% system clock, intentionally outside timing range')
    await initialize(dut, vpp=1, clk_period_ns=17.86)
    await factory(dut, True)
    await set_programmability(dut, False)
    await otp_write(dut, 0x04, 0xa4)
    await otp_write(dut, 0x09, 0)
    pulses = []
    monitor = cocotb.start_soon(monitor_program_pulses(dut, pulses))
    try:
        await otp_write(dut, 0x07, 0x10)
        for _ in range(1000):
            if len(pulses) >= 2:
                break
            await Timer(1, unit='us')
    finally:
        monitor.cancel()
    assert len(pulses) >= 2, f'initial and soak pulses not observed: {pulses}'
    assert 54000 < pulses[0][2] < 56000, f'unexpected initial pulse width {pulses[0]}'
    assert 219000 < pulses[1][2] < 221000, f'unexpected soak pulse width {pulses[1]}'
    dut._log.info('Observed expected out-of-range pulse widths %.2f ns and %.2f ns; not a timing pass',
                  pulses[0][2], pulses[1][2])
