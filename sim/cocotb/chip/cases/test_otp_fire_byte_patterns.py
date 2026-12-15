"""Program 00, 01, 5A, A5 and FF through chip SPI and read back."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, run_command, read_physical, monitor_program_pulses


@cocotb.test()
async def test_otp_fire_byte_patterns(dut):
    dut._log.info('OTP FIRE_BYTE: values 00, 01, 5A, A5 and FF')
    await initialize(dut, vpp=1)
    await factory(dut, True)
    for index, value in enumerate((0, 1, 0x5a, 0xa5, 0xff)):
        address = 0xc0 + index
        assert await read_physical(dut, address) == 0, f'byte {address:02x} not blank'
        await otp_write(dut, 0x04, address)
        await otp_write(dut, 0x05, value)
        pulses = []
        monitor = cocotb.start_soon(monitor_program_pulses(dut, pulses))
        try:
            state = await run_command(dut, 4)
        finally:
            monitor.cancel()
        expected = [(address, 1 << bit) for bit in range(7, -1, -1) if value & (1 << bit)]
        assert [(addr, data) for addr, data, _ in pulses] == expected, f'FIRE_BYTE {value:02x}: {pulses}'
        assert state & 0x18 == 0x18 and await otp_read(dut, 0x0d) == 0, f'FIRE_BYTE {value:02x} failed'
        assert await read_physical(dut, address) == value, f'FIRE_BYTE {value:02x} readback mismatch'
        dut._log.info('PASS FIRE_BYTE addr=%02x data=%02x pulses=%d', address, value, len(pulses))
