"""Check register-to-ADC configuration and DSM/RDM read event routing."""
import cocotb
from cocotb.triggers import Timer

from tb.chip_env import initialize
from tb.spi_bfm import page1, read, write


@cocotb.test()
async def test_adc_register_connections(dut):
    dut._log.info('Check ADC configuration routing from the spec and user banks')
    await initialize(dut)
    # Configuration-mode inputs are tied low in this integration, so these
    # protected fields can only be checked at their register reset values.
    assert int(dut.dbg_adc_voltage_thresholds.value) == 0x07a095
    assert int(dut.dbg_adc_scd_filters.value) == 0x0e
    settings = ((0x25, 0x12), (0x26, 0x23), (0x27, 0x34),
                (0x28, 0x45), (0x29, 0x56), (0x2a, 0x67),
                (0x33, 0x25), (0x34, 0x1a))
    for address, value in settings:
        await write(dut, address, value)
        assert await read(dut, address) == value, f'readback failed at {address:02x}'
    assert int(dut.dbg_adc_scd_thresholds.value) == 0x122334455667
    assert int(dut.dbg_adc_scd_filters.value) == 0x0e
    assert int(dut.dbg_adc_marks.value) == ((0x25 << 6) | 0x1a)
    assert int(dut.dbg_adc_voltage_thresholds.value) == 0x07a095
    await page1(dut)
    await write(dut, 0x35, 0x08)
    await write(dut, 0x12, 0x80)
    # f_uv_cb/vdh/vs, 0x10 filter byte, OT filters, SADC divider.
    expected_filters = ((0x85 & 0x3f) << 13) | (0x50 << 5) | 2
    assert int(dut.dbg_adc_voltage_filters.value) == expected_filters
    dut._log.info('Check a held trigger bit produces one DADC-domain pulse per rising edge')
    trigger_count = 0
    trigger_last = 0
    watching_trigger = True

    async def monitor_trigger():
        nonlocal trigger_count, trigger_last
        while watching_trigger:
            await Timer(5, unit='ns')
            current = int(dut.dbg_adc_trigger_sync.value)
            if current and not trigger_last:
                trigger_count += 1
            trigger_last = current

    trigger_watcher = cocotb.start_soon(monitor_trigger())
    await write(dut, 0x12, 0x81)
    await Timer(1, unit='us')
    assert trigger_count == 1, f'held trigger generated {trigger_count} pulses'
    await write(dut, 0x12, 0x80)
    await write(dut, 0x12, 0x81)
    await Timer(1, unit='us')
    assert trigger_count == 2, f'two rising edges generated {trigger_count} pulses'
    watching_trigger = False
    await trigger_watcher
    for value in (1, 2, 3):
        await write(dut, 0x7f, value)

    dut._log.info('Check each accepted DSM/RDM read reaches the running DADC domain')
    seen = 0
    active = True

    async def monitor():
        nonlocal seen
        while active:
            await Timer(5, unit='ns')
            seen |= int(dut.dbg_adc_read_sync.value)

    watcher = cocotb.start_soon(monitor())
    for address in range(0x4e, 0x5a):
        await read(dut, address)
        expected = (1 << (address - 0x4e + 1)) - 1
        assert seen == expected, f'read {address:02x}: events {seen:03x}, expected {expected:03x}'
    active = False
    await watcher
    dut._log.info('PASS: ADC config mapping and all 12 read events')
