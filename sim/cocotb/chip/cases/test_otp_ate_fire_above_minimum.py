"""Chip ATE fire_above_minimum pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_fire_above_minimum(dut):
    await ate_case(dut, write=True, width_ns=100100, invalid=False, strict_recipe=False)
