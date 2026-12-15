"""Check normal-mode rejection and factory-mode OTP register access."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write


@cocotb.test()
async def test_otp_factory_access(dut):
    dut._log.info('OTP access: normal writes rejected, factory writes allowed')
    await initialize(dut)
    before = await otp_read(dut, 0x04)
    await otp_write(dut, 0x04, 0xa6, error=True)
    assert await otp_read(dut, 0x04) == before, 'normal-mode OTP write changed address'
    await factory(dut, True)
    await otp_write(dut, 0x04, 0xa6)
    assert await otp_read(dut, 0x04) == 0xa6, 'factory OTP address write did not commit'
    await factory(dut, False)
    await otp_write(dut, 0x04, 0x5a, error=True)
    assert await otp_read(dut, 0x04) == 0xa6, 'write succeeded after factory mode exit'
    dut._log.info('PASS: OTP SPI write permission and continued read access')
