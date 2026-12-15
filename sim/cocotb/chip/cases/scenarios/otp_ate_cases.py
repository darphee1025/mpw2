"""Manual ATE pulse boundary scenarios at the chip macro wrapper pins."""
from tb.chip_env import initialize
from tb.otp_bfm import factory, otp_read, otp_write, physical_image
from tb.otp_ate_pulse import pulse


async def ate_case(dut, *, write, width_ns, invalid, strict_recipe=False):
    address = 0xb0
    image = physical_image()
    image[address] = 0 if write else 0xa5
    await initialize(dut, vpp=1, otp_image=image)
    await factory(dut, True)
    await otp_write(dut, 0x04, address)
    await otp_write(dut, 0x05, 0x80)
    await otp_write(dut, 0x00, 1)
    await otp_write(dut, 0x01, 3)
    measured_ps = await pulse(dut, write=write, width_ns=width_ns)
    # This independent observer checks the FF model limits, not silicon PVT.
    violates = width_ns < 100000 if write else not (18 <= width_ns <= 2000)
    assert violates == invalid, f'ATE timing classification mismatch at {width_ns} ns'
    if strict_recipe:
        assert measured_ps != 100000 * 1000, '100001 ns unexpectedly equals nominal 100000 ns recipe'
    if write:
        await pulse(dut, write=False, width_ns=72)
    if write or not invalid:
        await otp_write(dut, 0x07, 0x20)
        actual = await otp_read(dut, 0x06)
        expected = (0 if invalid else 0x80) if write else 0xa5
        assert actual == expected, f'ATE readback expected {expected:02x}, got {actual:02x}'
    dut._log.info('PASS: ATE %s CK=%d ns model-limit violation=%d; measured=%d ps',
                  'FIRE' if write else 'LOAD', width_ns, invalid, measured_ps)
