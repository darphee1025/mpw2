"""Read physical macro bytes using the LOAD_BYTE command over SPI."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, buffer_read, run_command, physical_image


@cocotb.test()
async def test_otp_load_byte(dut):
    dut._log.info('OTP LOAD_BYTE: chip SPI commands and shadow-buffer independence')
    await initialize(dut)
    await factory(dut, True)
    image = physical_image()
    before = await buffer_read(dut, 1)
    for address in (1, 0x20, 0x7f, 0x80):
        await otp_write(dut, 0x04, address)
        state = await run_command(dut, 2)
        assert state & 1, f'LOAD_BYTE at {address:02x} did not complete: {state:02x}'
        actual = await otp_read(dut, 0x06)
        assert actual == image[address], f'LOAD_BYTE {address:02x}: expected {image[address]:02x}, got {actual:02x}'
    assert await buffer_read(dut, 1) == before, 'LOAD_BYTE modified shadow buffer'
    assert (await otp_read(dut, 0x10)) & 0x0a == 0x02, 'LOAD_BYTE unexpectedly invalidated image'
    dut._log.info('PASS: physical byte reads and buffer independence')
