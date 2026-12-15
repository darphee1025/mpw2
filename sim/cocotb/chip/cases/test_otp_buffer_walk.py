"""Walk every writable chip Page1 shadow-buffer entry with five patterns."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, run_command, physical_image


@cocotb.test()
async def test_otp_buffer_walk(dut):
    dut._log.info('OTP Page1 buffer: 127 writable indices x five patterns')
    await initialize(dut)
    await factory(dut, True)
    for pattern in (0x5a, 0xa5, 0, 0xff, 0):
        for index in range(1, 128):
            await otp_write(dut, 0x0a, index)
            await otp_write(dut, 0x0b, pattern)
            actual = await otp_read(dut, 0x0b)
            assert actual == pattern, f'buffer[{index:02x}] expected {pattern:02x}, got {actual:02x}'
        dut._log.info('OTP buffer pattern=%02x passed 127 entries', pattern)
    assert not (await otp_read(dut, 0x10) & 2), 'buffer modification did not invalidate image'
    await run_command(dut, 1)
    assert (await otp_read(dut, 0x10)) & 0x0a == 0x02, 'LOAD_ALL did not restore valid image'
    image = physical_image()
    for index in (1, 0x20, 0x7f):
        await otp_write(dut, 0x0a, index)
        actual = await otp_read(dut, 0x0b)
        assert actual == image[index], f'reload buffer[{index:02x}]: {actual:02x}'
    dut._log.info('PASS: 635 Page1 buffer writes/readbacks and reload')
