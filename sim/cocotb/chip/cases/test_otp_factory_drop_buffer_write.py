"""Finish an accepted OTP buffer bus write when factory mode drops."""
import cocotb
from cocotb.triggers import RisingEdge, Timer, with_timeout
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write


@cocotb.test()
async def test_otp_factory_drop_buffer_write(dut):
    dut._log.info('OTP authorization: drop factory during accepted buffer write')
    await initialize(dut)
    await factory(dut, True)
    await otp_write(dut, 0x0a, 0x20)
    async def drop_after_accept():
        await RisingEdge(dut.dbg_otp_write_pending)
        dut.A2D_FACTORY_TEST_MODE_VDD1P8V.value = 0
        dut._log.info('Factory deasserted while OTP buffer transaction pending')
    drop = cocotb.start_soon(drop_after_accept())
    await Timer(1, unit='ns')
    await otp_write(dut, 0x0b, 0x5a)
    await with_timeout(drop, 100, 'us')
    assert await otp_read(dut, 0x0b) == 0x5a, 'accepted buffer write did not finish'
    await otp_write(dut, 0x0b, 0xa5, error=True)
    assert await otp_read(dut, 0x0b) == 0x5a, 'new buffer write succeeded outside factory mode'
    dut._log.info('PASS: accepted buffer write completed, subsequent write rejected')
