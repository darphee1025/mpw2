/*=====================================================================
Project    : JWQ79803_MPW
File       : lbist_top.sv
Author     : dfxiao
Date       : 2026-11-29
Function   : LBIST core under test port skeleton
Description: Functional core boundary and simulation model for inserted LBIST.
=======================================================================*/
`timescale 1ns/10ps

module lbist_top #(
    parameter integer UDLY = 1
)(
    input  logic                                 otp_busy_i          ,// from otp_top: operation in progress
    input  logic                                 otp_por_done_i      ,// from otp_top: POR load attempt complete
    input  logic                                 otp_image_valid_i   ,// from otp_top: checked payload valid
    input  logic                                 otp_crc_err_i       ,// from otp_top: checked payload CRC error
    input  logic [11:0]                          dadc_trim_offset_i  ,// checked OTP: {DADC3, DADC2, DADC1}
    input  logic                                 otp_active_page_i   ,// from otp_top: loaded physical page
    output logic                                 otp_stream_start_o  ,// planned to otp_top: one-clock stream request
    input  logic [7:0]                           otp_stream_data_i   ,// from otp_top: checked payload stream byte
    input  logic                                 otp_stream_valid_i  ,// from otp_top: stream byte valid
    input  logic                                 otp_stream_done_i   ,// from otp_top: last stream byte
           reg_bus_if.master                     otp_bus             ,// to otp_top: local-offset ILB master
    input  logic                                 lbist_clk_i         ,// from cru: gated LBIST test clock
    input  logic                                 lbist_rst_n_i       ,// from cru: system reset, active low, outside core reset
    input  logic                                 lbist_en_i          ,// from lbist_ctrl: LBIST enable
    input  logic                                 lbist_start_i       ,// from lbist_ctrl: LBIST start
    input  logic [29:0]                          user_misr_signature ,// from checked OTP payload: expected MISR signature
    input  logic [30:0]                          user_prpg_seed      ,// from checked OTP payload: PRPG seed
    input  logic [15:0]                          user_pattern_count_data,// from checked OTP payload: pattern count configuration
    input  logic                                 lbist_state_i       ,// from lbist_ctrl: LBIST active indication
    input  logic                                 lbist_result_i      ,// from lbist_ctrl: LBIST result, 0 pass
    input  logic                                 lbist_done_i        ,// from lbist_ctrl: LBIST completion
    input  logic [1:0]                           lbist_status_i      ,// from lbist_ctrl: LBIST status for register integration
    input  logic                                 lbist_recover_i     ,// from lbist_ctrl: recovery indication
    input  logic                                 lbist_st_parity_ok_i,// from lbist_ctrl: FSM parity check
    input  logic                                 lbist_st_onehot_ok_i,// from lbist_ctrl: FSM one-hot check
    input  logic                                 lbist_st_err_i      ,// from lbist_ctrl: sticky FSM error
    output logic                                 otp_lbist_en_o      ,// legacy placeholder; dig_core uses checked OTP payload
    output logic                                 en_lbist_sel_o      ,// planned to lbist_ctrl: software test request
    output logic                                 fsm_lbist_en_o      ,// planned to lbist_ctrl: mode FSM test request
    output logic [1:0]                           dadc_clk_sel_o      ,// to dig_core/CRU: user register local 0x35[1:0]
    output logic                                 dadc_clk_en_o       ,// to dig_core/CRU: user register local 0x12[7]
    output logic                                 otp_factory_write_en_o,// to dig_core: authorized factory manual programming
    output logic                                 lbist_status0_o     ,// to lbist_ctrl: LBIST engine result
    output logic                                 lbist_status1_o     ,// to lbist_ctrl: LBIST engine completion
    output logic                                 lbist_st_err_clr_o  ,// planned to lbist_ctrl: sticky FSM error clear
    input  logic                                 sadc_clk_i          ,// from cru: SADC clock
    input  logic                                 sadc_clkn_i         ,// from cru: inverted SADC clock
    input  logic                                 sadc_rst_n_i        ,// from cru: active-low SADC reset
    input  logic                                 dadc_clk_i          ,// from cru: DADC clock
    input  logic                                 dadc_clkn_i         ,// from cru: inverted DADC clock
    input  logic                                 dadc_rst_n_i        ,// from cru: active-low DADC reset
    input  logic                                 i_clk28m            ,// from cru: 28 MHz system clock
    input  logic                                 i_rst_n             ,// from cru: active-low system reset
    input  logic                                 i_mosi              ,// from dig_core/scan_ctrl: SPI serial data from the host
    input  logic                                 i_sck               ,// from cru: scan-selected SPI serial clock
    input  logic                                 spi_csn_clk_i       ,// from cru: SPI CSN event clock
    input  logic                                 spi_frame_rst_n_i   ,// from cru: SPI frame reset, active low
    input  logic                                 spi_csn_idle_i      ,// from cru: SPI CSN idle level
    input  logic                                 i_csn               ,// from dig_top: SPI chip select, active low
    output logic                                 o_miso              ,// to dig_core/scan_ctrl: SPI serial data to the host
    input  logic                                 i_ih1_n             ,// from dig_core/scan_ctrl: phase 1 high-side request, active low
    input  logic                                 i_ih2_n             ,// from dig_core/scan_ctrl: phase 2 high-side request, active low
    input  logic                                 i_ih3_n             ,// from dig_core/scan_ctrl: phase 3 high-side request, active low
    input  logic                                 i_il1               ,// from dig_core/scan_ctrl: phase 1 low-side request, active high
    input  logic                                 i_il2               ,// from dig_core/scan_ctrl: phase 2 low-side request, active high
    input  logic                                 i_il3               ,// from dig_core/scan_ctrl: phase 3 low-side request, active high
    output logic                                 o_gh1               ,// to dig_core/scan_ctrl: phase 1 high-side gate command
    output logic                                 o_gh2               ,// to dig_core/scan_ctrl: phase 2 high-side gate command
    output logic                                 o_gh3               ,// to dig_core/scan_ctrl: phase 3 high-side gate command
    output logic                                 o_gl1               ,// to dig_core/scan_ctrl: phase 1 low-side gate command
    output logic                                 o_gl2               ,// to dig_core/scan_ctrl: phase 2 low-side gate command
    output logic                                 o_gl3               ,// to dig_core/scan_ctrl: phase 3 low-side gate command
    input  logic [2:0]                           i_dadc_init_done    ,// from dig_core/scan_ctrl: ADC initialization complete, one bit per channel
    input  logic [2:0]                           i_dadc_conv_end     ,// from dig_core/scan_ctrl: ADC conversion complete and data valid, one bit per channel
    input  logic [7:0]                           i_dadc_data_out1    ,// from dig_core/scan_ctrl: channel 1 ADC result, MSB is sign
    input  logic [7:0]                           i_dadc_data_out2    ,// from dig_core/scan_ctrl: channel 2 ADC result, MSB is sign
    input  logic [7:0]                           i_dadc_data_out3    ,// from dig_core/scan_ctrl: channel 3 ADC result, MSB is sign
    output logic [2:0]                           o_dadc_en           ,// to dig_core/scan_ctrl: ADC enable, one bit per channel
    output logic                                 o_dadc_clk          ,// to dig_core/scan_ctrl: analog differential ADC clock, typical 28 MHz
    output logic [2:0]                           o_dadc_en_conv      ,// to dig_core/scan_ctrl: ADC conversion enable, one bit per channel
    output logic [2:0]                           o_dadc_reset_n      ,// to dig_core/scan_ctrl: analog ADC reset, active low, one bit per channel
    output logic [3:0]                           o_dadc_sar_steps    ,// to dig_core/scan_ctrl: SAR comparison count, shared by the three channels
    output logic [2:0]                           o_dadc_hsvds        ,// to dig_core/scan_ctrl: ADC sample selection per channel: 0 low-side, 1 high-side
    output logic [2:0]                           o_dadc_sense_en     ,// to dig_core/scan_ctrl: ADC input switch enable, active high per channel
    output logic                                 o_dadc_sel_vdhx     ,// to dig_core/scan_ctrl: shared sample node selection: 0 VDHP, 1 VDHX
    output logic [2:0]                           o_dadc_comp_mode    ,// to dig_core/scan_ctrl: shared mode broadcast to 3 channels: 0 ADC, 1 VDS comparison
    output logic [7:0]                           o_dadc_comp_vth1    ,// to dig_core/scan_ctrl: channel 1 comparison threshold from registers
    output logic [7:0]                           o_dadc_comp_vth2    ,// to dig_core/scan_ctrl: channel 2 comparison threshold from registers
    output logic [7:0]                           o_dadc_comp_vth3    ,// to dig_core/scan_ctrl: channel 3 comparison threshold from registers
    output logic                                 o_bypass_adc_ana    ,// to dig_core/scan_ctrl: analog differential ADC bypass control
    output logic [79:0]                          o_reg               ,// to dig_core/scan_ctrl: 80-bit register interface bus to analog
    input  logic [39:0]                          i_reg               ,// from dig_core/scan_ctrl: 40-bit register interface bus from analog
    input  logic                                 i_scan_mode         ,// from dig_core/scan_ctrl: active-high latched scan mode returned by analog
    input  logic                                 i_scan_clk          ,// from dig_top: scan shift and capture clock
    input  logic                                 i_scan_rst_n        ,// from dig_top: active-low scan reset
    input  logic                                 i_scan_en           ,// from dig_core/scan_ctrl: scan enable: 1 shift, 0 capture
    input  logic                                 i_scan_fast         ,// from dig_core/scan_ctrl: active-high latched compressed scan selection from analog
    input  logic                                 i_scan_di0          ,// from dig_core/scan_ctrl: scan chain 0 serial data input
    output logic                                 o_scan_do0          ,// to dig_core/scan_ctrl: scan chain 0 serial data output
    input  logic                                 i_factory_test_mode ,// from dig_core/scan_ctrl: active-high factory test authorization from analog
    output logic                                 o_scan_mode_out     ,// to dig_core/scan_ctrl: scan mode request to analog, user register local 0x22
    output logic                                 o_scan_fast_out     ,// to dig_core/scan_ctrl: compressed scan request to analog, user register local 0x20
    output logic                                 o_en_iddq           ,// to dig_core/scan_ctrl: active-high IDDQ measurement preparation request to analog
    input  logic                                 i_pll_bypass        ,// from dig_core/scan_ctrl: PLL bypass indication from analog for OCC test clock control
    output logic                                 o_pll_bypass        ,// to dig_core/scan_ctrl: PLL bypass control to analog for OCC test
    input  logic                                 i_pll_reset_n       ,// from dig_top: active-low PLL reset from analog for OCC test
    input  logic                                 i_ate_clk            // from dig_top: ATE clock input for OCC test clock path
);
    // WWD is configured by the register banks and serviced by accepted SPI reads.
    logic [4:0] wwd_loop_count;
    logic [7:0] wwd_count_low;
    logic [7:0] wwd_count_mid;
    logic [7:0] wwd_count_high;
    logic       wwd_service_error;
    logic       wwd_fault;

    // Provisional safety boundary: mode, analog enable and fault-manager
    // sources have not been integrated. Keep all gate drivers disabled.
    logic [2:0] gate_gh;
    logic [2:0] gate_gl;
    logic [2:0] gate_gh_cmd;
    logic [2:0] gate_gl_cmd;
    logic [2:0] gate_hs_req;
    logic [2:0] gate_ls_req;
    logic [5:0] gate_input_event;
    logic [31:0] monitor_fault_live;
    logic [31:0] monitor_fault_event;
    logic [95:0] monitor_detail_live;
    logic [95:0] monitor_detail_event;
    logic monitor_fast_all;
    logic [2:0] monitor_fast_hb;
    logic [2:0] monitor_fast_hs;
    logic [2:0] monitor_fast_ls;

    // The OTP byte-stream consumer is not integrated yet.
    assign otp_stream_start_o = 1'b0;

    // Register and mode-FSM test triggers are not integrated here. OTP startup
    // permission is obtained directly from the checked payload in dig_core.
    assign otp_lbist_en_o     = 1'b0;
    assign en_lbist_sel_o     = 1'b0;
    assign fsm_lbist_en_o     = 1'b0;
    assign lbist_st_err_clr_o = 1'b0;

`ifndef SYNTHESIS
`ifdef LBIST_SIM_MODEL
    // Simulation replacement for the LBIST engine inserted into this core.
    lbist_model u_lbist_model (
        .clk                     ( lbist_clk_i             ),
        .rstn                    ( lbist_rst_n_i           ),
        .lbist_enable            ( lbist_en_i              ),
        .lbist_start             ( lbist_start_i           ),
        .user_misr_signature     ( user_misr_signature     ),
        .user_prpg_seed          ( user_prpg_seed          ),
        .user_pattern_count_data ( user_pattern_count_data ),
        .lbist_status0           ( lbist_status0_o         ),
        .lbist_status1           ( lbist_status1_o         )
    );
`else
    assign lbist_status0_o = 1'b0;
    assign lbist_status1_o = 1'b0;
`endif
`else
    assign lbist_status0_o = 1'b0;
    assign lbist_status1_o = 1'b0;
`endif

    // Addresses are decoded by bank; OTP uses local offsets from 0x6a.
    reg_bus_if spi_bus();
    reg_bus_if spec_bus();
    reg_bus_if user_bus();
    reg_bus_if otp_route_bus();

    logic       spi_frame_error_event;
    logic       spi_crc_event;
    logic       spi_timeout_event;
    logic       spi_address_event;
    logic       spi_wwd_service;
    logic       spi_page_sel;
    logic       spi_bus_write;
    logic       spi_page_unlocked;
    logic       spi_page0_set;
    logic       factory_test_sync;
    logic       factory_write_en;
    logic       otp_write_pending_q;
    logic       otp_write_denied;
    logic       cfg_spi_wwd_act;
    logic [2:0] cfg_wwd_count;
    logic [2:0] cfg_wwd_ratio;
    logic [1:0] cfg_wwd_tp;
    logic       cfg_gate_path_en;
    logic       mpw_normal_mode;
    logic       cfg_dt_bypass;
    logic [7:0] cfg_dths;
    logic [7:0] cfg_dtls;
    logic       cfg_in_diag_act;
    logic       cfg_en_hb1;
    logic       cfg_en_hb2;
    logic       cfg_en_hb3;
    logic       cfg_dis_hb1;
    logic       cfg_dis_hb2;
    logic       cfg_dis_hb3;
    logic [1:0] cfg_f_uv_bs;
    logic [1:0] cfg_f_uv_cb;
    logic [1:0] cfg_f_uv_vdh;
    logic [1:0] cfg_f_uv_vs;
    logic [1:0] cfg_f_uv_vcc;
    logic [1:0] cfg_f_ov_vcc;
    logic [1:0] cfg_f_ov_vdh;
    logic [1:0] cfg_f_ov_vs;
    logic       cfg_f_ot_sd;
    logic [1:0] cfg_f_ot_w;
    logic [2:0] cfg_f_bl_scd;
    logic [1:0] cfg_f_fi_scd;
    logic       cfg_st_scd_hs;
    logic       cfg_st_scd_ls;
    logic [7:0] cfg_sc_hs_1;
    logic [7:0] cfg_sc_hs_2;
    logic [7:0] cfg_sc_hs_3;
    logic [7:0] cfg_sc_ls_1;
    logic [7:0] cfg_sc_ls_2;
    logic [7:0] cfg_sc_ls_3;
    logic       cfg_wwd_always_open;
    logic [2:0] cfg_dadc_comp_mode;
    logic [7:0] cfg_dadc_comp_vth0;
    logic [7:0] cfg_dadc_comp_vth1;
    logic [7:0] cfg_dadc_comp_vth2;
    logic [1:0] cfg_dadc_comp_hys0;
    logic [1:0] cfg_dadc_comp_hys1;
    logic [1:0] cfg_dadc_comp_hys2;
    logic       cfg_dadc_en;
    logic       cfg_dadc_reset_z;
    logic       cfg_dadc_sense_en;
    logic       cfg_dadc_hsvds;
    logic       cfg_dadc_trigger_mode;
    logic       cfg_dadc_hadc_trig;
    logic [1:0] cfg_dadc_sample_time;
    logic [1:0] cfg_f_bl_rdm;
    logic       cfg_dadc_sel_vdhx;
    logic [2:0] cfg_dadc_pfb;
    logic       cfg_dadc_bypass_ana;
    logic [3:0] cfg_dadc_sar_steps;

    logic       cfg_vcc_select;
    logic       cfg_dis_ov_ld_vdh;
    logic       cfg_dis_sd_vdh;
    logic [3:0] cfg_tl_ov_vs;
    logic [3:0] cfg_tl_uv_vs;
    logic [3:0] cfg_tl_ov_vdh;
    logic [3:0] cfg_tl_uv_vdh;
    logic [3:0] cfg_tl_uv_cb;
    logic [1:0] cfg_tl_ov_vcc;
    logic [1:0] cfg_tl_uv_vcc;
    logic [1:0] cfg_sadc_clk_sel;
    logic       cfg_ds_hs1;
    logic       cfg_ds_hs2;
    logic       cfg_ds_hs3;
    logic       cfg_ds_ls1;
    logic       cfg_ds_ls2;
    logic       cfg_ds_ls3;
    logic       cfg_drev_hs1;
    logic       cfg_drev_hs2;
    logic       cfg_drev_hs3;
    logic       cfg_drev_ls1;
    logic       cfg_drev_ls2;
    logic       cfg_drev_ls3;
    logic [7:0] adc_dsm_ls1;
    logic [7:0] adc_dsm_ls2;
    logic [7:0] adc_dsm_ls3;
    logic [7:0] adc_dsm_hs1;
    logic [7:0] adc_dsm_hs2;
    logic [7:0] adc_dsm_hs3;
    logic [7:0] adc_rdm_ls1;
    logic [7:0] adc_rdm_ls2;
    logic [7:0] adc_rdm_ls3;
    logic [7:0] adc_rdm_hs1;
    logic [7:0] adc_rdm_hs2;
    logic [7:0] adc_rdm_hs3;
    logic       adc_reg_read;
    logic       adc_rd_dsm_ls1;
    logic       adc_rd_dsm_ls2;
    logic       adc_rd_dsm_ls3;
    logic       adc_rd_dsm_hs1;
    logic       adc_rd_dsm_hs2;
    logic       adc_rd_dsm_hs3;
    logic       adc_rd_rdm_ls1;
    logic       adc_rd_rdm_ls2;
    logic       adc_rd_rdm_ls3;
    logic       adc_rd_rdm_hs1;
    logic       adc_rd_rdm_hs2;
    logic       adc_rd_rdm_hs3;

    assign dadc_clk_en_o = cfg_dadc_en;
    // An accepted spec-bank read is one sys_clk event.
    assign adc_reg_read = spec_bus.reg_req && spec_bus.reg_sel && spec_bus.reg_ready &&
                          !spec_bus.reg_error && !spec_bus.reg_write;
    assign adc_rd_dsm_ls1 = adc_reg_read && (spec_bus.reg_addr == 8'h4E);
    assign adc_rd_dsm_ls2 = adc_reg_read && (spec_bus.reg_addr == 8'h4F);
    assign adc_rd_dsm_ls3 = adc_reg_read && (spec_bus.reg_addr == 8'h50);
    assign adc_rd_dsm_hs1 = adc_reg_read && (spec_bus.reg_addr == 8'h51);
    assign adc_rd_dsm_hs2 = adc_reg_read && (spec_bus.reg_addr == 8'h52);
    assign adc_rd_dsm_hs3 = adc_reg_read && (spec_bus.reg_addr == 8'h53);
    assign adc_rd_rdm_ls1 = adc_reg_read && (spec_bus.reg_addr == 8'h54);
    assign adc_rd_rdm_ls2 = adc_reg_read && (spec_bus.reg_addr == 8'h55);
    assign adc_rd_rdm_ls3 = adc_reg_read && (spec_bus.reg_addr == 8'h56);
    assign adc_rd_rdm_hs1 = adc_reg_read && (spec_bus.reg_addr == 8'h57);
    assign adc_rd_rdm_hs2 = adc_reg_read && (spec_bus.reg_addr == 8'h58);
    assign adc_rd_rdm_hs3 = adc_reg_read && (spec_bus.reg_addr == 8'h59);

    // Authorize new OTP writes only in factory mode. Once an authorized
    // multi-cycle buffer transaction starts, finish its handshake even if
    // factory mode is withdrawn; a new write still requires authorization.
    assign otp_write_denied         = otp_route_bus.reg_write && !(factory_write_en || otp_write_pending_q);
    assign otp_bus.reg_req          = otp_route_bus.reg_req && !otp_write_denied;
    assign otp_bus.reg_sel          = otp_route_bus.reg_sel && !otp_write_denied;
    assign otp_bus.reg_write        = otp_route_bus.reg_write;
    assign otp_bus.reg_addr         = otp_route_bus.reg_addr;
    assign otp_bus.reg_wdata        = otp_route_bus.reg_wdata;
    assign otp_route_bus.reg_ready  = otp_write_denied ? (otp_route_bus.reg_req && otp_route_bus.reg_sel) : otp_bus.reg_ready;
    assign otp_route_bus.reg_error  = otp_write_denied ? (otp_route_bus.reg_req && otp_route_bus.reg_sel) : otp_bus.reg_error;
    assign otp_route_bus.reg_rdata  = otp_bus.reg_rdata;

    // Hold transaction authorization until the selected OTP write completes.
    always_ff @(posedge i_clk28m or negedge i_rst_n) begin
        if (!i_rst_n) begin
            otp_write_pending_q <= #UDLY 1'b0;
        end else if (!otp_route_bus.reg_req || !otp_route_bus.reg_sel || otp_route_bus.reg_ready) begin
            otp_write_pending_q <= #UDLY 1'b0;
        end else if (otp_route_bus.reg_write && factory_write_en) begin
            otp_write_pending_q <= #UDLY 1'b1;
        end
    end

    reg_bus_matrix #(
        .UDLY ( UDLY )
    ) u_reg_bus_matrix (
        .clk_i    ( i_clk28m      ),
        .rst_ni   ( i_rst_n       ),
        .upstream ( spi_bus       ),
        .spec_bus ( spec_bus      ),
        .user_bus ( user_bus      ),
        .otp_bus  ( otp_route_bus )
    );

    assign spi_bus_write = spi_bus.reg_req && 
                           spi_bus.reg_sel && 
                           spi_bus.reg_ready && 
                          !spi_bus.reg_error && 
                           spi_bus.reg_write;

    spi_page_ctrl #(
        .UDLY ( UDLY )
    ) u_spi_page_ctrl (
        .clk_i       ( i_clk28m          ),
        .rst_n_i     ( i_rst_n           ),
        .write_i     ( spi_bus_write     ),
        .addr_i      ( spi_bus.reg_addr  ),
        .data_i      ( spi_bus.reg_wdata ),
        .page_sel_o  ( spi_page_sel      ),
        .unlocked_o  ( spi_page_unlocked ),
        .page0_set_o ( spi_page0_set     )
    );

    // CRC/direct-address defaults remain placeholders until OTP decode is integrated.
    spi_slave_top #(
        .UDLY ( UDLY )
    ) u_spi_slave_top (
        .clk_i                 ( i_clk28m              ),
        .rst_n_i               ( i_rst_n               ),
        .spi_sck_clk_i         ( i_sck                 ),
        .spi_csn_clk_i         ( spi_csn_clk_i         ),
        .spi_frame_rst_n_i     ( spi_frame_rst_n_i     ),
        .spi_csn_idle_i        ( spi_csn_idle_i        ),
        .mosi_i                ( i_mosi                ),
        .miso_o                ( o_miso                ),
        .spi_crc4_sel_i        ( 1'b0                  ),
        .frame_bit7_en_i       ( 1'b0                  ),
        .page_sel_i            ( spi_page_sel          ),
        .device_status_i       ( 5'b00000              ),
        .reg_bus               ( spi_bus               ),
        .frame_event_o         (                       ),
        .frame_valid_o         (                       ),
        .protocol_error_o      (                       ),
        .err_spi_frame_set_o   ( spi_frame_error_event ),
        .err_spi_crc_set_o     ( spi_crc_event         ),
        .err_spi_to_set_o      ( spi_timeout_event     ),
        .spi_add_invalid_set_o ( spi_address_event     ),
        .rd_0x00_en_o          ( spi_wwd_service       )
    );

    ilb_reg_bank_79803 #(
        .UDLY ( UDLY )
    ) u_ilb_reg_bank_79803 (
        .tl_ot_w                 (                                                                 ),
        .in_diag_act             ( cfg_in_diag_act                                                 ),
        .spi_wwd_act             ( cfg_spi_wwd_act                                                 ),
        .limp_act                (                                                                 ),
        .vcc_sup_off             (                                                                 ),
        .vcc_select              ( cfg_vcc_select                                                    ),
        .tl_oc_op                (                                                                 ),
        .dis_ov_bh               (                                                                 ),
        .dis_ov_ld_vdh           ( cfg_dis_ov_ld_vdh                                                 ),
        .dis_sd_vdh              ( cfg_dis_sd_vdh                                                    ),
        .en_vdh3                 (                                                                 ),
        .en_op3                  (                                                                 ),
        .en_op2                  (                                                                 ),
        .en_op1                  (                                                                 ),
        .en_art                  (                                                                 ),
        .apc_tact                (                                                                 ),
        .apc_conf                (                                                                 ),
        .art_scd                 (                                                                 ),
        .wwd_count               ( cfg_wwd_count                                                   ),
        .wwd_ratio               ( cfg_wwd_ratio                                                   ),
        .wwd_tp                  ( cfg_wwd_tp                                                      ),
        .tl_ov_vs                ( cfg_tl_ov_vs                                                      ),
        .tl_uv_vs                ( cfg_tl_uv_vs                                                      ),
        .tl_ov_vdh               ( cfg_tl_ov_vdh                                                     ),
        .tl_uv_vdh               ( cfg_tl_uv_vdh                                                     ),
        .tl_uv_cb                ( cfg_tl_uv_cb                                                      ),
        .tl_ov_vcc               ( cfg_tl_ov_vcc                                                     ),
        .tl_uv_vcc               ( cfg_tl_uv_vcc                                                     ),
        .fm_uv_cb                (                                                                 ),
        .fm_cp2_off              (                                                                 ),
        .fm_uv_bs                (                                                                 ),
        .fm_act_apc              (                                                                 ),
        .fm_spi_wwd              (                                                                 ),
        .fm_ot_w                 (                                                                 ),
        .fm_uv_vs                (                                                                 ),
        .fm_uv_vdh               (                                                                 ),
        .fm_uv_vcc               (                                                                 ),
        .fm_ov_vs                (                                                                 ),
        .fm_ov_vdh               (                                                                 ),
        .fm_ov_vcc               (                                                                 ),
        .fm_scd                  (                                                                 ),
        .fm_outp_ol              (                                                                 ),
        .fm_osfb                 (                                                                 ),
        .fm_in_diag              (                                                                 ),
        .dths                    ( cfg_dths                                                        ),
        .dtls                    ( cfg_dtls                                                        ),
        .f_uv_bs                 ( cfg_f_uv_bs                                                     ),
        .f_uv_cb                 ( cfg_f_uv_cb                                                     ),
        .f_uv_vdh                ( cfg_f_uv_vdh                                                    ),
        .f_uv_vs                 ( cfg_f_uv_vs                                                     ),
        .f_uv_vcc                ( cfg_f_uv_vcc                                                    ),
        .f_ov_vcc                ( cfg_f_ov_vcc                                                    ),
        .f_ov_vdh                ( cfg_f_ov_vdh                                                    ),
        .f_ov_vs                 ( cfg_f_ov_vs                                                     ),
        .f_ot_sd                 ( cfg_f_ot_sd                                                     ),
        .f_ot_w                  ( cfg_f_ot_w                                                      ),
        .f_bl_scd                ( cfg_f_bl_scd                                                    ),
        .f_fi_scd                ( cfg_f_fi_scd                                                    ),
        .f_oc_op                 (                                                                 ),
        .fm_oc_op3               (                                                                 ),
        .fm_oc_op2               (                                                                 ),
        .fm_oc_op1               (                                                                 ),
        .op1_gain1               (                                                                 ),
        .op2_gain1               (                                                                 ),
        .op1_gain2               (                                                                 ),
        .op2_gain2               (                                                                 ),
        .op3_gain2               (                                                                 ),
        .op3_gain1               (                                                                 ),
        .zcl                     (                                                                 ),
        .ofs                     (                                                                 ),
        .op1_cal                 (                                                                 ),
        .op1_cal_clr             ( '0                                                              ),
        .op2_cal                 (                                                                 ),
        .op2_cal_clr             ( '0                                                              ),
        .op3_cal                 (                                                                 ),
        .op3_cal_clr             ( '0                                                              ),
        .op1_cal_n               (                                                                 ),
        .op1_cal_n_clr           ( '0                                                              ),
        .op2_cal_n               (                                                                 ),
        .op2_cal_n_clr           ( '0                                                              ),
        .op3_cal_n               (                                                                 ),
        .op3_cal_n_clr           ( '0                                                              ),
        .sc_ls_1                 ( cfg_sc_ls_1                                                     ),
        .sc_ls_2                 ( cfg_sc_ls_2                                                     ),
        .sc_ls_3                 ( cfg_sc_ls_3                                                     ),
        .sc_hs_1                 ( cfg_sc_hs_1                                                     ),
        .sc_hs_2                 ( cfg_sc_hs_2                                                     ),
        .sc_hs_3                 ( cfg_sc_hs_3                                                     ),
        .en_hb3                  ( cfg_en_hb3                                                      ),
        .en_hb2                  ( cfg_en_hb2                                                      ),
        .en_hb1                  ( cfg_en_hb1                                                      ),
        .en_limp                 (                                                                 ),
        .ex_limp                 (                                                                 ),
        .dis_hb3                 ( cfg_dis_hb3                                                     ),
        .dis_hb2                 ( cfg_dis_hb2                                                     ),
        .dis_hb1                 ( cfg_dis_hb1                                                     ),
        .sh_op_gain              (                                                                 ),
        .art                     (                                                                 ),
        .pfb                     (                                                                 ),
        .tl_art_p                (                                                                 ),
        .tl_art_a                (                                                                 ),
        .fi_art_tlp              (                                                                 ),
        .fi_art_tla              (                                                                 ),
        .acc_art_tlp             (                                                                 ),
        .acc_art_tla             (                                                                 ),
        .art_dis                 (                                                                 ),
        .art_en                  (                                                                 ),
        .nop_field               (                                                                 ),
        .drev_acc                (                                                                 ),
        .drev_hs3                ( cfg_drev_hs3                                                      ),
        .drev_hs3_clr            ( '0                                                              ),
        .drev_hs2                ( cfg_drev_hs2                                                      ),
        .drev_hs2_clr            ( '0                                                              ),
        .drev_hs1                ( cfg_drev_hs1                                                      ),
        .drev_hs1_clr            ( '0                                                              ),
        .drev_ls3                ( cfg_drev_ls3                                                      ),
        .drev_ls3_clr            ( '0                                                              ),
        .drev_ls2                ( cfg_drev_ls2                                                      ),
        .drev_ls2_clr            ( '0                                                              ),
        .drev_ls1                ( cfg_drev_ls1                                                      ),
        .drev_ls1_clr            ( '0                                                              ),
        .ds_hs3                  ( cfg_ds_hs3                                                        ),
        .ds_hs3_clr              ( '0                                                              ),
        .ds_hs2                  ( cfg_ds_hs2                                                        ),
        .ds_hs2_clr              ( '0                                                              ),
        .ds_hs1                  ( cfg_ds_hs1                                                        ),
        .ds_hs1_clr              ( '0                                                              ),
        .ds_ls3                  ( cfg_ds_ls3                                                        ),
        .ds_ls3_clr              ( '0                                                              ),
        .ds_ls2                  ( cfg_ds_ls2                                                        ),
        .ds_ls2_clr              ( '0                                                              ),
        .ds_ls1                  ( cfg_ds_ls1                                                        ),
        .ds_ls1_clr              ( '0                                                              ),
        .st_uv_vcc               (                                                                 ),
        .st_scd_hs               ( cfg_st_scd_hs                                                   ),
        .st_scd_ls               ( cfg_st_scd_ls                                                   ),
        .st_uv_cb                (                                                                 ),
        .st_hs                   (                                                                 ),
        .st_hs_clr               ( '0                                                              ),
        .st_ls                   (                                                                 ),
        .st_ls_clr               ( '0                                                              ),
        .en_op3_gt2              (                                                                 ),
        .en_op3_gt1              (                                                                 ),
        .en_op2_gt2              (                                                                 ),
        .en_op2_gt1              (                                                                 ),
        .en_op1_gt2              (                                                                 ),
        .en_op1_gt1              (                                                                 ),
        .en_vreg_op              (                                                                 ),
        .en_vreg_op_clr          ( '0                                                              ),
        .dis_st                  (                                                                 ),
        .en_st                   (                                                                 ),
        .norm_m                  ( mpw_normal_mode                                                 ),
        .rect_m                  ( '0                                                              ),
        .err_m                   ( '0                                                              ),
        .soff_m                  ( '0                                                              ),
        .self_test_m             ( '0                                                              ),
        .conf_lock               ( '0                                                              ),
        .conf_m                  ( '0                                                              ),
        .idle_m                  ( '0                                                              ),
        .int12                   ( '0                                                              ),
        .ext                     ( '0                                                              ),
        .outp                    ( '0                                                              ),
        .indiag                  ( '0                                                              ),
        .sd                      ( '0                                                              ),
        .scd                     ( '0                                                              ),
        .op                      ( '0                                                              ),
        .osf                     ( '0                                                              ),
        .err_ot_w                ( (monitor_detail_live[7] | monitor_detail_event[7])              ),
        .lfw                     ( (monitor_detail_live[6] | monitor_detail_event[6])              ),
        .ctrl_reg_invalid        ( (monitor_detail_live[5] | monitor_detail_event[5])              ),
        .gtm                     ( '0                                                              ),
        .apc_act                 ( '0                                                              ),
        .limp_on                 ( '0                                                              ),
        .rom                     ( (monitor_detail_live[0] | monitor_detail_event[0])              ),
        .err_uv_cb               ( (monitor_detail_live[14] | monitor_detail_event[14])            ),
        .err_uv_reg5             ( (monitor_detail_live[13] | monitor_detail_event[13])            ),
        .err_uv_reg6             ( (monitor_detail_live[12] | monitor_detail_event[12])            ),
        .err_ov_reg6             ( (monitor_detail_live[11] | monitor_detail_event[11])            ),
        .err_uv_reg4             ( (monitor_detail_live[10] | monitor_detail_event[10])            ),
        .err_uv_vcc_rom          ( (monitor_detail_live[9] | monitor_detail_event[9])              ),
        .err_ov_reg1             ( (monitor_detail_live[8] | monitor_detail_event[8])              ),
        .err_ov_bs1              ( (monitor_detail_live[23] | monitor_detail_event[23])            ),
        .err_ov_bs2              ( (monitor_detail_live[22] | monitor_detail_event[22])            ),
        .err_ov_bs3              ( (monitor_detail_live[21] | monitor_detail_event[21])            ),
        .err_cp1                 ( (monitor_detail_live[20] | monitor_detail_event[20])            ),
        .err_cp2                 ( (monitor_detail_live[19] | monitor_detail_event[19])            ),
        .err_uv_bs1              ( (monitor_detail_live[18] | monitor_detail_event[18])            ),
        .err_uv_bs2              ( (monitor_detail_live[17] | monitor_detail_event[17])            ),
        .err_uv_bs3              ( (monitor_detail_live[16] | monitor_detail_event[16])            ),
        .err_ov_ld_vdh           ( (monitor_detail_live[30] | monitor_detail_event[30])            ),
        .err_ov_vcc              ( (monitor_detail_live[29] | monitor_detail_event[29])            ),
        .err_uv_vcc              ( (monitor_detail_live[28] | monitor_detail_event[28])            ),
        .err_uv_vs               ( (monitor_detail_live[27] | monitor_detail_event[27])            ),
        .err_ov_vs               ( (monitor_detail_live[26] | monitor_detail_event[26])            ),
        .err_uv_vdh              ( (monitor_detail_live[25] | monitor_detail_event[25])            ),
        .err_ov_vdh              ( (monitor_detail_live[24] | monitor_detail_event[24])            ),
        .sd_ot                   ( (monitor_detail_live[39] | monitor_detail_event[39])            ),
        .sd_ov_vs                ( (monitor_detail_live[38] | monitor_detail_event[38])            ),
        .sd_ov_vdh               ( (monitor_detail_live[37] | monitor_detail_event[37])            ),
        .sd_uv_cb                ( (monitor_detail_live[36] | monitor_detail_event[36])            ),
        .sd_clkfail              ( (monitor_detail_live[35] | monitor_detail_event[35])            ),
        .sd_ov_cp                ( (monitor_detail_live[34] | monitor_detail_event[34])            ),
        .sd_cp1                  ( (monitor_detail_live[33] | monitor_detail_event[33])            ),
        .sd_ddp_stuck            ( (monitor_detail_live[32] | monitor_detail_event[32])            ),
        .err_scd_hs1             ( (monitor_detail_live[47] | monitor_detail_event[47])            ),
        .err_scd_hs2             ( (monitor_detail_live[46] | monitor_detail_event[46])            ),
        .err_scd_hs3             ( (monitor_detail_live[45] | monitor_detail_event[45])            ),
        .err_scd_ls1             ( (monitor_detail_live[44] | monitor_detail_event[44])            ),
        .err_scd_ls2             ( (monitor_detail_live[43] | monitor_detail_event[43])            ),
        .err_scd_ls3             ( (monitor_detail_live[42] | monitor_detail_event[42])            ),
        .err_ind_hs1             ( (monitor_detail_live[55] | monitor_detail_event[55])            ),
        .err_ind_hs2             ( (monitor_detail_live[54] | monitor_detail_event[54])            ),
        .err_ind_hs3             ( (monitor_detail_live[53] | monitor_detail_event[53])            ),
        .err_ind_ls1             ( (monitor_detail_live[52] | monitor_detail_event[52])            ),
        .err_ind_ls2             ( (monitor_detail_live[51] | monitor_detail_event[51])            ),
        .err_ind_ls3             ( (monitor_detail_live[50] | monitor_detail_event[50])            ),
        .err_osf_hs3             ( (monitor_detail_live[63] | monitor_detail_event[63])            ),
        .err_osf_hs2             ( (monitor_detail_live[62] | monitor_detail_event[62])            ),
        .err_osf_hs1             ( (monitor_detail_live[61] | monitor_detail_event[61])            ),
        .err_osf_ls3             ( (monitor_detail_live[60] | monitor_detail_event[60])            ),
        .err_osf_ls2             ( (monitor_detail_live[59] | monitor_detail_event[59])            ),
        .err_osf_ls1             ( (monitor_detail_live[58] | monitor_detail_event[58])            ),
        .conf_sig_invalid        ( (monitor_detail_live[70] | monitor_detail_event[70])            ),
        .conf_to                 ( (monitor_detail_live[69] | monitor_detail_event[69])            ),
        .spi_add_invalid         ( spi_address_event                                               ),
        .err_spi_crc             ( spi_crc_event                                                   ),
        .err_spi_wd              ( wwd_service_error                                               ),
        .err_spi_to              ( spi_timeout_event                                               ),
        .err_spi_frame           ( spi_frame_error_event                                           ),
        .err_op2_calib           ( (monitor_detail_live[79] | monitor_detail_event[79])            ),
        .err_op2_ov              ( (monitor_detail_live[78] | monitor_detail_event[78])            ),
        .err_op2_uv              ( (monitor_detail_live[77] | monitor_detail_event[77])            ),
        .err_oc_op2              ( (monitor_detail_live[76] | monitor_detail_event[76])            ),
        .err_op1_calib           ( (monitor_detail_live[75] | monitor_detail_event[75])            ),
        .err_op1_ov              ( (monitor_detail_live[74] | monitor_detail_event[74])            ),
        .err_op1_uv              ( (monitor_detail_live[73] | monitor_detail_event[73])            ),
        .err_oc_op1              ( (monitor_detail_live[72] | monitor_detail_event[72])            ),
        .err_op3_calib           ( (monitor_detail_live[83] | monitor_detail_event[83])            ),
        .err_op3_ov              ( (monitor_detail_live[82] | monitor_detail_event[82])            ),
        .err_op3_uv              ( (monitor_detail_live[81] | monitor_detail_event[81])            ),
        .err_oc_op3              ( (monitor_detail_live[80] | monitor_detail_event[80])            ),
        .err_outp_pfb3           ( (monitor_detail_live[92] | monitor_detail_event[92])            ),
        .err_outp_pfb2           ( (monitor_detail_live[91] | monitor_detail_event[91])            ),
        .err_outp_pfb1           ( (monitor_detail_live[90] | monitor_detail_event[90])            ),
        .err_outp_miso           ( (monitor_detail_live[89] | monitor_detail_event[89])            ),
        .err_outp_errn           ( (monitor_detail_live[88] | monitor_detail_event[88])            ),
        .dsm_ls1                 ( adc_dsm_ls1                                                       ),
        .dsm_ls2                 ( adc_dsm_ls2                                                       ),
        .dsm_ls3                 ( adc_dsm_ls3                                                       ),
        .dsm_hs1                 ( adc_dsm_hs1                                                       ),
        .dsm_hs2                 ( adc_dsm_hs2                                                       ),
        .dsm_hs3                 ( adc_dsm_hs3                                                       ),
        .rdm_ls1                 ( adc_rdm_ls1                                                       ),
        .rdm_ls2                 ( adc_rdm_ls2                                                       ),
        .rdm_ls3                 ( adc_rdm_ls3                                                       ),
        .rdm_hs1                 ( adc_rdm_hs1                                                       ),
        .rdm_hs2                 ( adc_rdm_hs2                                                       ),
        .rdm_hs3                 ( adc_rdm_hs3                                                       ),
        .temp_ls1                ( '0                                                              ),
        .temp_ls2                ( '0                                                              ),
        .temp_ls3                ( '0                                                              ),
        .temp_hs1                ( '0                                                              ),
        .temp_hs2                ( '0                                                              ),
        .temp_hs3                ( '0                                                              ),
        .wwlc                    ( wwd_loop_count                                                  ),
        .cc_lowb                 ( wwd_count_low                                                   ),
        .cc_medb                 ( wwd_count_mid                                                   ),
        .cc_highb                ( wwd_count_high                                                  ),
        .res_vcc                 ( '0                                                              ),
        .res_cb                  ( '0                                                              ),
        .res_vs                  ( '0                                                              ),
        .res_vdh                 ( '0                                                              ),
        .frame_addrbit7          (                                                                 ),
        .soft_addrbit7_en        (                                                                 ),
        .page1_st_0x7f           ( spi_page_sel                                                    ),
        .page1_unlocked_i        ( spi_page_unlocked                                               ),
        .page0_set_i             ( spi_page0_set                                                   ),
        .frame_addr_en_i         ( 1'b0                                                            ),
        .clk_i                   ( i_clk28m                                                        ),
        .rst_n_i                 ( i_rst_n                                                         ),
        .reg_bus                 ( spec_bus                                                        )
    );

    logic [7:0] scan_fast_password;
    logic [7:0] pll_bypass_password;
    logic [7:0] scan_mode_password;
    logic [7:0] iddq_password;

    bit_sync u_factory_test_sync (
        .clk_i   ( i_clk28m            ),
        .rst_ni  ( i_rst_n             ),
        .async_i ( i_factory_test_mode ),
        .sync_o  ( factory_test_sync   )
    );

    // Raw low immediately withdraws permission; analog must hold this input
    // stable around an ILB write edge. The synchronized high prevents early entry.
    assign factory_write_en = factory_test_sync && i_factory_test_mode;
    assign otp_factory_write_en_o = factory_write_en;

    ilb_reg_bank_user #(
        .UDLY ( UDLY )
    ) u_ilb_reg_bank_user (
        .factory_write_en_i      ( factory_write_en       ),
        .scan_fast_out           ( scan_fast_password     ),
        .pll_bypass_out          ( pll_bypass_password    ),
        .scan_mode_out           ( scan_mode_password     ),
        .iddq_en_out             ( iddq_password          ),
        .dadc_en                 ( cfg_dadc_en              ),
        .dadc_reset_z            ( cfg_dadc_reset_z         ),
        .dadc_sense_en           ( cfg_dadc_sense_en        ),
        .dadc_hsvds              ( cfg_dadc_hsvds           ),
        .dadc_comp_mode2         ( cfg_dadc_comp_mode[2]  ),
        .dadc_comp_mode1         ( cfg_dadc_comp_mode[1]  ),
        .dadc_comp_mode0         ( cfg_dadc_comp_mode[0]  ),
        .dadc_sel_vdhx           ( cfg_dadc_sel_vdhx        ),
        .dadc_trigger_mode       ( cfg_dadc_trigger_mode    ),
        .dadc_hadc_trig          ( cfg_dadc_hadc_trig       ),
        .dadc_pfb                ( cfg_dadc_pfb           ),
        .dadc_comp_vth0          ( cfg_dadc_comp_vth0     ),
        .dadc_comp_vth1          ( cfg_dadc_comp_vth1     ),
        .dadc_comp_vth2          ( cfg_dadc_comp_vth2     ),
        .dadc_comp_hys0          ( cfg_dadc_comp_hys0     ),
        .dadc_comp_hys1          ( cfg_dadc_comp_hys1     ),
        .dadc_comp_hys2          ( cfg_dadc_comp_hys2     ),
        .dadc_sample_time        ( cfg_dadc_sample_time     ),
        .f_bl_rdm                ( cfg_f_bl_rdm             ),
        .dadc_sar_steps          ( cfg_dadc_sar_steps     ),
        .dadc_bypass_ana         ( cfg_dadc_bypass_ana      ),
        .ana_test0               (                        ),
        .ana_test1               (                        ),
        .ana_test2               (                        ),
        .ana_test3               (                        ),
        .ana_test4               (                        ),
        .ana_test5               (                        ),
        .ana_test6               (                        ),
        .ana_test7               (                        ),
        .ana_test8               (                        ),
        .ana_test9               (                        ),
        .ana_test_rd0            ( '0                     ),
        .ana_test_rd1            ( '0                     ),
        .ana_test_rd2            ( '0                     ),
        .ana_test_rd3            ( '0                     ),
        .ana_test_rd4            ( '0                     ),
        .goto_idle               (                        ),
        .goto_idle_clr           ( '0                     ),
        .goto_init               (                        ),
        .goto_init_clr           ( '0                     ),
        .csa_clk_sel             (                        ),
        .sadc_clk_sel            ( cfg_sadc_clk_sel         ),
        .dadc_clk_sel            ( dadc_clk_sel_o           ),
        .currupt_en              (                        ),
        .wwd_always_open         ( cfg_wwd_always_open    ),
        .gate_path_en            ( cfg_gate_path_en       ),
        .dt_bypass               ( cfg_dt_bypass          ),
        .osc_check_en            (                        ),
        .osc_check_en_clr        ( '0                     ),
        .lbist_done              ( lbist_done_i           ),
        .abist_done              ( '0                     ),
        .lbist_status            ( lbist_status_i         ),
        .lbist_o                 ( lbist_result_i         ),
        .page1_st_0xff           ( spi_page_sel ),
        .soft_addrbit7_dis       (                        ),
        .vs_adc_out              ( '0                     ),
        .vdhp_adc_out            ( '0                     ),
        .cb_adc_out              ( '0                     ),
        .vcc_adc_out             ( '0                     ),
        .hs1_temp_adc_out        ( '0                     ),
        .hs2_temp_adc_out        ( '0                     ),
        .hs3_temp_adc_out        ( '0                     ),
        .ls1_temp_adc_out        ( '0                     ),
        .ls2_temp_adc_out        ( '0                     ),
        .ls3_temp_adc_out        ( '0                     ),
        .res_dvdd                ( '0                     ),
        .res_avdd                ( '0                     ),
        .res_pvdd                ( '0                     ),
        .res_csa1_vdd            ( '0                     ),
        .res_csa2_vdd            ( '0                     ),
        .res_csa3_vdd            ( '0                     ),
        .clk_i                   ( i_clk28m               ),
        .rst_n_i                 ( i_rst_n                ),
        .reg_bus                 ( user_bus               )
    );


    // MPW has no dedicated ENA, INH_N or SOFF_N pads. The user enable
    // resets low. Mask test activity independently of the software request.
    assign mpw_normal_mode = ~(i_scan_mode | lbist_state_i | lbist_en_i | lbist_start_i | lbist_recover_i);

    gate_path #(
        .UDLY ( UDLY )
    ) u_gate_path (
        .clk_i                   ( i_clk28m                     ),
        .rst_n_i                 ( i_rst_n                      ),
        .ih_n_i                  ( {i_ih3_n, i_ih2_n, i_ih1_n}  ),
        .il_i                    ( {i_il3, i_il2, i_il1}        ),
        .output_stage_en_i       ( cfg_gate_path_en             ),
        .hb_enable_i             ( {cfg_en_hb3 & ~cfg_dis_hb3, cfg_en_hb2 & ~cfg_dis_hb2, cfg_en_hb1 & ~cfg_dis_hb1} ),
        .normal_mode_i           ( mpw_normal_mode              ),
        .ena_i                   ( 1'b1                         ),
        .inh_n_i                 ( 1'b1                         ),
        .soff_n_i                ( 1'b1                         ),
        .dt_bypass_i             ( cfg_dt_bypass                ),
        .dt_hs_i                 ( cfg_dths ),
        .dt_ls_i                 ( cfg_dtls ),
        .input_diag_en_i         ( cfg_in_diag_act ),
        .shutdown_all_i          ( monitor_fast_all             ),
        .shutdown_hb_i           ( monitor_fast_hb              ),
        .shutdown_hs_i           ( monitor_fast_hs              ),
        .shutdown_ls_i           ( monitor_fast_ls              ),
        .brake_hs_off_i          ( '0                           ),
        .brake_ls_on_i           ( '0                           ),
        .gh_o                    ( gate_gh                      ),
        .gl_o                    ( gate_gl                      ),
        .gh_cmd_o                ( gate_gh_cmd                  ),
        .gl_cmd_o                ( gate_gl_cmd                  ),
        .hs_req_o                ( gate_hs_req                  ),
        .ls_req_o                ( gate_ls_req                  ),
        .hs_dt_ready_o           (                              ),
        .ls_dt_ready_o           (                              ),
        .shoot_through_o         (                              ),
        .input_pattern_event_o   ( gate_input_event             )
    );

    monitor_top #(
        .UDLY ( UDLY )
    ) u_monitor_top (
        .clk_i                   ( i_clk28m                     ),
        .rst_n_i                 ( i_rst_n                      ),
        .normal_mode_i           ( '0                           ),
        .self_test_mode_i        ( '0                           ),
        .safe_state_i            ( 1'b1                         ),
        .hb_enable_i             ( {cfg_en_hb3 & ~cfg_dis_hb3, cfg_en_hb2 & ~cfg_dis_hb2, cfg_en_hb1 & ~cfg_dis_hb1} ),
        .gh_cmd_i                ( gate_gh_cmd                  ),
        .gl_cmd_i                ( gate_gl_cmd                  ),
        .hs_req_i                ( gate_hs_req                  ),
        .ls_req_i                ( gate_ls_req                  ),
        .input_pattern_event_i   ( gate_input_event             ),
        .ddp_gh_obs_i            ( '0                           ),
        .ddp_gl_obs_i            ( '0                           ),
        .hsdrv_erfb_i            ( '0                           ),
        .lsdrv_erfb_i            ( '0                           ),
        .cb_ov_i                 ( '0                           ),
        .ch2_cl2_ov_i            ( '0                           ),
        .bh_sh_ov_i              ( '0                           ),
        .bh_sh_uv_i              ( '0                           ),
        .vs_old_i                ( '0                           ),
        .cp1_old_i               ( '0                           ),
        .cp2_old_i               ( '0                           ),
        .ot_sd_i                 ( '0                           ),
        .ot_w_i                  ( '0                           ),
        .uv_vcc_rom_i            ( '0                           ),
        .uv_reg5_i               ( '0                           ),
        .uv_reg6_i               ( '0                           ),
        .ov_reg6_i               ( '0                           ),
        .uv_reg4_i               ( '0                           ),
        .ov_reg1_i               ( '0                           ),
        .csa_oc_i                ( '0                           ),
        .adc_vs_uv_i             ( '0                           ),
        .adc_vs_ov_i             ( '0                           ),
        .adc_vdhp_uv_i           ( '0                           ),
        .adc_vdhp_ov_i           ( '0                           ),
        .adc_vdhp_ld_i           ( '0                           ),
        .adc_vcc_uv_i            ( '0                           ),
        .adc_vcc_ov_i            ( '0                           ),
        .adc_cb_uv_i             ( '0                           ),
        .scd_cmp_i               ( '0                           ),
        .scd_valid_i             ( '0                           ),
        .output_fb_i             ( '0                           ),
        .f_uv_bs_i               ( cfg_f_uv_bs ),
        .f_uv_cb_i               ( cfg_f_uv_cb ),
        .f_uv_vdh_i              ( cfg_f_uv_vdh ),
        .f_uv_vs_i               ( cfg_f_uv_vs ),
        .f_uv_vcc_i              ( cfg_f_uv_vcc ),
        .f_ov_vcc_i              ( cfg_f_ov_vcc ),
        .f_ov_vdh_i              ( cfg_f_ov_vdh ),
        .f_ov_vs_i               ( cfg_f_ov_vs ),
        .f_ot_sd_i               ( cfg_f_ot_sd ),
        .f_ot_w_i                ( cfg_f_ot_w ),
        .f_bl_scd_i              ( cfg_f_bl_scd ),
        .f_fi_scd_i              ( cfg_f_fi_scd ),
        .scd_threshold_i         ( {cfg_sc_hs_1, cfg_sc_hs_2, cfg_sc_hs_3, cfg_sc_ls_1, cfg_sc_ls_2, cfg_sc_ls_3} ),
        .st_scd_hs_i             ( cfg_st_scd_hs ),
        .st_scd_ls_i             ( cfg_st_scd_ls ),
        .fault_live_o            ( monitor_fault_live           ),
        .fault_event_o           ( monitor_fault_event          ),
        .detail_live_o           ( monitor_detail_live          ),
        .detail_event_o          ( monitor_detail_event         ),
        .scd_live_o              (                              ),
        .scd_event_o             (                              ),
        .vdh_ov_live_o           (                              ),
        .vdh_ov_event_o          (                              ),
        .status_hw_clear_o       (                              ),
        .fast_shutdown_all_o     ( monitor_fast_all             ),
        .fast_shutdown_hb_o      ( monitor_fast_hb              ),
        .fast_shutdown_hs_o      ( monitor_fast_hs              ),
        .fast_shutdown_ls_o      ( monitor_fast_ls              ),
        .output_disable_req_o    (                              ),
        .self_test_result_o      (                              ),
        .self_test_done_o        (                              )
    );

    assign o_gh1 = gate_gh[0];
    assign o_gh2 = gate_gh[1];
    assign o_gh3 = gate_gh[2];
    assign o_gl1 = gate_gl[0];
    assign o_gl2 = gate_gl[1];
    assign o_gl3 = gate_gl[2];


    wwd_core #(
        .UDLY ( UDLY )
    ) u_wwd_core (
        .clk_i                     ( i_clk28m          ),
        .rst_n_i                   ( i_rst_n           ),
        .rd_0x00_en_i              ( spi_wwd_service ),
        .wwd_en_i                  ( cfg_spi_wwd_act ),
        .wwd_always_open_i         ( cfg_wwd_always_open ),
        .wwd_count_i               ( cfg_wwd_count ),
        .wwd_ratio_i               ( cfg_wwd_ratio ),
        .wwd_period_i              ( cfg_wwd_tp ),
        .wwlc_o                    ( wwd_loop_count    ),
        .wwd_service_error_o       ( wwd_service_error ),
        .wwd_service_error_pulse_o (                   ),
        .wwd_service_ok_pulse_o    (                   ),
        .wwd_timeout_pulse_o       (                   ),
        .wwd_fault_set_pulse_o     (                   ),
        .wwd_fault_o               ( wwd_fault         ),
        .cc_lowb_o                 ( wwd_count_low     ),
        .cc_medb_o                 ( wwd_count_mid     ),
        .cc_highb_o                ( wwd_count_high    )
    );

    // SADC is a stub. Until the system mode FSM is integrated, keep the
    // ADC subsystem's idle indication asserted for DADC initialization.
    adc_subsystem #(
        .UDLY ( UDLY )
    ) u_adc_subsystem (
        .sys_clk                 ( i_clk28m               ),
        .sys_rst_n               ( i_rst_n                ),
        .sadc_clk                ( sadc_clk_i             ),
        .sadc_clkn               ( sadc_clkn_i            ),
        .sadc_rst_n              ( sadc_rst_n_i           ),
        .i_inh_n                 ( 1'b1                   ),
        .i_sadc_init_done        ( '0                     ),
        .i_sadc_data_out         ( '0                     ),
        .i_sadc_conv_end         ( '0                     ),
        // SADC-specific control fields are not defined in the current banks.
        .sadc_flip_msb           ( '0                     ),
        .sadc_stop_conv          ( '0                     ),
        .sadc_sar_step           ( '0                     ),
        .sadc_channel            ( '0                     ),
        .vcc_select              ( cfg_vcc_select           ),
        .sadc_clk_sel            ( cfg_sadc_clk_sel         ),
        .sadc_en                 ( '0                     ),
        .sadc_en_sample_clk      ( '0                     ),
        .sadc_reset_z            ( '0                     ),
        .sadc_mannual_mode       ( '0                     ),
        .sadc_trig               ( '0                     ),
        .sadc_sample_time        ( '0                     ),
        .idle_m                  ( 1'b1                   ),
        .i_ot_w                  ( '0                     ),
        .i_ot_sd                 ( '0                     ),
        .dis_ov_ld_vdhp          ( cfg_dis_ov_ld_vdh        ),
        .dis_sd_vdh              ( cfg_dis_sd_vdh           ),
        .tl_ov_vs                ( cfg_tl_ov_vs             ),
        .tl_uv_vs                ( cfg_tl_uv_vs             ),
        .tl_ov_vdh               ( cfg_tl_ov_vdh            ),
        .tl_uv_vdh               ( cfg_tl_uv_vdh            ),
        .tl_uv_cb                ( cfg_tl_uv_cb             ),
        .tl_ov_vcc               ( cfg_tl_ov_vcc            ),
        .tl_uv_vcc               ( cfg_tl_uv_vcc            ),
        .f_uv_vs                 ( cfg_f_uv_vs                                                     ),
        .f_uv_vdp                ( cfg_f_uv_vdh             ),// ADC port documents VDH undervoltage filter
        .f_uv_cb                 ( cfg_f_uv_cb                                                     ),
        .f_uv_vcc                ( cfg_f_uv_vcc                                                    ),
        .f_ov_vs                 ( cfg_f_ov_vs                                                     ),
        .f_ov_vdh                ( cfg_f_ov_vdh                                                    ),
        .f_ov_vcc                ( cfg_f_ov_vcc                                                    ),
        .f_ot_w                  ( cfg_f_ot_w                                                      ),
        .f_ot_sd                 ( cfg_f_ot_sd                                                     ),
        .dadc_clk                ( dadc_clk_i             ),
        .dadc_clk_n              ( dadc_clkn_i            ),
        .dadc_rst_n              ( dadc_rst_n_i           ),
        .dadc_trim_offset_i      ( dadc_trim_offset_i     ),
        .i_dadc_init_done        ( i_dadc_init_done       ),
        .i_dadc_data_out1        ( i_dadc_data_out1       ),
        .i_dadc_data_out2        ( i_dadc_data_out2       ),
        .i_dadc_data_out3        ( i_dadc_data_out3       ),
        .i_dadc_conv_end         ( i_dadc_conv_end        ),
        .dadc_en                 ( cfg_dadc_en              ),
        .dadc_reset_z            ( cfg_dadc_reset_z         ),
        .dadc_sense_en           ( cfg_dadc_sense_en        ),
        .dadc_hsvds              ( cfg_dadc_hsvds           ),
        .dadc_comp_mode          ( cfg_dadc_comp_mode      ),
        .dadc_comp_vth_reg0      ( cfg_dadc_comp_vth0      ),
        .dadc_comp_vth_reg1      ( cfg_dadc_comp_vth1      ),
        .dadc_comp_vth_reg2      ( cfg_dadc_comp_vth2      ),
        .dadc_comp_hys_reg0      ( cfg_dadc_comp_hys0      ),
        .dadc_comp_hys_reg1      ( cfg_dadc_comp_hys1      ),
        .dadc_comp_hys_reg2      ( cfg_dadc_comp_hys2      ),
        .dadc_sel_vdhx           ( cfg_dadc_sel_vdhx        ),
        .dadc_bypass_ana         ( cfg_dadc_bypass_ana      ),
        .dadc_trigger_mode       ( cfg_dadc_trigger_mode    ),
        .dadc_hadc_trig          ( cfg_dadc_hadc_trig       ),
        .dadc_sample_time        ( cfg_dadc_sample_time     ),
        .dadc_clk_sel            ( dadc_clk_sel_o           ),
        .f_bl_scd                ( cfg_f_bl_scd                                                    ),
        .f_fi_scd                ( cfg_f_fi_scd                                                    ),
        .f_bl_rdm                ( cfg_f_bl_rdm             ),
        .sc_hs_1                 ( cfg_sc_hs_1                                                     ),
        .sc_hs_2                 ( cfg_sc_hs_2                                                     ),
        .sc_hs_3                 ( cfg_sc_hs_3                                                     ),
        .sc_ls_1                 ( cfg_sc_ls_1                                                     ),
        .sc_ls_2                 ( cfg_sc_ls_2                                                     ),
        .sc_ls_3                 ( cfg_sc_ls_3                                                     ),
        .ds_hs1                  ( cfg_ds_hs1               ),
        .ds_hs2                  ( cfg_ds_hs2               ),
        .ds_hs3                  ( cfg_ds_hs3               ),
        .ds_ls1                  ( cfg_ds_ls1               ),
        .ds_ls2                  ( cfg_ds_ls2               ),
        .ds_ls3                  ( cfg_ds_ls3               ),
        .drev_hs1                ( cfg_drev_hs1             ),
        .drev_hs2                ( cfg_drev_hs2             ),
        .drev_hs3                ( cfg_drev_hs3             ),
        .drev_ls1                ( cfg_drev_ls1             ),
        .drev_ls2                ( cfg_drev_ls2             ),
        .drev_ls3                ( cfg_drev_ls3             ),
        .self_test_m             ( '0                     ),
        .i_gh1                   ( o_gh1                  ),
        .i_gh2                   ( o_gh2                  ),
        .i_gh3                   ( o_gh3                  ),
        .i_gl1                   ( o_gl1                  ),
        .i_gl2                   ( o_gl2                  ),
        .i_gl3                   ( o_gl3                  ),
        .i_pfb_1                 ( cfg_dadc_pfb[0]        ),
        .i_pfb_2                 ( cfg_dadc_pfb[1]        ),
        .i_pfb_3                 ( cfg_dadc_pfb[2]        ),
        .st_scd_hs               ( '0                     ),
        .st_scd_ls               ( '0                     ),
        .st_hs                   ( '0                     ),
        .st_ls                   ( '0                     ),
        .spi_rd_dsm_hs1          ( adc_rd_dsm_hs1           ),
        .spi_rd_dsm_hs2          ( adc_rd_dsm_hs2           ),
        .spi_rd_dsm_hs3          ( adc_rd_dsm_hs3           ),
        .spi_rd_dsm_ls1          ( adc_rd_dsm_ls1           ),
        .spi_rd_dsm_ls2          ( adc_rd_dsm_ls2           ),
        .spi_rd_dsm_ls3          ( adc_rd_dsm_ls3           ),
        .spi_rd_rdm_hs1          ( adc_rd_rdm_hs1           ),
        .spi_rd_rdm_hs2          ( adc_rd_rdm_hs2           ),
        .spi_rd_rdm_hs3          ( adc_rd_rdm_hs3           ),
        .spi_rd_rdm_ls1          ( adc_rd_rdm_ls1           ),
        .spi_rd_rdm_ls2          ( adc_rd_rdm_ls2           ),
        .spi_rd_rdm_ls3          ( adc_rd_rdm_ls3           ),
        .o_sadc_en               (                        ),
        .o_sadc_en_sample_clk    (                        ),
        .o_sadc_mux_sel          (                        ),
        .o_sadc_reset_z          (                        ),
        .o_sadc_en_conv          (                        ),
        .res_vs                  (                        ),
        .res_vdh                 (                        ),
        .res_cb                  (                        ),
        .res_vcc                 (                        ),
        .temp_hs1                (                        ),
        .temp_hs2                (                        ),
        .temp_hs3                (                        ),
        .temp_ls1                (                        ),
        .temp_ls2                (                        ),
        .temp_ls3                (                        ),
        .res_dvdd                (                        ),
        .res_avdd                (                        ),
        .res_pvdd                (                        ),
        .res_csa1_vdd            (                        ),
        .res_csa2_vdd            (                        ),
        .res_csa3_vdd            (                        ),
        .err_uv_cb               (                        ),
        .err_uv_vs               (                        ),
        .err_uv_vcc              (                        ),
        .err_uv_vdh              (                        ),
        .err_ov_vs               (                        ),
        .err_ov_vdh              (                        ),
        .err_ov_vcc              (                        ),
        .err_ot                  (                        ),
        .err_op3_ov              (                        ),
        .err_op3_uv              (                        ),
        .err_op2_ov              (                        ),
        .err_op2_uv              (                        ),
        .err_op1_ov              (                        ),
        .err_op1_uv              (                        ),
        .sd_ot                   (                        ),
        .sd_ov_vs                (                        ),
        .sd_ov_vdh               (                        ),
        .sd_uv_cb                (                        ),
        .err_ov_ld_vdh           (                        ),
        .dsm_hs3                 ( adc_dsm_hs3              ),
        .dsm_hs2                 ( adc_dsm_hs2              ),
        .dsm_hs1                 ( adc_dsm_hs1              ),
        .dsm_ls3                 ( adc_dsm_ls3              ),
        .dsm_ls2                 ( adc_dsm_ls2              ),
        .dsm_ls1                 ( adc_dsm_ls1              ),
        .rdm_hs3                 ( adc_rdm_hs3              ),
        .rdm_hs2                 ( adc_rdm_hs2              ),
        .rdm_hs1                 ( adc_rdm_hs1              ),
        .rdm_ls3                 ( adc_rdm_ls3              ),
        .rdm_ls2                 ( adc_rdm_ls2              ),
        .rdm_ls1                 ( adc_rdm_ls1              ),
        .err_scd_hs3             (                        ),
        .err_scd_hs2             (                        ),
        .err_scd_hs1             (                        ),
        .err_scd_ls3             (                        ),
        .err_scd_ls2             (                        ),
        .err_scd_ls1             (                        ),
        .hs3_extension           (                        ),
        .hs2_extension           (                        ),
        .hs1_extension           (                        ),
        .ls3_extension           (                        ),
        .ls2_extension           (                        ),
        .ls1_extension           (                        ),
        .o_dadc_en               ( o_dadc_en              ),
        .o_dadc_en_conv          ( o_dadc_en_conv         ),
        .o_dadc_reset_n          ( o_dadc_reset_n         ),
        .o_dadc_sel_hsvds        ( o_dadc_hsvds           ),
        .o_dadc_sense_en         ( o_dadc_sense_en        ),
        .o_dadc_comp_vth1        ( o_dadc_comp_vth1       ),
        .o_dadc_comp_vth2        ( o_dadc_comp_vth2       ),
        .o_dadc_comp_vth3        ( o_dadc_comp_vth3       )
    );

    // The DADC clock is passed through without functional logic.
    assign o_dadc_clk = dadc_clk_i;

    // Register-controlled analog interface outputs.
    assign o_dadc_sar_steps = cfg_dadc_sar_steps;
    assign o_dadc_sel_vdhx  = cfg_dadc_sel_vdhx;
    assign o_dadc_comp_mode = cfg_dadc_comp_mode;
    assign o_bypass_adc_ana = cfg_dadc_bypass_ana;
    assign o_reg            = '0;
    assign o_scan_do0       = '0;
    assign o_scan_mode_out  = (scan_mode_password == 8'h33);
    assign o_scan_fast_out  = (scan_fast_password == 8'h11);
    assign o_en_iddq        = (iddq_password == 8'h44);
    assign o_pll_bypass     = (pll_bypass_password == 8'h22);

endmodule // lbist_top
