"""Program representative bit positions through chip SPI."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, run_command, read_physical, monitor_program_pulses


@cocotb.test()
async def test_otp_fire_bit_positions(dut):
    dut._log.info('OTP FIRE_BIT: bit positions 0, 1, 3, 5 and 7')
    await initialize(dut, vpp=1)
    await factory(dut, True)
    for index, bit in enumerate((0, 1, 3, 5, 7)):
        address = 0xd0 + index
        assert await read_physical(dut, address) == 0
        await otp_write(dut, 0x04, address)
        await otp_write(dut, 0x09, bit)
        pulses = []
        monitor = cocotb.start_soon(monitor_program_pulses(dut, pulses))
        try:
            state = await run_command(dut, 0x10)
        finally:
            monitor.cancel()
        assert [(a,d) for a,d,_ in pulses] == [(address, 1 << bit)], pulses
        assert state & 0x18 == 0x18 and await otp_read(dut, 0x0d) == 0
        assert await read_physical(dut, address) == 1 << bit
        dut._log.info('PASS FIRE_BIT addr=%02x bit=%d', address, bit)
