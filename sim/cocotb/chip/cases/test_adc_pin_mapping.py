"""Independent dig_top case: test_adc_pin_mapping."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize, startup
from tb.spi_bfm import command, read, write, transfer, page1


@cocotb.test()
async def test_adc_pin_mapping(dut):
    dut._log.info('dig_top SPI user page, inactive threshold and analog control pins')
    await initialize(dut)
    await page1(dut)
    for addr, value in ((0x15, 0xa1), (0x16, 0xb2), (0x17, 0xc3)):
        await write(dut, addr, value)
        actual = await read(dut, addr)
        assert actual == value, f'user addr {addr:02x} expected {value:02x} got {actual:02x}'
    pins = tuple(int(getattr(dut, f'D2A_DADC_COMP_VTH{i}_VDD1P8V').value) for i in (1,2,3))
    assert pins == (0, 0, 0), f'uninitialized ADC thresholds should be zero, got {pins}'
    dut._log.info('Enable DADC clock and check automatic idle-mode ADC enable')
    await write(dut, 0x12, 0x80)
    await Timer(1, unit='us')
    adc_enable = int(dut.D2A_DADC_EN_VDD1P8V.value)
    assert adc_enable == 0b111, f'automatic DADC enables expected 111, got {adc_enable:03b}'
    await write(dut, 0x14, 0x95)
    mode = int(dut.D2A_DADC_COMP_MODE_VDD1P8V.value)
    assert mode == 5, f'comparator mode expected 5 got {mode}'
    for value in (0x40, 0x00):
        await write(dut, 0x41, value)
        actual = int(dut.D2A_BYPASS_ADC_ANA_VDD1P8V.value)
        assert actual == (value >> 6), f'bypass write {value:02x} output {actual}'
    dut._log.info('PASS: threshold registers read back, inactive thresholds zero, mode and bypass pins respond')
