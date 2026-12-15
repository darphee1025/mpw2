"""Independent dig_top case: test_gate_safe_off."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize, startup
from tb.spi_bfm import command, read, write, transfer, page1


@cocotb.test()
async def test_gate_safe_off(dut):
    dut._log.info('dig_top fixed-disabled gate outputs for all three phases')
    await initialize(dut)
    for phase in (1, 2, 3):
        for ih, il in ((0,0), (1,1), (0,1), (1,0)):
            getattr(dut, f'A2D_IH{phase}_N_VDD1P8V').value = ih
            getattr(dut, f'A2D_IL{phase}_VDD1P8V').value = il
            await Timer(300, unit='ns')
            gh = int(getattr(dut, f'D2A_GH{phase}_VDD1P8V').value)
            gl = int(getattr(dut, f'D2A_GL{phase}_VDD1P8V').value)
            assert (gh, gl) == (0,0), f'phase {phase} IH_N/IL={ih}/{il} GH/GL={gh}/{gl}'
        getattr(dut, f'A2D_IH{phase}_N_VDD1P8V').value = 1
        getattr(dut, f'A2D_IL{phase}_VDD1P8V').value = 0
    dut._log.info('PASS: outputs remain off for every phase/input combination')
