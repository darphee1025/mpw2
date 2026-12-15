"""Independent dig_top case: test_startup_por."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize, startup
from tb.spi_bfm import command, read, write, transfer, page1


@cocotb.test()
async def test_startup_por(dut):
    dut._log.info('dig_top startup and repeated POR')
    await initialize(dut)
    dut.A2D_RST_N_VDD1P8V.value = 0
    await Timer(100, unit='ns')
    assert int(dut.dbg_core_rst_n.value) == 0, 'POR did not assert core reset'
    dut.A2D_RST_N_VDD1P8V.value = 1
    await startup(dut)
    dut._log.info('PASS: two OTP load attempts and reset sequencing')
