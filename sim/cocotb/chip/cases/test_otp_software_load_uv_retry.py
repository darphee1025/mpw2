"""Interrupt software LOAD_ALL with VRRUV and verify reload recovery."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, buffer_read, wait_idle, physical_image


@cocotb.test()
async def test_otp_software_load_uv_retry(dut):
    dut._log.info('OTP software LOAD_ALL: VRRUV interrupt and restart')
    await initialize(dut)
    await factory(dut, True)
    image = physical_image()
    await otp_write(dut, 0x0a, 0x20)
    await otp_write(dut, 0x0b, 0x5a)
    assert not (await otp_read(dut, 0x10) & 2), 'buffer update did not invalidate image'
    await otp_write(dut, 0x07, 1)
    for _ in range(100):
        if int(dut.D2A_OTP_SEL_VDD1P8V.value):
            break
        await Timer(1, unit='us')
    else:
        raise AssertionError('software LOAD did not start')
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 1
    await Timer(20, unit='us')
    assert not int(dut.dbg_otp_image_valid.value), 'interrupted image became valid'
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'macro selected after VRRUV interruption'
    dut.A2D_OTP_VRRUV_VDD1P8V.value = 0
    await Timer(50, unit='us')
    assert not int(dut.D2A_OTP_SEL_VDD1P8V.value), 'reload started before requalification'
    state = await wait_idle(dut)
    assert state & 1 and (await otp_read(dut, 0x10)) & 0x0a == 2, 'LOAD retry did not publish valid image'
    assert await buffer_read(dut, 0x20) == image[0x20], 'LOAD retry did not restore buffer'
    dut._log.info('PASS: interrupted software LOAD restarted and restored buffer')
