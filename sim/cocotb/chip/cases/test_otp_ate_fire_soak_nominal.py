"""Chip ATE fire_soak_nominal pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_fire_soak_nominal(dut):
    await ate_case(dut, write=True, width_ns=400000, invalid=False, strict_recipe=False)
