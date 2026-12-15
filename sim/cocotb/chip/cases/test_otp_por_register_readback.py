"""Check POR-loaded OTP status and the INFO byte through chip SPI."""
import cocotb

from tb.chip_env import initialize
from tb.spi_bfm import read


@cocotb.test()
async def test_otp_por_register_readback(dut):
    dut._log.info('OTP chip test: POR status and SPI register mapping, base=0x6a')
    await initialize(dut)
    state = await read(dut, 0x72)
    image = await read(dut, 0x7a)
    page = await read(dut, 0x7c)
    event = await read(dut, 0x76)
    index = await read(dut, 0x74)
    info = await read(dut, 0x75)
    dut._log.info('OTP SPI state=%02x image=%02x page=%02x event=%02x index=%02x info=%02x',
                  state, image, page, event, index, info)
    assert state & 0x63 == 0x61, f'POR state expected done, load-ready and idle; got {state:02x}'
    assert image & 0x0b == 0x02, f'expected Page1 image valid and no CRC error; got {image:02x}'
    assert page == 0x05, f'expected Page1 loaded and CRC passed: {page:02x}'
    assert event & 0x0f == 0x01, f'expected only POR LOAD event: {event:02x}'
    assert index == 0, f'expected default buffer index 00: {index:02x}'
    assert info == 0, f'expected OTP image INFO byte 00: {info:02x}'
    dut._log.info('PASS: POR status, Page1 CRC, event, and INFO read via chip SPI')
