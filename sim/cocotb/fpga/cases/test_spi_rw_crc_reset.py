"""Independent dig_top case: test_spi_rw_crc_reset."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize, startup
from tb.spi_bfm import command, read, write, transfer, page1


@cocotb.test()
async def test_spi_rw_crc_reset(dut):
    dut._log.info('dig_top SPI, CRC rejection, register reset')
    await initialize(dut)
    initial = await read(dut, 0x2d)
    await write(dut, 0x2d, 0x3c)
    actual = await read(dut, 0x2d)
    assert actual == 0x3c, f'expected 3c got {actual:02x}'
    await transfer(dut, command(1, 0x2d, 0xa5) ^ 1)
    actual = await read(dut, 0x2d)
    assert actual == 0x3c, f'bad CRC changed register to {actual:02x}'
    dut.A2D_RST_N_VDD1P8V.value = 0
    await Timer(200, unit='ns')
    dut.A2D_RST_N_VDD1P8V.value = 1
    await startup(dut)
    actual = await read(dut, 0x2d)
    assert actual == initial, f'reset expected {initial:02x}, got {actual:02x}'
    dut._log.info('PASS: read/write, rejected CRC, reset value=%02x', actual)
