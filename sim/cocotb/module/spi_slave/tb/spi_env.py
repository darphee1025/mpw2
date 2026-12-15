"""Reusable module verification fixtures, drivers and monitors."""
from cocotb.triggers import RisingEdge, Timer


async def pulse_monitor(dut, counts, running, max_widths):
    names = [
        "frame_event_o",
        "frame_valid_o",
        "protocol_error_o",
        "err_spi_frame_set_o",
        "err_spi_crc_set_o",
        "err_spi_to_set_o",
        "spi_add_invalid_set_o",
        "rd_0x00_en_o",
    ]
    widths = {name: 0 for name in names}
    while running[0]:
        await RisingEdge(dut.clk_i)
        for name in names:
            if int(getattr(dut, name).value):
                counts[name] += 1
                widths[name] += 1
                max_widths[name] = max(max_widths[name], widths[name])
            else:
                widths[name] = 0

async def clock_spi_bits(dut, frame, clocks, half_period_ns=50):
    """Clock an already-open frame without closing CSN."""
    value = 0
    for cycle, bit in enumerate(range(23, 23 - clocks, -1)):
        dut.mosi_i.value = (frame >> bit) & 1 if bit >= 0 else 0
        await Timer(half_period_ns, unit="ns")
        dut.sck_i.value = 1
        value = (value << 1) | int(dut.miso_o.value)
        await Timer(half_period_ns, unit="ns")
        dut.sck_i.value = 0
    return value

async def reset_dut(dut):
    dut.csn_i.value = 1
    dut.sck_i.value = 0
    dut.mosi_i.value = 0
    dut.rst_n_i.value = 0
    await Timer(100, unit="ns")
    dut.rst_n_i.value = 1
    await Timer(180, unit="ns")
