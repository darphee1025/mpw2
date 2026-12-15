"""Directed ILB tests against the project workbooks and actual register RTL."""
import json
import sys
import uuid
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer

ROOT = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(ROOT / "doc/scripts/gen_rtl_ilb_reg"))
from excel_parser import parse_excel

from tb.reg_env import SPEC, USER, OTP, RAW
WORKBOOKS = {
    SPEC: ROOT / "doc/outputs/JWQ79803_registers_79803.xlsx",
    USER: ROOT / "doc/outputs/JWQ79803_registers_user.xlsx",
    OTP: ROOT / "doc/outputs/JWQ79803_registers_otp.xlsx",
}
# One file per test avoids a false coverage pass when an earlier test fails.
RUN_ID = uuid.uuid4().hex
COV_DIR = Path("results/runs") / RUN_ID


def mark(case, bins):
    COV_DIR.mkdir(parents=True, exist_ok=True)
    (COV_DIR / f"{case}.json").write_text(json.dumps(bins, indent=2))


from tb.reg_env import setup, bus




def reg_model(bank):
    regs, fields, _ = parse_excel(str(WORKBOOKS[bank]))
    return [(name, int(meta["Address"], 16), int(str(meta["Default Value"]), 16), fields[name])
            for name, meta in regs]


@cocotb.test()
async def test_79803_defaults(dut):
    await setup(dut)
    model = reg_model(SPEC)
    failures = []
    dut._log.info("STEP 1: compare %d 79803 reset registers with Excel", len(model))
    for name, addr, expected, _ in model:
        actual = await bus(dut, SPEC, addr)
        if actual != expected:
            failures.append(f"{name}@0x{addr:02x}: expected 0x{expected:02x}, got 0x{actual:02x}")
    dut._log.info("79803 defaults: matched %d/%d", len(model) - len(failures), len(model))
    assert not failures, "\n".join(failures)
    mark("test_79803_defaults", {"all_79803_defaults_vs_excel": True})


@cocotb.test()
async def test_user_defaults(dut):
    await setup(dut)
    model = reg_model(USER)
    failures = []
    dut._log.info("STEP 1: compare %d user reset registers with Excel", len(model))
    for name, addr, expected, _ in model:
        actual = await bus(dut, USER, addr)
        if actual != expected:
            failures.append(f"{name}@0x{addr:02x}: expected 0x{expected:02x}, got 0x{actual:02x}")
    dut._log.info("user defaults: matched %d/%d", len(model) - len(failures), len(model))
    assert not failures, "\n".join(failures)
    mark("test_user_defaults", {"all_user_defaults_vs_excel": True})


async def exercise_rw(dut, bank):
    model = reg_model(bank)
    failures = []
    count = 0
    for name, addr, default, fields in model:
        # RWC fields, password and page handshakes have dedicated cases.
        if (bank == SPEC and addr == 0x69) or (bank == USER and addr == 0x7F):
            continue
        if any(str(f["Host Access Type"]).upper() in ("RWC", "W1C", "W1P") for f in fields):
            continue
        mask = 0
        for f in fields:
            kind = str(f["Host Access Type"]).upper()
            reserved = ("_rsv" in f["Bit field"].lower() or
                        f["Description"].strip().lower().startswith("reserved"))
            if kind in ("RW", "RMW") and not reserved:
                mask |= ((1 << f["Size"]) - 1) << f["Bit Position"]
        if not mask:
            continue
        baseline = await bus(dut, bank, addr)
        for value in (0x00, 0x55, 0xAA, 0xFF):
            await bus(dut, bank, addr, True, value)
            actual = await bus(dut, bank, addr)
            expected = (baseline & ~mask) | (value & mask)
            if actual != expected:
                failures.append(f"{name}@0x{addr:02x} write=0x{value:02x} mask=0x{mask:02x}: expected=0x{expected:02x} actual=0x{actual:02x}")
            baseline = expected
        count += 1
    dut._log.info("bank=%d checked %d RW/RMW registers with 4 patterns; failures=%d", bank, count, len(failures))
    assert count > 0
    assert not failures, "\n".join(failures)
    return count


@cocotb.test()
async def test_79803_write_patterns(dut):
    await setup(dut)
    dut.conf_mode_i.value = 1
    count = await exercise_rw(dut, SPEC)
    mark("test_79803_write_patterns", {"rw_patterns_and_reserved_bits": count})


@cocotb.test()
async def test_79803_read_write_and_access(dut):
    await setup(dut)
    dut.conf_mode_i.value = 0
    before = await bus(dut, SPEC, 0x04)
    await bus(dut, SPEC, 0x04, True, 0x00)
    assert await bus(dut, SPEC, 0x04) == before, "RMW write must be ignored outside conf_m"
    dut.conf_mode_i.value = 1
    # RC is set-dominant and clears on a read after hardware releases it.
    dut.err_spi_crc_i.value = 1
    for _ in range(2): await RisingEdge(dut.clk_i)
    dut.err_spi_crc_i.value = 0
    assert (await bus(dut, SPEC, 0x4A)) & 0x08
    assert not ((await bus(dut, SPEC, 0x4A)) & 0x08)
    # RWC bit st_hs is cleared by its hardware clear input.
    await bus(dut, SPEC, 0x35, True, 0x04)
    assert (await bus(dut, SPEC, 0x35)) & 0x04
    dut.st_hs_clr_i.value = 1
    for _ in range(2): await RisingEdge(dut.clk_i)
    dut.st_hs_clr_i.value = 0
    assert not ((await bus(dut, SPEC, 0x35)) & 0x04)
    # Invalid addresses return an error without changing the previous read data.
    await bus(dut, SPEC, 0x14, error=True)
    mark("test_79803_read_write_and_access", {"rmw_requires_conf_mode": True, "read_clear": True, "rwc_hardware_clear": True, "invalid_address": True})


@cocotb.test()
async def test_user_read_write_and_access(dut):
    await setup(dut)
    count = await exercise_rw(dut, USER)
    for addr in (0x30, 0x50, 0x5F):
        before = await bus(dut, USER, addr)
        await bus(dut, USER, addr, True, 0xFF)
        assert await bus(dut, USER, addr) == before, f"RO register 0x{addr:02x} changed"
    await bus(dut, USER, 0x60, error=True)
    mark("test_user_read_write_and_access", {"rw_patterns": count, "ro_write_ignored": True, "invalid_address": True, "local_50_to_5f": True})


@cocotb.test()
async def test_user_dadc_registers(dut):
    await setup(dut)
    dut._log.info("DADC controls: write/read local addresses 0x12-0x17")
    for addr in range(0x12, 0x18):
        for value in (0x00, 0x55, 0xAA, 0xFF):
            await bus(dut, USER, addr, True, value)
            actual = await bus(dut, USER, addr)
            assert actual == value, (
                f"DADC @0x{addr:02x}: wrote 0x{value:02x}, read 0x{actual:02x}"
            )
    await bus(dut, USER, 0x13, True, 0x6C)
    assert int(dut.user_hys_o.value) == 0x1B, "Hysteresis channel order must be 2, 1, 0"
    await bus(dut, USER, 0x14, True, 0x95)
    assert int(dut.user_comp_mode_o.value) == 0x5, "Comparator modes must be independent"
    for addr, value in ((0x15, 0xA1), (0x16, 0xB2), (0x17, 0xC3)):
        await bus(dut, USER, addr, True, value)
    assert int(dut.user_vth_o.value) == 0xA1B2C3, "Threshold channel order must be 2, 1, 0"
    await bus(dut, USER, 0x41, True, 0x40)
    assert int(dut.user_bypass_o.value) == 1, "ADC bypass output must follow register bit"
    await bus(dut, USER, 0x41, True, 0x00)
    assert int(dut.user_bypass_o.value) == 0, "ADC bypass output must clear"
    dut._log.info("DADC read/write, channel ordering and bypass output passed")
    mark("test_user_dadc_registers", {
        "dadc_register_rw": 6,
        "hysteresis_channel_order": True,
        "comparator_mode_bits": True,
        "threshold_channel_order": True,
        "adc_bypass_output": True,
    })


@cocotb.test()
async def test_live_read_only_status(dut):
    await setup(dut)
    spec = [((0x81 + (i * 7)) & 0xFF) for i in range(26)]
    user = [((0x43 + (i * 11)) & 0xFF) for i in range(16)]
    otp = [0xA1, 0xB2, 0xC3, 0xD4, 0xE5, 0xF6]
    dut.spec_ro_i.value = sum(value << (8 * i) for i, value in enumerate(spec))
    dut.user_ro_i.value = sum(value << (8 * i) for i, value in enumerate(user))
    dut.otp_diag_i.value = sum(value << (8 * i) for i, value in enumerate(otp))
    dut.otp_image_status_i.value = 0xA5
    dut._log.info("Read nonzero hardware status inputs from spec, user and OTP banks")
    for i, value in enumerate(spec):
        expected = value & (0x1F if i == 18 else 0xFF)
        actual = await bus(dut, SPEC, 0x4E + i)
        assert actual == expected, f"spec status 0x{0x4e+i:02x}: expected 0x{expected:02x}, got 0x{actual:02x}"
    for i, expected in enumerate(user):
        actual = await bus(dut, USER, 0x50 + i)
        assert actual == expected, f"user status 0x{0x50+i:02x}: expected 0x{expected:02x}, got 0x{actual:02x}"
    for addr, expected in zip((0x0D, 0x0E, 0x0F, 0x11, 0x12, 0x13), otp):
        actual = await bus(dut, OTP, addr)
        assert actual == expected, f"OTP status 0x{addr:02x}: expected 0x{expected:02x}, got 0x{actual:02x}"
    assert await bus(dut, OTP, 0x10) == 0xA5
    assert await bus(dut, SPEC, 0x4E) == spec[0], "live status changed on repeated read"
    dut._log.info("Live status readback: 26 spec, 16 user and 7 OTP inputs passed")
    mark("test_live_read_only_status", {"spec_live_status": True, "user_live_status": True, "otp_live_diagnostics": True})


@cocotb.test()
async def test_page_control_register_permissions(dut):
    await setup(dut)
    dut._log.info("STEP 1: page and frame controls reject writes without their permissions")
    await bus(dut, SPEC, 0x69, True, 0xA0)
    assert (await bus(dut, SPEC, 0x69)) & 0xE0 == 0
    dut.page_unlock_i.value = 1
    await bus(dut, SPEC, 0x69, True, 0x20)
    dut.page_unlock_i.value = 0
    assert (await bus(dut, SPEC, 0x69)) & 0x60 == 0x20
    dut.page0_set_i.value = 1
    await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.page0_set_i.value = 0
    assert (await bus(dut, SPEC, 0x69)) & 0x60 == 0
    dut.frame_allow_i.value = 1
    await bus(dut, SPEC, 0x69, True, 0x80)
    assert (await bus(dut, SPEC, 0x69)) & 0x80
    await bus(dut, USER, 0x7F, True, 0x03)
    assert (await bus(dut, USER, 0x7F)) & 0x0F == 0x03
    dut._log.info("STEP 2: page enable/clear, permitted frame mode and user page register passed")
    mark("test_page_control_register_permissions", {"page_write_permission": True, "frame_write_permission": True, "page_return_clear": True, "user_page_register": True})


@cocotb.test()
async def test_bus_select_and_bank_isolation(dut):
    await setup(dut)
    dut._log.info("STEP 1: verify reg_sel=0 blocks every bank")
    for bank in (SPEC, USER, OTP, RAW):
        await FallingEdge(dut.clk_i)
        dut.bank_i.value = bank
        dut.addr_i.value = 0x04
        dut.wdata_i.value = 0xA5
        dut.write_i.value = 1
        dut.req_i.value = 1
        dut.sel_i.value = 0
        await Timer(1, unit="ns")
        assert int(dut.ready_o.value) == 0, f"bank {bank}: responded when sel=0"
        await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.req_i.value = 0
    dut.sel_i.value = 0
    assert await bus(dut, OTP, 0x04) == 0, "OTP changed despite sel=0"
    dut.conf_mode_i.value = 1
    await bus(dut, SPEC, 0x04, True, 0x22)
    await bus(dut, OTP, 0x04, True, 0xA5)
    assert await bus(dut, SPEC, 0x04) == 0x22
    assert await bus(dut, OTP, 0x04) == 0xA5
    dut._log.info("STEP 2: same local address 0x04 holds independent spec and OTP values")
    mark("test_bus_select_and_bank_isolation", {"sel_zero_no_side_effect": True, "separate_banks_same_address": True})


@cocotb.test()
async def test_reset_restores_defaults(dut):
    await setup(dut)
    await bus(dut, SPEC, 0x2D, True, 0x55)
    await bus(dut, USER, 0x25, True, 0xA5)
    await bus(dut, OTP, 0x04, True, 0x18)
    await bus(dut, RAW, 0x01, True, 0xCD)
    await FallingEdge(dut.clk_i)
    dut.rst_n_i.value = 0
    for _ in range(3): await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.rst_n_i.value = 1
    for _ in range(4): await RisingEdge(dut.clk_i)
    for bank, addr, expected in ((SPEC, 0x2D, 0xF8), (USER, 0x25, 0x00),
                                 (OTP, 0x04, 0x00), (RAW, 0x01, 0x00)):
        actual = await bus(dut, bank, addr)
        assert actual == expected, f"reset bank={bank} addr=0x{addr:02x}: expected 0x{expected:02x}, got 0x{actual:02x}"
    dut._log.info("Reset restored spec/user/OTP registers and raw shadow buffer")
    mark("test_reset_restores_defaults", {"reset_restores_registers_and_buffer": True})


@cocotb.test()
async def test_otp_defaults_and_register_rw(dut):
    await setup(dut)
    model = reg_model(OTP)
    differences = []
    # Match workbook's POR assumptions for externally supplied live status.
    # This is a controller-boundary test, not proof of otp_top startup timing.
    dut.otp_busy_i.value = 1
    dut.otp_image_status_i.value = 0x20
    for name, addr, expected, _ in model:
        actual = await bus(dut, OTP, addr)
        if actual != expected: differences.append(f"{name}@0x{addr:02x}: workbook=0x{expected:02x} actual=0x{actual:02x}")
    assert not differences, "\n".join(differences)
    dut.otp_busy_i.value = 0
    dut.otp_load_ready_i.value = 1
    for addr, value, expected in [(0x00, 0x01, 0x01), (0x01, 0x83, 0x83), (0x02, 0xA5, 0xA5), (0x03, 0xF0, 0x00), (0x04, 0x52, 0x52), (0x05, 0xC7, 0xC7), (0x09, 0xFF, 0x07), (0x0A, 0x6D, 0x6D)]:
        await bus(dut, OTP, addr, True, value)
        actual = await bus(dut, OTP, addr)
        assert actual == expected, f"OTP @0x{addr:02x}: wrote 0x{value:02x}, expected 0x{expected:02x}, got 0x{actual:02x}"
    await bus(dut, OTP, 0x00, True, 0x03, error=True)
    assert await bus(dut, OTP, 0x00) == 0x01
    await bus(dut, OTP, 0x01, True, 0xC0, error=True)
    await bus(dut, OTP, 0x03, True, 0x01, error=True)
    await bus(dut, OTP, 0x06, True, 0xFF, error=True)
    await bus(dut, OTP, 0x14, error=True)
    # W1P valid command, illegal combinations, and busy rejection.
    await bus(dut, OTP, 0x00, True, 0x00)
    await bus(dut, OTP, 0x07, True, 0x03, error=True)
    dut.otp_busy_i.value = 1
    await bus(dut, OTP, 0x07, True, 0x01, error=True)
    dut.otp_busy_i.value = 0
    await bus(dut, OTP, 0x07, True, 0x01, command=0x01)
    await Timer(2, unit="ns")
    assert int(dut.otp_cmd_o.value) == 0, "W1P command lasted longer than one clock"
    # Captured read result and sticky events / W1C.
    dut.otp_result_i.value = 0xA9
    dut.otp_result_we_i.value = 1
    await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.otp_result_we_i.value = 0
    assert await bus(dut, OTP, 0x06) == 0xA9
    dut.otp_events_i.value = 0xA
    await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.otp_events_i.value = 0
    assert (await bus(dut, OTP, 0x0C)) == 0x0A
    await bus(dut, OTP, 0x0C, True, 0x02)
    assert (await bus(dut, OTP, 0x0C)) == 0x08
    dut._log.info("OTP: checked %d workbook resets with explicit status inputs, writable masks, W1P, errors, capture and W1C", len(model))
    mark("test_otp_defaults_and_register_rw", {"otp_workbook_resets_with_status_inputs": len(model), "otp_rw_and_masks": True, "invalid_read_only": True, "w1p_command": True, "w1c_and_result_capture": True})


@cocotb.test()
async def test_otp_buffer_direct(dut):
    await setup(dut)
    dut.page_all_i.value = 1
    # Exhaust all software-writable data bytes with address-dependent patterns.
    addresses = list(range(1, 128)) + list(range(129, 256))
    for addr in addresses:
        value = (addr * 37 + 0x53) & 0xFF
        await bus(dut, RAW, addr, True, value)
    for addr in addresses:
        expected = (addr * 37 + 0x53) & 0xFF
        actual = await bus(dut, RAW, addr)
        assert actual == expected, f"raw buffer @0x{addr:02x}: expected 0x{expected:02x}, got 0x{actual:02x}"
    assert await bus(dut, RAW, 0x00) == 0
    await bus(dut, RAW, 0x00, True, 0xFF, error=True)
    await bus(dut, RAW, 0x80, error=True)
    await bus(dut, RAW, 0x80, True, 0xFF, error=True)
    dut.page_all_i.value = 0
    await bus(dut, RAW, 0x81, error=True)
    dut.page_all_i.value = 1
    before = await bus(dut, RAW, 0x01)
    dut.load_busy_i.value = 1
    await bus(dut, RAW, 0x01, True, 0xFF, error=True)
    dut.load_busy_i.value = 0
    assert await bus(dut, RAW, 0x01) == before
    # LOAD owns the byte and a simultaneous software access must fail.
    dut.load_addr_i.value = 0x01
    dut.load_data_i.value = 0xB7
    dut.load_we_i.value = 1
    await bus(dut, RAW, 0x01, True, 0xCC, error=True)
    dut.load_we_i.value = 0
    assert await bus(dut, RAW, 0x01) == 0xB7
    dut._log.info("raw buffer: %d bytes written/read, reserved/page/LOAD conflicts passed", len(addresses))
    mark("test_otp_buffer_direct", {"writable_bytes": len(addresses), "software_update_qualification": True, "reserved_00_80": True, "page_disable": True, "load_ownership": True})


@cocotb.test()
async def test_otp_buffer_indirect(dut):
    await setup(dut)
    dut.page_all_i.value = 1
    for addr in (0x01, 0x7F, 0x81, 0xFF):
        await bus(dut, OTP, 0x0A, True, addr)
        await bus(dut, OTP, 0x0B, True, addr ^ 0xA5)
        actual = await bus(dut, OTP, 0x0B)
        assert actual == (addr ^ 0xA5), f"indirect buffer @0x{addr:02x}: got 0x{actual:02x}"
    for addr in (0x00, 0x80):
        await bus(dut, OTP, 0x0A, True, addr)
        await bus(dut, OTP, 0x0B, True, 0x11, error=True)
    dut.load_busy_i.value = 1
    await bus(dut, OTP, 0x0A, True, 0x01)
    await bus(dut, OTP, 0x0B, error=True)
    dut.load_busy_i.value = 0
    dut._log.info("indirect OTP buffer: both pages, reserved bytes and LOAD conflict passed")
    mark("test_otp_buffer_indirect", {"indirect_page_boundaries": True, "indirect_reserved": True, "indirect_load_conflict": True})


@cocotb.test()
async def test_coverage_summary(dut):
    cases = [
        "test_79803_defaults", "test_user_defaults",
        "test_79803_write_patterns", "test_79803_read_write_and_access", "test_user_read_write_and_access",
        "test_user_dadc_registers",
        "test_bus_select_and_bank_isolation",
        "test_page_control_register_permissions",
        "test_live_read_only_status",
        "test_reset_restores_defaults",
        "test_otp_defaults_and_register_rw", "test_otp_buffer_direct",
        "test_otp_buffer_indirect",
    ]
    report = {}
    missing = []
    for case in cases:
        file = COV_DIR / f"{case}.json"
        if not file.exists():
            report[case] = {"case_passed": False}
            missing.append(case)
        else:
            report[case] = json.loads(file.read_text())
    bins = [(f"{case}.{name}", bool(value)) for case, values in report.items() for name, value in values.items()]
    summary = {"run_id": RUN_ID, "hit": sum(value for _, value in bins), "total": len(bins), "cases": report}
    out = Path("results")
    out.mkdir(exist_ok=True)
    (out / "coverage.json").write_text(json.dumps(summary, indent=2))
    lines = ["# Register and OTP buffer functional coverage", "", f"Hit: {summary['hit']}/{summary['total']}", "", "| Bin | Result |", "|---|---|"]
    lines.extend(f"| {name} | {'PASS' if value else 'NOT HIT'} |" for name, value in bins)
    (out / "coverage.md").write_text("\n".join(lines) + "\n")
    dut._log.info("Coverage: %d/%d bins; results/coverage.json and results/coverage.md", summary['hit'], summary['total'])
    if missing:
        dut._log.warning("Coverage misses failed or unrun cases: %s", ", ".join(missing))
