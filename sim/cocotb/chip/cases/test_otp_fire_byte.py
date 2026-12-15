"""Program multiple bits in a blank Page2 byte through chip SPI."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, run_command, read_physical, monitor_program_pulses


@cocotb.test()
async def test_otp_fire_byte(dut):
    dut._log.info('OTP FIRE_BYTE: one-hot program pulses and macro readback')
    await initialize(dut, vpp=1)
    await factory(dut, True)
    address, data = 0xa1, 0x81
    assert await read_physical(dut, address) == 0, 'selected byte was not blank'
    await otp_write(dut, 0x04, address)
    await otp_write(dut, 0x05, data)
    pulses = []
    monitor = cocotb.start_soon(monitor_program_pulses(dut, pulses))
    try:
        state = await run_command(dut, 0x04)
    finally:
        monitor.cancel()
    assert (state & 0x18) == 0x18, f'FIRE_BYTE did not pass: {state:02x}'
    assert await otp_read(dut, 0x0d) == 0, 'FIRE_BYTE error code is nonzero'
    assert [(a, d) for a, d, _ in pulses] == [(address, 0x80), (address, 0x01)], f'unexpected FIRE_BYTE pulses: {pulses}'
    assert all(width >= 100000 for _, _, width in pulses), f'program pulse below model minimum: {pulses}'
    assert not int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'VPP request remained high after FIRE'
    assert await read_physical(dut, address) == data, 'FIRE_BYTE macro readback mismatch'
    dut._log.info('PASS: FIRE_BYTE address=%02x data=%02x', address, data)
