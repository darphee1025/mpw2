"""Exercise chip SPI OTP register masks and invalid access response."""
import cocotb
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write


@cocotb.test()
async def test_otp_register_access(dut):
    dut._log.info('OTP registers: RW masks, RO reject, illegal command and event clear')
    await initialize(dut)
    await factory(dut, True)
    for address, pattern, expected in ((0,1,1), (0,2,2), (0,0,0), (1,0x83,0x83),
                                       (1,0xbf,0x83), (2,0x5a,0x5a), (2,0,0),
                                       (3,0xf0,0), (4,0xa5,0xa5), (5,0x5a,0x5a),
                                       (9,0xff,7), (10,0x25,0x25)):
        await otp_write(dut, address, pattern)
        actual = await otp_read(dut, address)
        assert actual == expected, f'OTP RW {address:02x}: expected {expected:02x}, got {actual:02x}'
    for address in (6, 8, 0x0d, 0x0e, 0x0f, 0x10, 0x11, 0x12, 0x13):
        await otp_write(dut, address, 0xff, error=True)
    for address, value in ((1,0xff), (3,1), (7,0x40), (7,3)):
        await otp_write(dut, address, value, error=True)
    assert await otp_read(dut, 7) == 0, 'write-one-pulse command did not read as zero'
    await otp_write(dut, 0x0c, 0x0f)
    assert await otp_read(dut, 0x0c) == 0, 'W1C OTP events did not clear'
    await otp_read(dut, 0x14, error=True)
    dut._log.info('PASS: OTP CSR access rights, masks, commands and W1C')
