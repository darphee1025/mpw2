"""Read multiple macro bytes through the chip manual ATE path."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, physical_image
from tb.otp_ate_pulse import pulse


@cocotb.test()
async def test_otp_load_byte_ate(dut):
    dut._log.info('OTP ATE LOAD_BYTE: manual CK/SEL and SPI sample/readback')
    await initialize(dut)
    await factory(dut, True)
    image = physical_image()
    await otp_write(dut, 0x00, 1)
    await otp_write(dut, 0x01, 2)
    for address in (1, 0x25, 0x80, 0xfe):
        await otp_write(dut, 0x04, address)
        await pulse(dut, write=False, width_ns=72)
        await otp_write(dut, 0x07, 0x20)
        result = await otp_read(dut, 0x06)
        assert result == image[address], f'ATE LOAD_BYTE {address:02x}: expected {image[address]:02x}, got {result:02x}'
    dut._log.info('PASS: manual ATE reads and software capture')
