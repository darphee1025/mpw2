"""SPI frame codec and pin driver shared by SPI module suites."""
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

def response_status(frame):
    return (frame >> 19) & 0x1F

def response_addr_low7(frame):
    return (frame >> 12) & 0x7F

def response_addr_crc3(frame):
    return (((frame >> 3) & 1) << 7) | response_addr_low7(frame)

def response_crc_ok(frame, crc4_mode):
    if crc4_mode:
        return (frame & 0xF) == crc4(frame >> 4)
    return (frame & 0x7) == crc3(frame >> 3)

async def transfer(dut, frame, clocks=24, change_mode_at=None, half_period_ns=50):
    dut._log.info(
        "SPI TRANSFER: tx=0x%06X clocks=%d half_period=%dns mode_change_cycle=%s",
        frame, clocks, half_period_ns, change_mode_at,
    )
    value = 0
    dut.csn_i.value = 0
    await Timer(40, unit="ns")
    for cycle, bit in enumerate(range(23, 23 - clocks, -1)):
        if bit >= 0:
            dut.mosi_i.value = (frame >> bit) & 1
        else:
            dut.mosi_i.value = 0
        if change_mode_at is not None and cycle == change_mode_at:
            dut.spi_crc4_sel_i.value = 1
            dut.frame_bit7_en_i.value = 1
        await Timer(half_period_ns, unit="ns")
        dut.sck_i.value = 1
        value = (value << 1) | int(dut.miso_o.value)
        await Timer(half_period_ns, unit="ns")
        dut.sck_i.value = 0
    dut.csn_i.value = 1
    await Timer(500, unit="ns")
    dut._log.info("SPI RESPONSE: rx=0x%06X", value)
    return value
