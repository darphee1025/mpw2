"""Check that software buffer access is rejected while LOAD owns it."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, wait_idle, physical_image


@cocotb.test()
async def test_otp_buffer_busy_arbitration(dut):
    dut._log.info('OTP buffer: LOAD ownership rejects concurrent SPI buffer access')
    await initialize(dut)
    await factory(dut, True)
    await otp_write(dut, 0x0a, 0x20)
    await otp_write(dut, 0x07, 1)
    await otp_read(dut, 0x0b, error=True)
    await wait_idle(dut)
    assert await otp_read(dut, 0x0b) == physical_image()[0x20], 'buffer did not recover after LOAD'
    dut._log.info('PASS: buffer denied while LOAD active and readable after completion')
