"""Ensure an accepted automatic FIRE finishes if factory permission drops."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, wait_idle, read_physical


@cocotb.test()
async def test_otp_factory_drop_during_fire(dut):
    dut._log.info('OTP authorization: automatic FIRE in flight on factory exit')
    await initialize(dut, vpp=1)
    await factory(dut, True)
    address, bit = 0xa9, 2
    assert await read_physical(dut, address) == 0
    await otp_write(dut, 0x04, address)
    await otp_write(dut, 0x09, bit)
    await otp_write(dut, 0x07, 0x10)
    for _ in range(100):
        if int(dut.dbg_otp_macro_we.value) and int(dut.dbg_otp_macro_ck.value):
            break
        await Timer(1, unit='us')
    else:
        raise AssertionError('program pulse did not start')
    await factory(dut, False)
    assert int(dut.dbg_otp_macro_we.value) and int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'accepted program pulse was interrupted'
    await otp_write(dut, 0x04, 0xaa, error=True)
    state = await wait_idle(dut)
    assert state & 0x18 == 0x18, f'accepted FIRE did not finish successfully: {state:02x}'
    await factory(dut, True)
    assert await read_physical(dut, address) == 1 << bit, 'FIRE readback mismatch after factory exit'
    dut._log.info('PASS: in-flight automatic FIRE completed; new normal-mode writes rejected')
