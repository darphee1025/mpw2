"""Exercise the real startup controller, CRU and existing LBIST controller."""
import json
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer


from tb.startup_env import cycle, setup, wait_until




def record(case):
    path = Path("results/cases")
    path.mkdir(parents=True, exist_ok=True)
    (path / f"{case}.json").write_text(json.dumps({"case": case, "passed": True}) + "\n")




@cocotb.test()
async def test_skip_and_repeat_por(dut):
    dut._log.info("Check OTP wait, LBIST disabled, sticky completion, and repeated POR")
    await setup(dut, 0)
    await cycle(dut, 20)
    assert not int(dut.startup_start.value)
    await FallingEdge(dut.clk)
    dut.otp_done.value = 1
    await wait_until(dut, dut.core_rst_n, 8, "core release")
    assert int(dut.startup_done.value) and not int(dut.lbist_start.value)
    dut.otp_done.value = 0
    await cycle(dut, 5)
    assert int(dut.core_rst_n.value), "startup release was not retained"
    dut.por_n.value = 0
    await Timer(2, unit="ns")
    assert not int(dut.core_rst_n.value), "POR must asynchronously assert core reset"
    await cycle(dut, 3)
    dut.por_n.value = 1
    await wait_until(dut, dut.sys_rst_n, 60, "second startup reset release")
    await cycle(dut, 5)
    assert not int(dut.core_rst_n.value), "second POR did not restart OTP wait"
    dut._log.info("PASS: skip and POR restart")
    record("skip_and_repeat_por")


async def run_lbist(dut, failure):
    await setup(dut, 1)
    dut.otp_done.value = 1
    await wait_until(dut, dut.lbist_start, 100, "LBIST engine start")
    assert not int(dut.core_rst_n.value)
    dut.engine_fail.value = failure
    dut.engine_done.value = 1
    await wait_until(dut, dut.lbist_done, 10, "LBIST done")
    assert not int(dut.core_rst_n.value), "core released on done before recovery"
    # The existing controller captures the engine result on the following edge.
    await cycle(dut)
    assert int(dut.lbist_result.value) == failure, "incorrect LBIST result"
    dut.engine_done.value = 0
    await wait_until(dut, dut.lbist_recover, 150, "LBIST recovery")
    assert not int(dut.core_rst_n.value), "core released before recovery"
    await wait_until(dut, dut.core_rst_n, 10, "core release after recovery")
    await cycle(dut, 8)
    assert int(dut.core_rst_n.value) and int(dut.lbist_result.value) == failure
    assert int(dut.lbist_parity_ok.value) and not int(dut.lbist_st_err.value), "false FSM error during LBIST"


@cocotb.test()
async def test_lbist_pass(dut):
    dut._log.info("Check LBIST pass does not release core before recovery")
    await run_lbist(dut, 0)
    dut._log.info("PASS: LBIST pass and core release")
    record("lbist_pass")


@cocotb.test()
async def test_lbist_fail(dut):
    dut._log.info("Check LBIST failure is retained but does not block startup")
    await run_lbist(dut, 1)
    dut._log.info("PASS: LBIST failure and core release")
    record("lbist_fail")


@cocotb.test()
async def test_lbist_timeout(dut):
    dut._log.info("Check real 3 ms LBIST watchdog and post-timeout recovery")
    await setup(dut, 1)
    dut.otp_done.value = 1
    await wait_until(dut, dut.lbist_start, 100, "LBIST engine start")
    await wait_until(dut, dut.lbist_done, 85000, "LBIST watchdog")
    assert int(dut.lbist_result.value) == 1, "timeout did not set failure result"
    assert not int(dut.core_rst_n.value)
    await wait_until(dut, dut.lbist_recover, 150, "timeout recovery")
    await wait_until(dut, dut.core_rst_n, 10, "core release after timeout")
    assert int(dut.lbist_result.value) == 1
    assert int(dut.lbist_parity_ok.value) and not int(dut.lbist_st_err.value), "false FSM error after watchdog"
    dut._log.info("PASS: watchdog timeout reported and core released")
    record("lbist_timeout")


@cocotb.test()
async def test_scan_override(dut):
    dut._log.info("Check scan reset directly overrides startup hold")
    await setup(dut, 0)
    dut.scan_mode.value = 1
    dut.scan_rst_n.value = 1
    await Timer(2, unit="ns")
    assert int(dut.core_rst_n.value) == 1
    dut.scan_rst_n.value = 0
    await Timer(2, unit="ns")
    assert int(dut.core_rst_n.value) == 0
    dut._log.info("PASS: scan reset override")
    record("scan_override")
