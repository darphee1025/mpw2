"""Change chip OTP shadow buffer and reload it from the macro."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, buffer_read, run_command, physical_image


@cocotb.test()
async def test_otp_buffer_write_reload(dut):
    dut._log.info('OTP buffer: indexed writes, image invalidation, LOAD_ALL restore')
    await initialize(dut)
    await factory(dut, True)
    image = physical_image()
    for index, pattern in ((1, 0x5a), (0x20, 0xa5), (0x7f, 0xff)):
        before = await buffer_read(dut, index)
        assert before == image[index], f'initial buffer[{index:02x}] expected {image[index]:02x}, got {before:02x}'
        await otp_write(dut, 0x0b, pattern)
        assert await otp_read(dut, 0x0b) == pattern, f'buffer write failed at {index:02x}'
        assert not (await otp_read(dut, 0x10) & 0x02), 'software buffer write must invalidate checked image'
    await otp_write(dut, 0x0a, 0)
    await otp_write(dut, 0x0b, 0x5a, error=True)
    assert await otp_read(dut, 0x0b) == image[0], 'read-only INFO changed'
    await otp_write(dut, 0x0a, 0x80)
    await otp_read(dut, 0x0b, error=True)
    state = await run_command(dut, 1)
    assert state & 1, f'LOAD_ALL did not complete: {state:02x}'
    assert (await otp_read(dut, 0x10)) & 0x0a == 0x02, 'reload did not restore CRC-valid image'
    for index in (1, 0x20, 0x7f):
        actual = await buffer_read(dut, index)
        assert actual == image[index], f'reloaded buffer[{index:02x}]: expected {image[index]:02x}, got {actual:02x}'
    dut._log.info('PASS: buffer changed, INFO protected and image restored by LOAD_ALL')
