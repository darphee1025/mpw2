"""Reusable module verification fixtures, drivers and monitors."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer

SPEC, USER, OTP, RAW = range(4)


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 35.72, unit="ns").start())
    for signal in ("req_i", "sel_i", "write_i", "bank_i", "addr_i", "wdata_i",
                   "spec_ro_i", "user_ro_i", "otp_diag_i",
                   "conf_mode_i", "page_unlock_i", "page0_set_i", "frame_allow_i",
                   "err_spi_crc_i", "err_ind_hs1_i", "st_hs_clr_i", "otp_busy_i",
                   "otp_load_ready_i", "otp_image_status_i", "otp_events_i", "otp_result_we_i", "otp_result_i",
                   "load_busy_i", "load_we_i", "load_addr_i", "load_data_i", "page_all_i"):
        getattr(dut, signal).value = 0
    dut.rst_n_i.value = 0
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    await FallingEdge(dut.clk_i)
    dut.rst_n_i.value = 1
    for _ in range(4):
        await RisingEdge(dut.clk_i)

async def bus(dut, bank, addr, write=False, data=0, error=False, command=None):
    await FallingEdge(dut.clk_i)
    dut.bank_i.value = bank
    dut.addr_i.value = addr
    dut.wdata_i.value = data
    dut.write_i.value = int(write)
    dut.req_i.value = 1
    dut.sel_i.value = 1
    for _ in range(100):
        await Timer(1, unit="ns")
        if int(dut.ready_o.value):
            actual_error = int(dut.error_o.value)
            assert actual_error == int(error), (
                f"bank={bank} {'write' if write else 'read'} addr=0x{addr:02x} "
                f"data=0x{data:02x}: error={actual_error}, expected={int(error)}"
            )
            if bank == RAW:
                update = int(dut.raw_sw_update_o.value)
                expected_update = int(write and not error)
                assert update == expected_update, (
                    f"raw buffer @0x{addr:02x}: sw_update={update}, expected={expected_update}"
                )
            await RisingEdge(dut.clk_i)
            await Timer(2, unit="ns")
            value = int(dut.rdata_o.value)
            if command is not None:
                assert int(dut.otp_cmd_o.value) == command, (
                    f"OTP command expected 0x{command:02x}, got 0x{int(dut.otp_cmd_o.value):02x}"
                )
            break
        await RisingEdge(dut.clk_i)
        await FallingEdge(dut.clk_i)
    else:
        raise AssertionError(f"bank={bank} addr=0x{addr:02x}: timeout")
    await FallingEdge(dut.clk_i)
    dut.req_i.value = 0
    dut.sel_i.value = 0
    await RisingEdge(dut.clk_i)
    return value
