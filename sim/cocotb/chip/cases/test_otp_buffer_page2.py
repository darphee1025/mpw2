"""Walk the Page2 single-page shadow buffer through chip SPI."""
import cocotb
from tb.chip_env import initialize, startup
from tb.otp_images import selected_page_image
from tb.otp_bfm import factory, otp_read, otp_write, run_command


@cocotb.test()
async def test_otp_buffer_page2(dut):
    image, _ = selected_page_image(2, True)
    dut._log.info('OTP Page2 selected: walk all 127 shadow bytes with five patterns')
    await initialize(dut, complete=False, otp_image=image)
    await startup(dut, expect_lbist=False)
    await factory(dut, True)
    assert int(dut.dbg_otp_active_page.value), 'physical Page2 was not selected'
    for index in range(1, 128):
        await otp_write(dut, 0x0a, index)
        actual = await otp_read(dut, 0x0b)
        assert actual == image[0x80 + index - 1], f'Page2 buffer index {index:02x}: {actual:02x}'
    for pattern in (0x5a, 0xa5, 0, 0xff, 0):
        for index in range(1, 128):
            await otp_write(dut, 0x0a, index)
            await otp_write(dut, 0x0b, pattern)
            assert await otp_read(dut, 0x0b) == pattern, f'Page2 buffer index {index:02x} pattern {pattern:02x}'
        dut._log.info('Page2 buffer pattern %02x: 127 entries passed', pattern)
    await run_command(dut, 1)
    assert (await otp_read(dut, 0x10)) & 0x0b == 0x03, 'Page2 reload not valid'
    for index in (1, 0x20, 0x7f):
        await otp_write(dut, 0x0a, index)
        assert await otp_read(dut, 0x0b) == image[0x80 + index - 1]
    dut._log.info('PASS: Page2 buffer read, pattern walk, reload')
