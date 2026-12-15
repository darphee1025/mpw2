"""Chip ATE fire_below_minimum pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_fire_below_minimum(dut):
    await ate_case(dut, write=True, width_ns=99999, invalid=True, strict_recipe=False)
