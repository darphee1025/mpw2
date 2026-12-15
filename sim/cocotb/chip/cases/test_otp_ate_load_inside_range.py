"""Chip ATE load_inside_range pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_load_inside_range(dut):
    await ate_case(dut, write=False, width_ns=72, invalid=False, strict_recipe=False)
