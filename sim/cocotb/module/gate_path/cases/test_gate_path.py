"""Directed gate_path tests. The source of truth is external GH/GL behavior."""
import json
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


VALUES = (0x00, 0x01, 0x0E, 0x52, 0xA5, 0xA6, 0xFF)


from tb.gate_env import initialize


async def scenario(dut, phase, high_side):
    await initialize(dut)
    bit = 1 << phase
    others = 7 ^ bit
    side = "IH_N -> GH" if high_side else "IL -> GL"
    coverage = []
    dut._log.info("Start phase %d %s; other phases remain high-side on", phase + 1, side)
    for index, value in enumerate(VALUES):
        # Set the non-target register to a different value to catch swapped wiring.
        other_value = VALUES[-1 - index]
        dut.dt_hs_i.value = value if high_side else other_value
        dut.dt_ls_i.value = other_value if high_side else value
        # Other bridges request HS. This bridge first turns on its opposite side.
        dut.ih_n_i.value = bit if high_side else 0
        dut.il_i.value = bit if high_side else 0
        for _ in range(172):
            await RisingEdge(dut.clk_i)
        await Timer(2, unit="ns")
        expected_gh = others if high_side else 7
        expected_gl = bit if high_side else 0
        assert int(dut.gh_o.value) == expected_gh and int(dut.gl_o.value) == expected_gl, (
            f"phase={phase+1} setup: expected GH/GL={expected_gh:03b}/{expected_gl:03b}, "
            f"actual={int(dut.gh_o.value):03b}/{int(dut.gl_o.value):03b}")
        await FallingEdge(dut.clk_i)
        dut.ih_n_i.value = 0 if high_side else bit
        dut.il_i.value = 0 if high_side else bit
        await Timer(1, unit="ns")
        assert int(dut.gh_o.value) == others and int(dut.gl_o.value) == 0, "turn-off/interlock/isolation failed"
        target_cycles = min(value, 0xA5) + 3
        dut._log.info("Step %d: phase=%d %s dt=0x%02x other=0x%02x, expect %d full clocks", index + 1, phase + 1, side, value, other_value, target_cycles)
        for edge in range(1, target_cycles + 2):
            await RisingEdge(dut.clk_i)
            await Timer(2, unit="ns")
            enabled = edge == target_cycles + 1
            exp_gh = (others | (bit if enabled else 0)) if high_side else others
            exp_gl = bit if enabled and not high_side else 0
            gh, gl = int(dut.gh_o.value), int(dut.gl_o.value)
            assert (gh, gl) == (exp_gh, exp_gl), (
                f"phase={phase+1} {side} cfg=0x{value:02x} edge={edge}: "
                f"expected GH/GL={exp_gh:03b}/{exp_gl:03b}, actual={gh:03b}/{gl:03b}")
        dut._log.info("PASS: phase=%d %s cfg=0x%02x, output asserted at edge %d", phase + 1, side, value, target_cycles + 1)
        coverage.append(f"0x{value:02x}")
        await FallingEdge(dut.clk_i)
    result_dir = Path("results/coverage_cases")
    result_dir.mkdir(parents=True, exist_ok=True)
    name = f"{'ih' if high_side else 'il'}{phase+1}"
    (result_dir / f"{name}.json").write_text(json.dumps({"channel": name, "configs": coverage}) + "\n")


@cocotb.test()
async def test_ih1_n_gh1(dut):
    await scenario(dut, 0, True)


@cocotb.test()
async def test_ih2_n_gh2(dut):
    await scenario(dut, 1, True)


@cocotb.test()
async def test_ih3_n_gh3(dut):
    await scenario(dut, 2, True)


@cocotb.test()
async def test_il1_gl1(dut):
    await scenario(dut, 0, False)


@cocotb.test()
async def test_il2_gl2(dut):
    await scenario(dut, 1, False)


@cocotb.test()
async def test_il3_gl3(dut):
    await scenario(dut, 2, False)
