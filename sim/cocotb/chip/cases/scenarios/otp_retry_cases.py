"""FIRE retry and exhausted-soak checks with testbench-only fault injection."""
import cocotb
from cocotb.triggers import Timer
from tb.chip_env import initialize
from tb.otp_bfm import (factory, otp_read, otp_write, run_command, read_physical,
                        monitor_program_pulses, set_programmability)


async def retry_case(dut, *, byte_mode, succeeds):
    await initialize(dut, vpp=1)
    await factory(dut, True)
    address, bit = 0xa3, 3
    assert await read_physical(dut, address) == 0, 'test byte not initially blank'
    await set_programmability(dut, False)
    await otp_write(dut, 0x04, address)
    await otp_write(dut, 0x05 if byte_mode else 0x09, (1 << bit) if byte_mode else bit)
    pulses = []
    monitor = cocotb.start_soon(monitor_program_pulses(dut, pulses))
    async def recover_after_two_soaks():
        while len(pulses) < 3:
            await Timer(10, unit='us')
        await set_programmability(dut, True)
    recovery = cocotb.start_soon(recover_after_two_soaks()) if succeeds else None
    try:
        state = await run_command(dut, 4 if byte_mode else 0x10, timeout_us=6500)
    finally:
        monitor.cancel()
        if recovery is not None:
            recovery.cancel()
    error = await otp_read(dut, 0x0d)
    events = await otp_read(dut, 0x0c)
    assert all((addr, data) == (address, 1 << bit) for addr, data, _ in pulses), pulses
    assert not int(dut.D2A_OTP_VPP_EN_VDD1P8V.value), 'VPP not released'
    assert events & 2, f'FIRE completion event missing: {events:02x}'
    if succeeds:
        assert len(pulses) >= 4 and error == 0 and (state & 0x18) == 0x18, (pulses, error, state)
        expected = 1 << bit
    else:
        assert len(pulses) == 11 and error == 3 and (state & 0x18) == 0x08, (pulses, error, state)
        assert await otp_read(dut, 0x0e) == address
        detail = await otp_read(dut, 0x0f)
        assert detail & 7 == bit and (detail >> 3) in (3, 5), f'bad fail detail {detail:02x}'
        assert events & 4, f'operation-error event missing: {events:02x}'
        expected = 0
    assert await read_physical(dut, address) == expected, 'post-retry macro readback mismatch'
    dut._log.info('PASS FIRE %s: success=%d pulses=%d error=%d',
                  'byte' if byte_mode else 'bit', succeeds, len(pulses), error)
