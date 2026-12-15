"""Chip-level selected-page ECC/CRC scenarios using seeded physical images."""
from tb.chip_env import initialize, startup
from tb.otp_bfm import otp_read
from tb.otp_images import selected_page_image


async def check_ecc(dut, page, ecc_enabled, kind):
    physical, payload = selected_page_image(page, ecc_enabled)
    data_address = 2 if page == 1 else 0x81
    crc_address = 0x7e if page == 1 else 0xfd
    if kind == 'single_bit':
        physical[data_address] ^= 1
    elif kind == 'single_bit_block2':
        physical[41 if page == 1 else 0xa8] ^= 1
    elif kind == 'single_bit_block3':
        physical[81 if page == 1 else 0xd0] ^= 1
    elif kind == 'ecc_parity':
        physical[122 if page == 1 else 0xf9] ^= 1
    elif kind == 'double_bit':
        physical[data_address] ^= 3
    elif kind == 'crc_bit':
        physical[crc_address] ^= 1
    elif kind == 'data_error':
        physical[data_address] ^= 1
    elif kind != 'nominal':
        raise AssertionError(f'unknown ECC scenario {kind}')
    expected_valid = kind in ('nominal', 'single_bit', 'single_bit_block2', 'single_bit_block3', 'ecc_parity')
    dut._log.info('OTP ECC/CRC: physical page=%d ECC=%d corruption=%s', page, ecc_enabled, kind)
    await initialize(dut, complete=False, otp_image=physical)
    await startup(dut, expect_valid=expected_valid, expect_lbist=False)
    image = await otp_read(dut, 0x10)
    ecc = await otp_read(dut, 0x11)
    page_status = await otp_read(dut, 0x12)
    dut._log.info('OTP ECC/CRC result image=%02x ecc=%02x page=%02x payload0=%02x payload1=%02x',
                  image, ecc, page_status, int(dut.dbg_otp_payload0.value), int(dut.dbg_otp_payload1.value))
    assert bool(image & 2) == expected_valid
    assert bool(image & 8) != expected_valid
    assert int(dut.dbg_otp_active_page.value) == (page == 2)
    if expected_valid:
        assert int(dut.dbg_otp_payload0.value) == payload[0]
        assert int(dut.dbg_otp_payload1.value) == payload[1], 'corrected payload byte mismatch'
        assert int(dut.dbg_otp_payload40.value) == payload[40], 'block 2 payload mismatch'
        assert int(dut.dbg_otp_payload80.value) == payload[80], 'block 3 payload mismatch'
        assert (page_status & 0x0f) == (0x05 if page == 1 else 0x0a), f'bad page status {page_status:02x}'
        if kind in ('single_bit', 'single_bit_block2', 'single_bit_block3', 'ecc_parity'):
            assert ecc & 7, 'SEC correction indication not asserted'
            assert page_status & (0x10 if page == 1 else 0x20), 'page ECC correction indication not asserted'
    else:
        assert int(dut.dbg_otp_payload0.value) == 0 and int(dut.dbg_otp_payload1.value) == 0, 'invalid payload was published'
    dut._log.info('PASS: page=%d ECC=%d case=%s', page, ecc_enabled, kind)
