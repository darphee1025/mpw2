"""OTP access through the chip SPI pins, using bank-local offsets."""
from cocotb.triggers import Timer
from tb.spi_bfm import command, transfer, response_crc_ok, response_data

OTP_BASE = 0x6a


async def factory(dut, enabled):
    dut._log.info('OTP FACTORY MODE: %s', 'enable' if enabled else 'disable')
    dut.A2D_FACTORY_TEST_MODE_VDD1P8V.value = int(enabled)
    await Timer(1, unit='us')


async def transaction(dut, offset, *, write=False, value=0, error=False, half_period_ns=50, gap_ns=500):
    address = OTP_BASE + offset
    assert 0x6a <= address <= 0x7f, f'OTP offset {offset:02x} outside bank'
    await transfer(dut, command(int(write), address, value), half_period_ns=half_period_ns, gap_ns=gap_ns)
    rsp = await transfer(dut, command(0, 1, 0), half_period_ns=half_period_ns, gap_ns=gap_ns)
    status = (rsp >> 19) & 0x1f
    actual_error = bool(status & 0x08)
    result = response_data(rsp)
    crc_ok = response_crc_ok(rsp, False)
    dut._log.info('OTP SPI %s addr=0x%02x offset=0x%02x wdata=0x%02x rdata=0x%02x status=0x%02x error=%d expected_error=%d crc_ok=%d',
                  'WRITE' if write else 'READ', address, offset, value, result, status,
                  actual_error, error, crc_ok)
    assert crc_ok, f'OTP SPI response CRC failed: {rsp:06x}'
    assert actual_error == error, f'OTP {"write" if write else "read"} {address:02x}: status {status:02x}, expected error={error}'
    return result


async def otp_read(dut, offset, *, error=False, half_period_ns=50, gap_ns=500):
    return await transaction(dut, offset, error=error, half_period_ns=half_period_ns, gap_ns=gap_ns)


async def otp_write(dut, offset, value, *, error=False):
    return await transaction(dut, offset, write=True, value=value, error=error)


async def wait_idle(dut, timeout_us=4000):
    from cocotb.utils import get_sim_time
    deadline_ns = float(get_sim_time(unit='ns')) + timeout_us * 1000
    while float(get_sim_time(unit='ns')) < deadline_ns:
        state = await otp_read(dut, 0x08)
        if not (state & 0x06):
            return state
        await Timer(10, unit='us')
    raise AssertionError('OTP operation remained busy')


async def run_command(dut, command_value, *, timeout_us=4000):
    command_name = {1: 'LOAD_ALL', 2: 'LOAD_BYTE', 4: 'FIRE_BYTE',
                    0x10: 'FIRE_BIT', 0x20: 'MANUAL_SAMPLE'}.get(command_value, 'UNKNOWN')
    dut._log.info('OTP COMMAND: %s (0x%02x), timeout=%d us', command_name, command_value, timeout_us)
    await otp_write(dut, 0x07, command_value)
    state = await wait_idle(dut, timeout_us=timeout_us)
    dut._log.info('OTP COMMAND COMPLETE: %s state=0x%02x', command_name, state)
    return state


async def buffer_read(dut, index, *, error=False):
    await otp_write(dut, 0x0a, index)
    return await otp_read(dut, 0x0b, error=error)


def physical_image():
    import os
    from pathlib import Path
    image = [0] * 256
    index = 0
    image_path = Path(os.environ.get('OTP_IMAGE', Path(__file__).resolve().parents[4] / 'model/otp/otp_init.txt'))
    for line in image_path.read_text().splitlines():
        for token in line.split('//', 1)[0].split():
            if token.startswith('@'):
                index = int(token[1:], 16)
            else:
                image[index] = int(token, 16)
                index += 1
    return image


async def monitor_program_pulses(dut, pulses):
    from cocotb.triggers import RisingEdge, FallingEdge
    from cocotb.utils import get_sim_time
    while True:
        await RisingEdge(dut.dbg_otp_macro_ck)
        await Timer(1, unit='ns')
        if int(dut.dbg_otp_macro_we.value):
            assert int(dut.dbg_otp_macro_sel.value), 'program CK without macro SEL'
            assert int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'program CK without VPP request'
            address = int(dut.dbg_otp_macro_addr.value)
            data = int(dut.dbg_otp_macro_data.value)
            assert data and not (data & (data - 1)), f'program data not one-hot: {data:02x}'
            start = get_sim_time(unit='ns')
            await FallingEdge(dut.dbg_otp_macro_ck)
            width = float(get_sim_time(unit='ns') - start) + 1
            pulses.append((address, data, width))
            dut._log.info('OTP program pulse addr=%02x data=%02x CK width=%.2f ns', address, data, width)


async def read_physical(dut, address):
    await otp_write(dut, 0x04, address)
    await run_command(dut, 2)
    return await otp_read(dut, 0x06)


async def set_programmability(dut, enabled):
    """Inject model-only programming success/failure without editing the model."""
    dut.tb_otp_programmability_data.value = 0xffffffff if enabled else 0
    dut.tb_otp_programmability_we.value = 1
    await Timer(100, unit='ns')
    dut.tb_otp_programmability_we.value = 0
