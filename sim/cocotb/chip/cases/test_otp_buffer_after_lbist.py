"""Configure Page 1 shadow bytes over factory SPI after startup LBIST passes."""
import cocotb

from tb.chip_env import initialize
from tb.otp_bfm import buffer_read, factory, otp_read, otp_write, physical_image


@cocotb.test()
async def test_otp_buffer_after_lbist(dut):
    image = physical_image()
    assert image[1] & 1, 'Page 1 OTP[0x01][0] must enable startup LBIST'
    # Startup checks CRC, observes LBIST start and waits for core reset release.
    await initialize(dut, otp_image=image)
    done = int(dut.dbg_lbist_done.value)
    result = int(dut.dbg_lbist_result.value)
    status = int(dut.dbg_lbist_status.value)
    dut._log.info(f'LBIST before factory SPI: done={done} result={result} status={status:02b}')
    assert (done, result, status) == (1, 0, 0b10), 'LBIST did not complete successfully'
    assert int(dut.dbg_otp_active_page.value) == 0, 'expected Page 1'

    await factory(dut, True)
    patterns = {0x02: 0x5a, 0x20: 0xa5, 0x40: 0x3c}
    for index, value in patterns.items():
        before = await buffer_read(dut, index)
        assert before == image[index], f'buffer[{index:#04x}] before write: {before:#04x}'
        await otp_write(dut, 0x0b, value)
    for index, expected in patterns.items():
        actual = await buffer_read(dut, index)
        assert actual == expected, f'buffer[{index:#04x}] expected {expected:#04x}, got {actual:#04x}'
    assert not (await otp_read(dut, 0x10) & 0x02), 'buffer writes must invalidate checked image'
    dut._log.info('PASS: startup LBIST passed before SPI configuration and readback of three shadow bytes')
