"""Chip ATE fire_short_recipe_overlong pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_fire_short_recipe_overlong(dut):
    await ate_case(dut, write=True, width_ns=100001, invalid=False, strict_recipe=True)
