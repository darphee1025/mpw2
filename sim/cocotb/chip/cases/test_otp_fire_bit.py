"""Program one blank Page2 bit through chip SPI and read it back."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, run_command, read_physical, monitor_program_pulses


@cocotb.test()
async def test_otp_fire_bit(dut):
    dut._log.info('OTP FIRE_BIT: factory SPI control, macro pulse and readback')
    await initialize(dut, vpp=1)
    await factory(dut, True)
    address, bit = 0xa0, 3  # Page2 is outside the current Page1 startup image.
    assert await read_physical(dut, address) == 0, 'selected test bit was not blank'
    await otp_write(dut, 0x04, address)
    await otp_write(dut, 0x09, bit)
    pulses = []
    monitor = cocotb.start_soon(monitor_program_pulses(dut, pulses))
    try:
        state = await run_command(dut, 0x10)
    finally:
        monitor.cancel()
    assert (state & 0x18) == 0x18, f'FIRE_BIT did not pass: {state:02x}'
    assert await otp_read(dut, 0x0d) == 0, 'FIRE_BIT error code is nonzero'
    assert [(a, d) for a, d, _ in pulses] == [(address, 1 << bit)], f'unexpected FIRE_BIT pulses: {pulses}'
    assert pulses[0][2] >= 100000, f'program pulse shorter than model minimum: {pulses}'
    assert not int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'VPP request remained high after FIRE'
    assert await read_physical(dut, address) == 1 << bit, 'FIRE_BIT macro readback mismatch'
    dut._log.info('PASS: FIRE_BIT address=%02x bit=%d', address, bit)
