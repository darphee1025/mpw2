"""Chip ATE load_above_maximum pulse boundary scenario."""
import cocotb
from cases.scenarios.otp_ate_cases import ate_case


@cocotb.test()
async def test_otp_ate_load_above_maximum(dut):
    await ate_case(dut, write=False, width_ns=2001, invalid=True, strict_recipe=False)
