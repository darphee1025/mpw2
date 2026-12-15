"""Deterministic OTP physical images for chip-level ECC/CRC scenarios."""
import random


def sec_encode(data):
    parity, position = 0, 1
    for byte in data:
        for bit in range(8):
            while position & (position - 1) == 0:
                position += 1
            if byte & (1 << bit):
                parity ^= position
            position += 1
    return parity


def crc16(data):
    result = 0xffff
    for byte in data:
        result ^= byte
        for _ in range(8):
            result = (result >> 1) ^ (0xa001 if result & 1 else 0)
    return result


def page_image(info, payload):
    result = bytearray([info]) + bytearray(payload)
    if not (info & 4):
        codes = [sec_encode(payload[:40]), sec_encode(payload[40:80]), sec_encode(payload[80:121])]
        result = bytearray([info]) + bytearray(payload[:121])
        result += bytes([codes[0] & 255, codes[1] & 255, codes[2] & 255,
                         ((codes[0] >> 8) & 1) | (((codes[1] >> 8) & 1) << 1) | (((codes[2] >> 8) & 1) << 2)])
    assert len(result) == 126
    result += crc16(result).to_bytes(2, 'little')
    return result


def selected_page_image(page, ecc_enabled):
    info = (2 if page == 2 else 0) | (0 if ecc_enabled else 4)
    length = 121 if ecc_enabled else 125
    rng = random.Random(0x79612 + page * 100 + int(ecc_enabled))
    payload1 = bytearray(rng.randrange(256) for _ in range(length))
    payload2 = bytearray(rng.randrange(256) for _ in range(length))
    payload1[0] = 0
    payload2[0] = 0
    physical = page_image(info, payload1) + page_image(info, payload2)[1:] + bytes([0])
    return bytearray(physical), (payload1 if page == 1 else payload2)
