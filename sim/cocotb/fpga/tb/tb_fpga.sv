`timescale 1ns/10ps
module tb_fpga (
    input logic  A2D_CLK28M_VV1P8V,
    input logic  tb_otp_seed_we,
    input logic [7:0] tb_otp_seed_addr,
    input logic [7:0] tb_otp_seed_data,
    input logic tb_otp_programmability_we,
    input logic [31:0] tb_otp_programmability_data,
    input logic  A2D_RST_N_VDD1P8V,
    input logic  A2D_MOSI_VDD1P8V,
    input logic  A2D_SCK_VDD1P8V,
    input logic  A2D_CSN_VDD1P8V,
    output logic  D2A_MISO_VDD1P8V,
    input logic  A2D_IH1_N_VDD1P8V,
    input logic  A2D_IH2_N_VDD1P8V,
    input logic  A2D_IH3_N_VDD1P8V,
    input logic  A2D_IL1_VDD1P8V,
    input logic  A2D_IL2_VDD1P8V,
    input logic  A2D_IL3_VDD1P8V,
    output logic  D2A_GH1_VDD1P8V,
    output logic  D2A_GH2_VDD1P8V,
    output logic  D2A_GH3_VDD1P8V,
    output logic  D2A_GL1_VDD1P8V,
    output logic  D2A_GL2_VDD1P8V,
    output logic  D2A_GL3_VDD1P8V,
    input logic [2:0] A2D_DADC_INIT_DONE_VDD1P8V,
    input logic [2:0] A2D_DADC_CONV_END_VDD1P8V,
    input logic [7:0] A2D_DADC_DATA_OUT1_VDD1P8V,
    input logic [7:0] A2D_DADC_DATA_OUT2_VDD1P8V,
    input logic [7:0] A2D_DADC_DATA_OUT3_VDD1P8V,
    output logic [2:0] D2A_DADC_EN_VDD1P8V,
    output logic  D2A_DADC_CLK_VDD1P8V,
    output logic [2:0] D2A_DADC_EN_CONV_VDD1P8V,
    output logic [2:0] D2A_DADC_RESET_N_VDD1P8V,
    output logic [3:0] D2A_DADC_SAR_STEPS_VDD1P8V,
    output logic [2:0] D2A_DADC_HSVDS_VDD1P8V,
    output logic [2:0] D2A_DADC_SENSE_EN_VDD1P8V,
    output logic  D2A_DADC_SEL_VDHX_VDD1P8V,
    output logic [2:0] D2A_DADC_COMP_MODE_VDD1P8V,
    output logic [7:0] D2A_DADC_COMP_VTH1_VDD1P8V,
    output logic [7:0] D2A_DADC_COMP_VTH2_VDD1P8V,
    output logic [7:0] D2A_DADC_COMP_VTH3_VDD1P8V,
    output logic  D2A_BYPASS_ADC_ANA_VDD1P8V,
    output logic [79:0] D2A_REG_VDD1P8V,
    input logic [39:0] A2D_REG_VDD1P8V,
    input logic  A2D_OTP_EHV_VDD5P0V,
    input logic  A2D_OTP_VRRUV_VDD1P8V,
    input logic  A2D_OTP_CK_VDD1P8V,
    input logic  A2D_OTP_SEL_VDD1P8V,
    input logic  A2D_OTP_WE_VDD1P8V,
    output logic  D2A_OTP_CK_VDD1P8V,
    output logic  D2A_OTP_SEL_VDD1P8V,
    output logic  D2A_OTP_WE_VDD1P8V,
    output logic  D2A_OTP_VPP_EN_VDD1P8V,
    output logic [1:0] D2A_OTP_VRR_CTRL_VDD1P8V,
    inout wire  OTP_VREF,
    inout wire  OTP_VDD,
    inout wire  OTP_VSS,
    inout wire  OTP_VPP,
    inout wire  OTP_VRR,
    input logic  A2D_SCAN_MODE_VDD1P8V,
    input logic  A2D_SCAN_CLK_VDD1P8V,
    input logic  A2D_SCAN_RST_N_VDD1P8V,
    input logic  A2D_SCAN_EN_VDD1P8V,
    input logic  A2D_SCAN_FAST_VDD1P8V,
    input logic  A2D_SCAN_DI0_VDD1P8V,
    output logic  D2A_SCAN_DO0_VDD1P8V,
    input logic  A2D_FACTORY_TEST_MODE_VDD1P8V,
    output logic  D2A_SCAN_MODE_OUT_VDD1P8V,
    output logic  D2A_SCAN_FAST_OUT_VDD1P8V,
    output logic  D2A_EN_IDDQ_VDD1P8V,
    input logic  A2D_PLL_BYPASS_VDD1P8V,
    output logic  D2A_PLL_BYPASS_VDD1P8V,
    input logic  A2D_PLL_RESET_N_VDD1P8V,
    input logic  A2D_ATE_CLK_VDD1P8V,
    output wire dbg_otp_done,
    output wire dbg_core_rst_n,
    output wire dbg_otp_crc_err,
    output wire dbg_otp_image_valid,
    output wire dbg_lbist_start,
    output wire dbg_otp_macro_ck,
    output wire dbg_otp_macro_sel,
    output wire dbg_otp_macro_we,
    output wire [7:0] dbg_otp_macro_addr,
    output wire [7:0] dbg_otp_macro_data,
    output wire [7:0] dbg_otp_payload0,
    output wire [7:0] dbg_otp_payload1,
    output wire [7:0] dbg_otp_payload40,
    output wire [7:0] dbg_otp_payload80,
    output wire dbg_otp_active_page,
    output wire dbg_otp_write_pending,
    output wire [4:0] dbg_otp_fsm_state,
    output wire dbg_otp_phase_done,
    output wire dbg_otp_load_uv,
    output wire dbg_otp_load_fault,
    output wire [6:0] dbg_otp_load_index,
    output wire [47:0] dbg_adc_scd_thresholds,
    output wire [4:0] dbg_adc_scd_filters,
    output wire [11:0] dbg_adc_marks,
    output wire [25:0] dbg_adc_voltage_thresholds,
    output wire [18:0] dbg_adc_voltage_filters,
    output wire [11:0] dbg_adc_read_sync,
    output wire dbg_adc_trigger_sync
);
    jwq79803_fpga_wrapper #(
        .UDLY ( 1 )
    ) u_dut (
        .A2D_CLK28M_VV1P8V            ( A2D_CLK28M_VV1P8V ),
        .A2D_RST_N_VDD1P8V            ( A2D_RST_N_VDD1P8V ),
        .A2D_MOSI_VDD1P8V             ( A2D_MOSI_VDD1P8V ),
        .A2D_SCK_VDD1P8V              ( A2D_SCK_VDD1P8V ),
        .A2D_CSN_VDD1P8V              ( A2D_CSN_VDD1P8V ),
        .D2A_MISO_VDD1P8V             ( D2A_MISO_VDD1P8V ),
        .A2D_IH1_N_VDD1P8V            ( A2D_IH1_N_VDD1P8V ),
        .A2D_IH2_N_VDD1P8V            ( A2D_IH2_N_VDD1P8V ),
        .A2D_IH3_N_VDD1P8V            ( A2D_IH3_N_VDD1P8V ),
        .A2D_IL1_VDD1P8V              ( A2D_IL1_VDD1P8V ),
        .A2D_IL2_VDD1P8V              ( A2D_IL2_VDD1P8V ),
        .A2D_IL3_VDD1P8V              ( A2D_IL3_VDD1P8V ),
        .D2A_GH1_VDD1P8V              ( D2A_GH1_VDD1P8V ),
        .D2A_GH2_VDD1P8V              ( D2A_GH2_VDD1P8V ),
        .D2A_GH3_VDD1P8V              ( D2A_GH3_VDD1P8V ),
        .D2A_GL1_VDD1P8V              ( D2A_GL1_VDD1P8V ),
        .D2A_GL2_VDD1P8V              ( D2A_GL2_VDD1P8V ),
        .D2A_GL3_VDD1P8V              ( D2A_GL3_VDD1P8V ),
        .A2D_DADC_INIT_DONE_VDD1P8V   ( A2D_DADC_INIT_DONE_VDD1P8V ),
        .A2D_DADC_CONV_END_VDD1P8V    ( A2D_DADC_CONV_END_VDD1P8V ),
        .A2D_DADC_DATA_OUT1_VDD1P8V   ( A2D_DADC_DATA_OUT1_VDD1P8V ),
        .A2D_DADC_DATA_OUT2_VDD1P8V   ( A2D_DADC_DATA_OUT2_VDD1P8V ),
        .A2D_DADC_DATA_OUT3_VDD1P8V   ( A2D_DADC_DATA_OUT3_VDD1P8V ),
        .D2A_DADC_EN_VDD1P8V          ( D2A_DADC_EN_VDD1P8V ),
        .D2A_DADC_CLK_VDD1P8V         ( D2A_DADC_CLK_VDD1P8V ),
        .D2A_DADC_EN_CONV_VDD1P8V     ( D2A_DADC_EN_CONV_VDD1P8V ),
        .D2A_DADC_RESET_N_VDD1P8V     ( D2A_DADC_RESET_N_VDD1P8V ),
        .D2A_DADC_SAR_STEPS_VDD1P8V   ( D2A_DADC_SAR_STEPS_VDD1P8V ),
        .D2A_DADC_HSVDS_VDD1P8V       ( D2A_DADC_HSVDS_VDD1P8V ),
        .D2A_DADC_SENSE_EN_VDD1P8V    ( D2A_DADC_SENSE_EN_VDD1P8V ),
        .D2A_DADC_SEL_VDHX_VDD1P8V    ( D2A_DADC_SEL_VDHX_VDD1P8V ),
        .D2A_DADC_COMP_MODE_VDD1P8V   ( D2A_DADC_COMP_MODE_VDD1P8V ),
        .D2A_DADC_COMP_VTH1_VDD1P8V   ( D2A_DADC_COMP_VTH1_VDD1P8V ),
        .D2A_DADC_COMP_VTH2_VDD1P8V   ( D2A_DADC_COMP_VTH2_VDD1P8V ),
        .D2A_DADC_COMP_VTH3_VDD1P8V   ( D2A_DADC_COMP_VTH3_VDD1P8V ),
        .D2A_BYPASS_ADC_ANA_VDD1P8V   ( D2A_BYPASS_ADC_ANA_VDD1P8V ),
        .D2A_REG_VDD1P8V              ( D2A_REG_VDD1P8V ),
        .A2D_REG_VDD1P8V              ( A2D_REG_VDD1P8V ),
        .A2D_OTP_EHV_VDD5P0V          ( A2D_OTP_EHV_VDD5P0V ),
        .A2D_OTP_VRRUV_VDD1P8V        ( A2D_OTP_VRRUV_VDD1P8V ),
        .A2D_OTP_CK_VDD1P8V           ( A2D_OTP_CK_VDD1P8V ),
        .A2D_OTP_SEL_VDD1P8V          ( A2D_OTP_SEL_VDD1P8V ),
        .A2D_OTP_WE_VDD1P8V           ( A2D_OTP_WE_VDD1P8V ),
        .D2A_OTP_CK_VDD1P8V           ( D2A_OTP_CK_VDD1P8V ),
        .D2A_OTP_SEL_VDD1P8V          ( D2A_OTP_SEL_VDD1P8V ),
        .D2A_OTP_WE_VDD1P8V           ( D2A_OTP_WE_VDD1P8V ),
        .D2A_OTP_VPP_EN_VDD1P8V       ( D2A_OTP_VPP_EN_VDD1P8V ),
        .D2A_OTP_VRR_CTRL_VDD1P8V     ( D2A_OTP_VRR_CTRL_VDD1P8V ),
        .OTP_VREF                     ( OTP_VREF ),
        .OTP_VDD                      ( OTP_VDD ),
        .OTP_VSS                      ( OTP_VSS ),
        .OTP_VPP                      ( OTP_VPP ),
        .OTP_VRR                      ( OTP_VRR ),
        .A2D_SCAN_MODE_VDD1P8V        ( A2D_SCAN_MODE_VDD1P8V ),
        .A2D_SCAN_CLK_VDD1P8V         ( A2D_SCAN_CLK_VDD1P8V ),
        .A2D_SCAN_RST_N_VDD1P8V       ( A2D_SCAN_RST_N_VDD1P8V ),
        .A2D_SCAN_EN_VDD1P8V          ( A2D_SCAN_EN_VDD1P8V ),
        .A2D_SCAN_FAST_VDD1P8V        ( A2D_SCAN_FAST_VDD1P8V ),
        .A2D_SCAN_DI0_VDD1P8V         ( A2D_SCAN_DI0_VDD1P8V ),
        .D2A_SCAN_DO0_VDD1P8V         ( D2A_SCAN_DO0_VDD1P8V ),
        .A2D_FACTORY_TEST_MODE_VDD1P8V ( A2D_FACTORY_TEST_MODE_VDD1P8V ),
        .D2A_SCAN_MODE_OUT_VDD1P8V    ( D2A_SCAN_MODE_OUT_VDD1P8V ),
        .D2A_SCAN_FAST_OUT_VDD1P8V    ( D2A_SCAN_FAST_OUT_VDD1P8V ),
        .D2A_EN_IDDQ_VDD1P8V          ( D2A_EN_IDDQ_VDD1P8V ),
        .A2D_PLL_BYPASS_VDD1P8V       ( A2D_PLL_BYPASS_VDD1P8V ),
        .D2A_PLL_BYPASS_VDD1P8V       ( D2A_PLL_BYPASS_VDD1P8V ),
        .A2D_PLL_RESET_N_VDD1P8V      ( A2D_PLL_RESET_N_VDD1P8V ),
        .A2D_ATE_CLK_VDD1P8V          ( A2D_ATE_CLK_VDD1P8V )
    );
    // Preload physical fuse state rather than the ROM override: the override
    // masks later programming on reads. This is testbench-only initialization.
    initial begin : init_otp_fuses
        string otp_image_path;
        if (!$value$plusargs("otp_image=%s", otp_image_path)) begin
            $fatal(1, "missing +otp_image=<path> for chip OTP testbench");
        end
        #1;
        $readmemh(otp_image_path, u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.u_otp_model256x8.core.otp);
    end
    // Testbench-only physical image setup while chip POR is asserted. This
    // models pre-existing fuse contents and is never connected to design RTL.
    always @(posedge A2D_CLK28M_VV1P8V) begin
        if (tb_otp_seed_we && !A2D_RST_N_VDD1P8V) begin
            u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.u_otp_model256x8.core.otp[tb_otp_seed_addr] = tb_otp_seed_data;
        end
        if (tb_otp_programmability_we) begin
            u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.u_otp_model256x8.core.programmability = $signed(tb_otp_programmability_data);
        end
    end
    assign dbg_otp_done = u_dut.u_dig_top.u_dig_core.otp_por_done;
    assign dbg_core_rst_n = u_dut.u_dig_top.u_dig_core.core_rst_n;
    assign dbg_otp_crc_err = u_dut.u_dig_top.u_dig_core.otp_crc_err;
    assign dbg_otp_image_valid = u_dut.u_dig_top.u_dig_core.otp_image_valid;
    assign dbg_lbist_start = u_dut.u_dig_top.u_dig_core.lbist_start;
    assign dbg_otp_macro_ck = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.macro_ck;
    assign dbg_otp_macro_sel = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.macro_sel;
    assign dbg_otp_macro_we = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.macro_we;
    assign dbg_otp_macro_addr = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.macro_addr;
    assign dbg_otp_macro_data = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_wrapper.macro_data;
    assign dbg_otp_payload0 = u_dut.u_dig_top.u_dig_core.otp_payload[0];
    assign dbg_otp_payload1 = u_dut.u_dig_top.u_dig_core.otp_payload[1];
    assign dbg_otp_payload40 = u_dut.u_dig_top.u_dig_core.otp_payload[40];
    assign dbg_otp_payload80 = u_dut.u_dig_top.u_dig_core.otp_payload[80];
    assign dbg_otp_active_page = u_dut.u_dig_top.u_dig_core.otp_active_page;
    assign dbg_otp_write_pending = u_dut.u_dig_top.u_dig_core.u_lbist_top.otp_write_pending_q;
    assign dbg_otp_fsm_state = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_fsm.state_q;
    assign dbg_otp_phase_done = u_dut.u_dig_top.u_dig_core.u_otp_top.phase_done;
    assign dbg_otp_load_uv = u_dut.u_dig_top.u_dig_core.u_otp_top.load_uv;
    assign dbg_otp_load_fault = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_fsm.load_fault_q;
    assign dbg_otp_load_index = u_dut.u_dig_top.u_dig_core.u_otp_top.u_otp_marco_fsm.index_q;
    assign dbg_adc_scd_thresholds = {u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sc_ls_1,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sc_ls_2, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sc_ls_3,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sc_hs_1, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sc_hs_2,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sc_hs_3};
    assign dbg_adc_scd_filters = {u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_bl_scd,
                                  u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_fi_scd};
    assign dbg_adc_marks = {u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.drev_hs3,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.drev_hs2, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.drev_hs1,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.drev_ls3, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.drev_ls2,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.drev_ls1, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.ds_hs3,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.ds_hs2, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.ds_hs1,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.ds_ls3, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.ds_ls2,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.ds_ls1};
    assign dbg_adc_voltage_thresholds = {u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.dis_ov_ld_vdhp,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.dis_sd_vdh, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_ov_vs,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_uv_vs, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_ov_vdh,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_uv_vdh, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_uv_cb,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_ov_vcc, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.tl_uv_vcc};
    assign dbg_adc_voltage_filters = {u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_uv_cb,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_uv_vdp, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_uv_vs,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_uv_vcc, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_ov_vcc,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_ov_vdh, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_ov_vs,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_ot_w, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.f_ot_sd,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.sadc_clk_sel};
    assign dbg_adc_read_sync = {u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_rdm_hs3_sync,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_rdm_hs2_sync, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_rdm_hs1_sync,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_rdm_ls3_sync, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_rdm_ls2_sync,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_rdm_ls1_sync, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_dsm_hs3_sync,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_dsm_hs2_sync, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_dsm_hs1_sync,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_dsm_ls3_sync, u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_dsm_ls2_sync,
        u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.spi_rd_dsm_ls1_sync};
    assign dbg_adc_trigger_sync = u_dut.u_dig_top.u_dig_core.u_lbist_top.u_adc_subsystem.dadc_hadc_trig_sync;
endmodule
