"""Reusable module verification fixtures, drivers and monitors."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge


async def initialize(dut):
    dut.rst_n_i.value = 0
    dut.ih_n_i.value = 7
    dut.il_i.value = 0
    for name in ("output_stage_en_i", "normal_mode_i", "ena_i", "inh_n_i", "soff_n_i"):
        getattr(dut, name).value = 1
    dut.hb_enable_i.value = 7
    for name in ("shutdown_all_i", "shutdown_hb_i", "shutdown_hs_i", "shutdown_ls_i",
                 "brake_hs_off_i", "brake_ls_on_i", "input_diag_en_i"):
        getattr(dut, name).value = 0
    dut.dt_hs_i.value = 0
    dut.dt_ls_i.value = 0
    cocotb.start_soon(Clock(dut.clk_i, 35.72, unit="ns").start())
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.rst_n_i.value = 1
