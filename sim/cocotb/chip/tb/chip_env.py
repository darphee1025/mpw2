"""Chip initialization and startup checks."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer

async def initialize(dut, *, vrruv=0, complete=True, clk_period_ns=35.72, vpp=0, otp_image=None):
    from tb.otp_bfm import physical_image
    inputs = {
        'A2D_RST_N_VDD1P8V': 0, 'A2D_MOSI_VDD1P8V': 0,
        'A2D_SCK_VDD1P8V': 0, 'A2D_CSN_VDD1P8V': 1,
        'A2D_IH1_N_VDD1P8V': 1, 'A2D_IH2_N_VDD1P8V': 1, 'A2D_IH3_N_VDD1P8V': 1,
        'A2D_IL1_VDD1P8V': 0, 'A2D_IL2_VDD1P8V': 0, 'A2D_IL3_VDD1P8V': 0,
        'A2D_DADC_INIT_DONE_VDD1P8V': 0, 'A2D_DADC_CONV_END_VDD1P8V': 0,
        'A2D_DADC_DATA_OUT1_VDD1P8V': 0, 'A2D_DADC_DATA_OUT2_VDD1P8V': 0,
        'A2D_DADC_DATA_OUT3_VDD1P8V': 0, 'A2D_REG_VDD1P8V': 0,
        'A2D_OTP_EHV_VDD5P0V': 1, 'A2D_OTP_VRRUV_VDD1P8V': vrruv,
        'A2D_OTP_CK_VDD1P8V': 0, 'A2D_OTP_SEL_VDD1P8V': 0, 'A2D_OTP_WE_VDD1P8V': 0,
        'A2D_SCAN_MODE_VDD1P8V': 0, 'A2D_SCAN_CLK_VDD1P8V': 0,
        'A2D_SCAN_RST_N_VDD1P8V': 1, 'A2D_SCAN_EN_VDD1P8V': 0,
        'A2D_SCAN_FAST_VDD1P8V': 0, 'A2D_SCAN_DI0_VDD1P8V': 0,
        'A2D_FACTORY_TEST_MODE_VDD1P8V': 0, 'A2D_PLL_BYPASS_VDD1P8V': 0,
        'A2D_PLL_RESET_N_VDD1P8V': 0, 'A2D_ATE_CLK_VDD1P8V': 0,
    }
    for name, value in inputs.items(): getattr(dut, name).value = value
    dut.tb_otp_seed_we.value = 0
    dut.tb_otp_seed_addr.value = 0
    dut.tb_otp_seed_data.value = 0
    dut.tb_otp_programmability_we.value = 0
    dut.tb_otp_programmability_data.value = 0xffffffff
    dut.OTP_VRR.value = 1
    dut.OTP_VREF.value = 1
    dut.OTP_VPP.value = vpp
    # Use integer picoseconds to avoid floating-point precision errors in
    # Cocotb when a clock period such as 32.48 ns lies exactly on the grid.
    clk_period_ps = round(clk_period_ns * 1000)
    cocotb.start_soon(Clock(dut.A2D_CLK28M_VV1P8V, clk_period_ps, unit='ps').start())
    await Timer(200, unit='ns')
    image = physical_image() if otp_image is None else otp_image
    assert len(image) == 256, 'physical OTP seed image must contain 256 bytes'
    for index, value in enumerate(image):
        await FallingEdge(dut.A2D_CLK28M_VV1P8V)
        dut.tb_otp_seed_addr.value = index
        dut.tb_otp_seed_data.value = value
        dut.tb_otp_seed_we.value = 1
    await FallingEdge(dut.A2D_CLK28M_VV1P8V)
    dut.tb_otp_seed_we.value = 0
    dut.tb_otp_programmability_we.value = 1
    await FallingEdge(dut.A2D_CLK28M_VV1P8V)
    dut.tb_otp_programmability_we.value = 0
    dut.A2D_RST_N_VDD1P8V.value = 1
    if complete:
        await startup(dut)


async def startup(dut, *, timeout_us=3500, expect_valid=True, expect_lbist=True):
    seen_lbist = False
    for _ in range(timeout_us):
        await Timer(1, unit='us')
        done, released = int(dut.dbg_otp_done.value), int(dut.dbg_core_rst_n.value)
        seen_lbist |= bool(int(dut.dbg_lbist_start.value))
        assert done or not released, 'core reset released before OTP load attempt finished'
        if done and released:
            assert bool(int(dut.dbg_otp_image_valid.value)) == expect_valid, 'unexpected OTP image validity'
            assert bool(int(dut.dbg_otp_crc_err.value)) != expect_valid, 'unexpected OTP CRC result'
            assert seen_lbist == expect_lbist, f'unexpected startup LBIST observation: {seen_lbist}'
            dut._log.info('Startup: otp_done=%d core_rst_n=%d crc_err=%d image_valid=%d', done, released,
                          int(dut.dbg_otp_crc_err.value), int(dut.dbg_otp_image_valid.value))
            assert int(dut.dbg_lbist_start.value) == 0
            await Timer(1, unit='us')
            return
    raise AssertionError(f'startup did not complete within {timeout_us} us')

