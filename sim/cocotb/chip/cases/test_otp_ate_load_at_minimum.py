"""Chip ATE load_at_minimum pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_load_at_minimum(dut):
    await ate_case(dut, write=False, width_ns=18, invalid=False, strict_recipe=False)
