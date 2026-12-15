import json
import sys
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

from common.spi_module_bfm import command, transfer, response_data, response_status, response_crc_ok


from tb.fabric_env import monitor


@cocotb.test()
async def test_spi_three_bank_fabric(dut):
    dut._log.info("SPI + ILB fabric: boundaries, local OTP offset, waits and errors")
    cocotb.start_soon(Clock(dut.clk_i, 35.72, unit="ns").start())
    dut.rst_n_i.value = 0
    dut.csn_i.value = 1
    dut.sck_i.value = 0
    dut.mosi_i.value = 0
    dut.spi_crc4_sel_i.value = 0
    dut.frame_bit7_en_i.value = 1
    dut.page_sel_i.value = 0
    dut.device_status_i.value = 0
    dut.ready_enable_i.value = 1
    dut.force_error_i.value = 0
    await Timer(200, unit="ns")
    dut.rst_n_i.value = 1
    await Timer(150, unit="ns")
    seen, violations = set(), []
    task = cocotb.start_soon(monitor(dut, seen, violations))
    bins = {}

    def cmd(wr, addr, data=0):
        return command(wr, addr & 0x7f, data, direct_bit7=addr >> 7)

    examples = [(0x00, 0x14), (0x69, 0x69), (0x6a, 0xa1),
                (0x72, 0xa9), (0x80, 0xb0), (0xff, 0xbf)]
    dut._log.info("STEP 1: write/read six window boundaries and OTP local 00/08")
    for addr, val in examples:
        await transfer(dut, cmd(1, addr, val))
    for addr, val in examples:
        await transfer(dut, cmd(0, addr))
        rsp = await transfer(dut, cmd(0, 0x01))
        actual = response_data(rsp)
        dut._log.info("READ 0x%02x expected=0x%02x actual=0x%02x", addr, val, actual)
        assert actual == val and response_crc_ok(rsp, False)
    assert int(dut.u_otp.memory[0].value) == 0xa1
    assert int(dut.u_otp.memory[8].value) == 0xa9
    bins["window_boundaries_and_otp_offsets"] = True
    bins["registered_read_data_across_banks"] = True

    dut._log.info("STEP 2: OTP model hole 0x73 returns error; successful data retained")
    await transfer(dut, cmd(0, 0x6a))
    retained = int(dut.rdata_o.value)
    await transfer(dut, cmd(1, 0x73, 0x55))
    assert int(dut.u_otp.memory[9].value) == 0
    assert int(dut.rdata_o.value) == retained
    rsp = await transfer(dut, cmd(0, 0x01))
    assert response_status(rsp) & 8 and response_data(rsp) == 0
    bins["otp_hole_error_no_write"] = True
    bins["read_data_retained_after_error"] = True

    dut._log.info("STEP 3: wait-state holds request, routing, address and data")
    dut.ready_enable_i.value = 0
    await transfer(dut, cmd(1, 0x6a, 0x5a))
    held = (int(dut.req_o.value), int(dut.selected_o.value), int(dut.addr_o.value), int(dut.wdata_o.value))
    assert held == (1, 2, 0x6a, 0x5a)
    for _ in range(5):
        await RisingEdge(dut.clk_i)
        assert held == (int(dut.req_o.value), int(dut.selected_o.value), int(dut.addr_o.value), int(dut.wdata_o.value))
        assert int(dut.ready_o.value) == 0
    dut.ready_enable_i.value = 1
    await Timer(200, unit="ns")
    assert int(dut.u_otp.memory[0].value) == 0x5a
    bins["wait_state_request_stable"] = True

    dut._log.info("STEP 4: bad CRC and forced downstream error prevent writes")
    await transfer(dut, cmd(1, 0x6b, 0x33) ^ 1)
    assert int(dut.u_otp.memory[1].value) == 0
    dut.force_error_i.value = 1
    await transfer(dut, cmd(1, 0x80, 0x99))
    dut.force_error_i.value = 0
    assert int(dut.u_user.memory[0].value) == 0xb0
    bins["bad_crc_and_bank_error_no_write"] = True

    dut._log.info("STEP 5: reset aborts a stalled request without a write")
    dut.ready_enable_i.value = 0
    await transfer(dut, cmd(1, 0x6c, 0x77))
    assert int(dut.req_o.value) == 1
    dut.rst_n_i.value = 0
    await Timer(60, unit="ns")
    assert int(dut.req_o.value) == 0
    assert int(dut.rdata_o.value) == 0
    assert int(dut.u_otp.memory[2].value) == 0
    dut.ready_enable_i.value = 1
    dut.rst_n_i.value = 1
    await Timer(200, unit="ns")
    bins["reset_aborts_waiting_transaction"] = True

    dut._log.info("STEP 6: exhaustively route all 256 addresses")
    for addr in range(256):
        await transfer(dut, cmd(0, addr))
    assert seen == set(range(256)), sorted(set(range(256)) - seen)
    assert not violations, violations[:10]
    bins["all_256_addresses_onehot_and_translation"] = True
    task.cancel()
    out = Path("results")
    out.mkdir(exist_ok=True)
    coverage = {"hit": sum(bins.values()), "total": len(bins), "bins": bins}
    (out / "coverage.json").write_text(json.dumps(coverage, indent=2))
    (out / "coverage.md").write_text("# SPI three-bank fabric coverage\n\n" +
        f"Hit: {coverage['hit']}/{coverage['total']}\n\n" +
        "| Bin | Result |\n|---|---|\n" + "\n".join(f"| {k} | PASS |" for k in bins) + "\n")
    dut._log.info("PASS: %d/%d bins, 256 addresses; results/coverage.json", coverage['hit'], coverage['total'])
