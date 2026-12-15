"""Chip SPI transport and protocol encoding."""
from cocotb.triggers import Timer

def crc_msb(data, width, bit_count, polynomial, initial):
    crc = initial
    mask = (1 << width) - 1
    for bit_idx in range(bit_count - 1, -1, -1):
        feedback = ((data >> bit_idx) & 1) ^ ((crc >> (width - 1)) & 1)
        crc = (crc << 1) & mask
        if feedback:
            crc ^= polynomial
    return crc


def crc3(data):
    return crc_msb(data, 3, 21, 0b011, 0b100)


def crc4(data):
    return crc_msb(data, 4, 20, 0b0011, 0b0100)


def command(write, addr7, data, crc4_mode=False, direct_bit7=0, reserved=0):
    frame = ((write & 1) << 23) | ((addr7 & 0x7F) << 16) | ((data & 0xFF) << 8)
    frame |= (direct_bit7 & 1) << 7
    if crc4_mode:
        frame |= (reserved & 0x7) << 4
        return frame | crc4(frame >> 4)
    frame |= (reserved & 0xF) << 3
    return frame | crc3(frame >> 3)


def response_data(frame):
    return (frame >> 4) & 0xFF


def response_crc_ok(frame, crc4_mode):
    if crc4_mode:
        return (frame & 0xF) == crc4(frame >> 4)
    return (frame & 0x7) == crc3(frame >> 3)


async def transfer(dut, tx, *, half_period_ns=50, gap_ns=500):
    rx = 0
    dut.A2D_CSN_VDD1P8V.value = 0
    await Timer(40, unit='ns')
    for bit in range(23, -1, -1):
        dut.A2D_MOSI_VDD1P8V.value = (tx >> bit) & 1
        await Timer(half_period_ns, unit='ns')
        dut.A2D_SCK_VDD1P8V.value = 1
        await Timer(1, unit='ns')
        rx = (rx << 1) | int(dut.D2A_MISO_VDD1P8V.value)
        await Timer(half_period_ns - 1, unit='ns')
        dut.A2D_SCK_VDD1P8V.value = 0
    dut.A2D_CSN_VDD1P8V.value = 1
    await Timer(gap_ns, unit='ns')
    dut._log.info('SPI FRAME tx=%06x rx=%06x (response to previous frame)', tx, rx)
    return rx


async def write(dut, addr, value):
    dut._log.info('SPI WRITE addr=0x%02x data=0x%02x', addr, value)
    await transfer(dut, command(1, addr, value))


async def read(dut, addr):
    dut._log.info('SPI READ addr=0x%02x', addr)
    await transfer(dut, command(0, addr, 0))
    response = await transfer(dut, command(0, 1, 0))
    dut._log.info('SPI READ RESULT addr=0x%02x data=0x%02x status=0x%02x crc_ok=%d',
                  addr, response_data(response), (response >> 19) & 0x1f,
                  response_crc_ok(response, False))
    assert response_crc_ok(response, False), f'bad response CRC: {response:06x}'
    return response_data(response)


async def page1(dut):
    dut._log.info('SPI PAGE: unlock and select user page via addr=0x69')
    for value in (1, 2, 3, 0x20): await write(dut, 0x69, value)

