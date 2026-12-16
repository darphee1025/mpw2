/*=====================================================================
Project    : JWQ79803_MPW
File       : dig_core.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : Digital core with clock, reset and LBIST control
Description: Contains CRU, LBIST controller, OTP subsystem and test core.
             A simulation-only model substitutes for the inserted LBIST logic.
             LBIST triggers and reference clock remain pending.
=======================================================================*/
`timescale 1ns/10ps

module dig_core #(
    parameter integer UDLY = 1
)(
    input  logic                                 i_clk28m           ,// from dig_top: 28 MHz system clock
    input  logic                                 i_rst_n            ,// from dig_top: active-low system reset
    input  logic                                 i_mosi             ,// from scan_ctrl: SPI serial data from the host
    input  logic                                 i_sck              ,// from dig_top: SPI serial clock from the host
    input  logic                                 i_csn              ,// from dig_top: SPI chip select, active low
    output logic                                 o_miso             ,// to scan_ctrl: SPI serial data to the host
    input  logic                                 i_ih1_n            ,// from scan_ctrl: phase 1 high-side request, active low
    input  logic                                 i_ih2_n            ,// from scan_ctrl: phase 2 high-side request, active low
    input  logic                                 i_ih3_n            ,// from scan_ctrl: phase 3 high-side request, active low
    input  logic                                 i_il1              ,// from scan_ctrl: phase 1 low-side request, active high
    input  logic                                 i_il2              ,// from scan_ctrl: phase 2 low-side request, active high
    input  logic                                 i_il3              ,// from scan_ctrl: phase 3 low-side request, active high
    output logic                                 o_gh1              ,// to scan_ctrl: phase 1 high-side gate command
    output logic                                 o_gh2              ,// to scan_ctrl: phase 2 high-side gate command
    output logic                                 o_gh3              ,// to scan_ctrl: phase 3 high-side gate command
    output logic                                 o_gl1              ,// to scan_ctrl: phase 1 low-side gate command
    output logic                                 o_gl2              ,// to scan_ctrl: phase 2 low-side gate command
    output logic                                 o_gl3              ,// to scan_ctrl: phase 3 low-side gate command
    input  logic [2:0]                           i_dadc_init_done   ,// from scan_ctrl: ADC initialization complete, one bit per channel
    input  logic [2:0]                           i_dadc_conv_end    ,// from scan_ctrl: ADC conversion complete and data valid, one bit per channel
    input  logic [7:0]                           i_dadc_data_out1   ,// from scan_ctrl: channel 1 ADC result, MSB is sign
    input  logic [7:0]                           i_dadc_data_out2   ,// from scan_ctrl: channel 2 ADC result, MSB is sign
    input  logic [7:0]                           i_dadc_data_out3   ,// from scan_ctrl: channel 3 ADC result, MSB is sign
    output logic [2:0]                           o_dadc_en          ,// to scan_ctrl: ADC enable, one bit per channel
    output logic                                 o_dadc_clk         ,// to scan_ctrl: analog differential ADC clock, typical 28 MHz
    output logic [2:0]                           o_dadc_en_conv     ,// to scan_ctrl: ADC conversion enable, one bit per channel
    output logic [2:0]                           o_dadc_reset_n     ,// to scan_ctrl: analog ADC reset, active low, one bit per channel
    output logic [3:0]                           o_dadc_sar_steps   ,// to scan_ctrl: SAR comparison count, shared by the three channels
    output logic [2:0]                           o_dadc_hsvds       ,// to scan_ctrl: ADC sample selection per channel: 0 low-side, 1 high-side
    output logic [2:0]                           o_dadc_sense_en    ,// to scan_ctrl: ADC input switch enable, active high per channel
    output logic                                 o_dadc_sel_vdhx    ,// to scan_ctrl: shared sample node selection: 0 VDHP, 1 VDHX
    output logic [2:0]                           o_dadc_comp_mode   ,// to scan_ctrl: shared mode broadcast to 3 channels: 0 ADC, 1 VDS comparison
    output logic [7:0]                           o_dadc_comp_vth1   ,// to scan_ctrl: channel 1 comparison threshold from registers
    output logic [7:0]                           o_dadc_comp_vth2   ,// to scan_ctrl: channel 2 comparison threshold from registers
    output logic [7:0]                           o_dadc_comp_vth3   ,// to scan_ctrl: channel 3 comparison threshold from registers
    output logic                                 o_bypass_adc_ana   ,// to scan_ctrl: analog differential ADC bypass control
    output logic [79:0]                          o_reg              ,// to scan_ctrl: 80-bit register interface bus to analog
    input  logic [39:0]                          i_reg              ,// from scan_ctrl: 40-bit register interface bus from analog
    input  logic                                 i_otp_ehv          ,// from dig_top: 5 V OTP EHV, direct to OTP macro only
    input  logic                                 i_otp_vrruv        ,// from scan_ctrl: OTP VRR undervoltage, active high per otp_top; analog polarity pending confirmation
    input  logic                                 i_otp_ck           ,// from scan_ctrl: manual OTP clock
    input  logic                                 i_otp_sel          ,// from scan_ctrl: manual OTP select
    input  logic                                 i_otp_we           ,// from scan_ctrl: manual OTP write enable
    output logic                                 o_otp_ck           ,// to scan_ctrl: automatic OTP clock
    output logic                                 o_otp_sel          ,// to scan_ctrl: automatic OTP select
    output logic                                 o_otp_we           ,// to scan_ctrl: automatic OTP write enable
    output logic                                 o_otp_vpp_en       ,// to scan_ctrl: OTP VPP enable; polarity and connection pending confirmation
    output logic [1:0]                           o_otp_vrr_ctrl     ,// to scan_ctrl: OTP VRR control; two bits, bit order pending confirmation
    inout  wire                                  OTP_VREF           ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VDD            ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VSS            ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VPP            ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VRR            ,// OTP analog supply pass-through; macro connection pending
    input  logic                                 i_scan_mode        ,// from scan_ctrl: active-high latched scan mode returned by analog
    input  logic                                 i_scan_clk         ,// from dig_top: scan shift and capture clock
    input  logic                                 i_scan_rst_n       ,// from dig_top: active-low scan reset
    input  logic                                 i_scan_en          ,// from scan_ctrl: scan enable: 1 shift, 0 capture
    input  logic                                 i_scan_fast        ,// from scan_ctrl: active-high latched compressed scan selection from analog
    input  logic                                 i_scan_di0         ,// from scan_ctrl: scan chain 0 serial data input
    output logic                                 o_scan_do0         ,// to scan_ctrl: scan chain 0 serial data output
    input  logic                                 i_factory_test_mode,// from scan_ctrl: active-high factory test authorization from analog
    output logic                                 o_scan_mode_out    ,// to scan_ctrl: scan mode request to analog, user register local 0x22
    output logic                                 o_scan_fast_out    ,// to scan_ctrl: compressed scan request to analog, user register local 0x20
    output logic                                 o_en_iddq          ,// to scan_ctrl: active-high IDDQ measurement preparation request to analog
    input  logic                                 i_pll_bypass       ,// from scan_ctrl: PLL bypass indication from analog for OCC test clock control
    output logic                                 o_pll_bypass       ,// to scan_ctrl: PLL bypass control to analog for OCC test
    input  logic                                 i_pll_reset_n      ,// from dig_top: active-low PLL reset from analog for OCC test
    input  logic                                 i_ate_clk           // from dig_top: ATE clock input for OCC test clock path
);

    logic sys_clk            ;
    logic sys_rst_n          ;
    logic spi_sck_clk        ;
    logic spi_csn_clk        ;
    logic spi_frame_rst_n    ;
    logic spi_csn_idle       ;
    logic sadc_clk           ;
    logic sadc_clkn          ;
    logic sadc_rst_n         ;
    logic dadc_clk           ;
    logic dadc_clkn          ;
    logic dadc_rst_n         ;
    logic [1:0] dadc_clk_sel ;
    logic dadc_clk_en        ;
    logic lbist_ctrl_clk     ;
    logic lbist_clk_en       ;
    logic lbist_clk          ;
    logic core_rst_n         ;
    logic lbist_rst_n        ;
    logic otp_lbist_en       ;
    logic en_lbist_sel       ;
    logic fsm_lbist_en       ;
    logic lbist_status0      ;
    logic lbist_status1      ;
    logic lbist_st_err_clr   ;
    logic lbist_st_parity_ok ;
    logic lbist_st_onehot_ok ;
    logic lbist_st_err       ;
    logic lbist_en           ;
    logic lbist_start        ;
    logic lbist_state        ;
    logic lbist_result       ;
    logic lbist_done         ;
    logic [1:0] lbist_status ;
    logic lbist_recover      ;
    logic startup_done       ;
    logic startup_lbist_start;
    logic otp_factory_write_en;
    logic otp_manual_write_en;
    logic otp_vpp_request_raw;
    logic lbist_mode_start   ;
    logic [29:0] user_misr_signature;
    logic [30:0] user_prpg_seed;
    logic [15:0] user_pattern_count_data;

    // Width of the checked payload generated by the default OTP page.
    localparam integer OTP_DATA_WIDTH = 1000;
    reg_bus_if u_otp_bus();
    reg_bus_if u_core_otp_bus();
    logic       core_gh1;
    logic       core_gh2;
    logic       core_gh3;
    logic       core_gl1;
    logic       core_gl2;
    logic       core_gl3;
    logic [2:0] core_dadc_en;
    logic [2:0] core_dadc_en_conv;
    logic [2:0] core_dadc_sense_en;
    logic [2:0] core_dadc_reset_n;
    logic       core_bypass_adc_ana;
    logic       core_scan_mode_out;
    logic       core_scan_fast_out;
    logic       core_en_iddq;
    logic       core_pll_bypass;
    logic       core_dadc_clk_en;
    logic       core_otp_factory_write_en;

    logic                      otp_busy         ;
    logic                      otp_por_done     ;
    logic                      otp_image_valid  ;
    logic                      otp_crc_err      ;
    logic                      otp_active_page  ;
    logic                      otp_stream_start ;
    logic [7:0]                otp_stream_data  ;
    logic [11:0]               dadc_trim_offset;
    logic [7:0]                otp_payload [0:(OTP_DATA_WIDTH+7)/8-1];
    logic                      otp_stream_valid ;
    logic                      otp_stream_done  ;

    // The MPW interface has no independent 100 kHz clock. Disable the
    // reference-clock checker until the analog clock and control are defined.
    // Functional enables and divider settings are provisional tie-offs.
    cru #(
        .UDLY ( UDLY )
    ) u_cru (
        .scan_mode          ( i_scan_mode    ),
        .scan_clk           ( i_scan_clk     ),
        .scan_rst_n         ( i_scan_rst_n   ),
        .osc_clk1_i         ( i_clk28m       ),
        .osc_clk2_i         ( 1'b0           ),
        .csn_i              ( i_csn          ),
        .sck_i              ( i_sck          ),
        .por_n_i            ( i_rst_n        ),
        .run_dig_i          ( 1'b1           ),
        .soft_reset_i       ( 1'b0           ),
        .lbist_rst_n_i      ( lbist_rst_n    ),
        .startup_done_i     ( startup_done   ),
        .csa_clk_sel_i      ( 2'b00          ),
        .sadc_clk_sel_i     ( 2'b00          ),
        .dadc_clk_sel_i     ( dadc_clk_sel   ),
        .en_auto_cal_i      ( 1'b0           ),
        .en_csa_i           ( 1'b0           ),
        .en_sadc_i          ( 1'b0           ),
        .en_dadc_i          ( dadc_clk_en    ),
        .low_power_mode_i   ( 1'b0           ),
        .user_reg_vld_i     ( 1'b1           ),
        .lbist_ctrl_en_i    ( 1'b1           ),
        .lbist_clk_en_i     ( lbist_clk_en   ),
        .osc_check_start_i  ( 1'b0           ),
        .ref_clk            (                ),
        .spi_sck_clk        ( spi_sck_clk    ),
        .spi_csn_clk        ( spi_csn_clk    ),
        .spi_frame_rst_n    ( spi_frame_rst_n),
        .spi_csn_idle       ( spi_csn_idle   ),
        .sys_clk            ( sys_clk        ),
        .lbist_clk          ( lbist_clk      ),
        .lbist_ctrl_clk     ( lbist_ctrl_clk ),
        .user_reg_clk       (                ),//not use
        .csa_clk            (                ),//not use
        .sadc_clk           ( sadc_clk       ),
        .sadc_clkn          ( sadc_clkn      ),
        .dadc_clk           ( dadc_clk       ),
        .dadc_clkn          ( dadc_clkn      ),
        .osc_check_busy     (                ),//not use
        .osc_check_en_clr   (                ),//not use
        .osc_check_done     (                ),//not use
        .osc_check_pass     (                ),//not use
        .osc_freq_fail      (                ),//not use
        .osc_stuck_fail     (                ),//not use
        .clkfail            (                ),//not use
        .osc_measured_count (                ),//not use
        .ref_rst_n          (                ),//not use
        .sys_rst_n          ( sys_rst_n      ),
        .core_rst_n         ( core_rst_n     ),
        .reg_rst_n          (                ),
        .efuse_load         (                ),//legacy pulse unused; otp_top starts its own POR load
        .spi_rst_n          (                ),//connect to spi_slave_top
        .csa_rst_n          (                ),//not use
        .sadc_rst_n         ( sadc_rst_n     ),
        .dadc_rst_n         ( dadc_rst_n     )
    );

    // Provisional project mapping: checked Page 1 payload byte 0 bit 0
    // (physical OTP 0x01[0]) enables startup LBIST. Confirm allocation before
    // freezing the OTP image; invalid images publish zero in otp_top.
    assign otp_lbist_en = otp_payload[0][0];
    // Page 1: DADC1 0x02[3:0], DADC2 0x02[7:4], DADC3 0x03[3:0].
    assign dadc_trim_offset = {otp_payload[2][3:0], otp_payload[1]};
    // Page 1 physical 0x76..0x79, 0x72..0x75 and 0x70..0x71;
    // the least-significant byte is at the lower address of each field.
    assign user_misr_signature     = {otp_payload[120][5:0], otp_payload[119], otp_payload[118], otp_payload[117]};
    assign user_prpg_seed          = {otp_payload[116][6:0], otp_payload[115], otp_payload[114], otp_payload[113]};
    assign user_pattern_count_data = {otp_payload[112], otp_payload[111]};

    startup_ctrl #(
        .UDLY ( UDLY )
    ) u_startup_ctrl (
        .clk_i           ( sys_clk             ),
        .rst_n_i         ( sys_rst_n           ),
        .otp_load_done_i ( otp_por_done        ),
        .lbist_enable_i  ( otp_lbist_en        ),
        .lbist_recover_i ( lbist_recover       ),
        .lbist_start_o   ( startup_lbist_start ),
        .startup_done_o  ( startup_done        )
    );

    assign lbist_mode_start = fsm_lbist_en | startup_lbist_start;
    // Manual ATE programming requires factory permission; software LOAD and
    // already accepted automatic operations retain their own control sequence.
    assign otp_manual_write_en = i_otp_we & otp_factory_write_en;
    // Keep VPP available for an accepted automatic program sequence; manual
    // VPP requests require the current factory permission.
    assign o_otp_vpp_en = otp_vpp_request_raw & (otp_factory_write_en | o_otp_we);

    // The controller clock is allowed to run so a future start request can
    // be accepted without depending on a clock enabled by the controller.
    // The supplied controller has no parameter override; keep it outside the
    // reset domain it resets and provide a continuous 28 MHz control clock.
    lbist_ctrl u_lbist_ctrl (
        .clk           ( lbist_ctrl_clk     ),
        .rst_n         ( sys_rst_n          ),
        .otp_lbist_en  ( otp_lbist_en       ),
        .en_lbist_sel  ( en_lbist_sel       ),
        .fsm_lbist_en  ( lbist_mode_start   ),
        .lbist_status0 ( lbist_status0      ),
        .lbist_status1 ( lbist_status1      ),
        .st_err_clr    ( lbist_st_err_clr   ),
        .st_parity_ok  ( lbist_st_parity_ok ),
        .st_onehot_ok  ( lbist_st_onehot_ok ),
        .st_err        ( lbist_st_err       ),
        .lbist_clk_en  ( lbist_clk_en       ),
        .lbist_en      ( lbist_en           ),
        .lbist_start   ( lbist_start        ),
        .lbist_state   ( lbist_state        ),
        .lbist_o       ( lbist_result       ),
        .lbist_done    ( lbist_done         ),
        .lbist_status  ( lbist_status       ),
        .lbist_rst_n   ( lbist_rst_n        ),
        .recover       ( lbist_recover      )
    );

    // OTP remains outside the LBIST reset domain so its startup image is not
    // reloaded when the test core is reset.
    // EHV and the five supplies pass through hierarchy directly to the macro.
    otp_top #(
        .UDLY        ( UDLY           ),
        .CLK_FREQ_HZ ( 28000000       ),
        .PAGE_ALL    ( 1'b0           ),
        .DATA_WIDTH  ( OTP_DATA_WIDTH )
    ) u_otp_top (
        .clk_i               ( sys_clk          ),
        .por_ni              ( sys_rst_n        ),
        .scan_mode_i         ( i_scan_mode      ),
        .otp_ehv_i           ( i_otp_ehv        ),
        .otp_vrruv_i         ( i_otp_vrruv      ),
        .otp_vrruv_wait_en_i ( 1'b1             ),
        .man_ck_i            ( i_otp_ck         ),
        .man_sel_i           ( i_otp_sel        ),
        .man_we_i            ( otp_manual_write_en ),
        .otp_auto_ck_o       ( o_otp_ck         ),
        .otp_auto_sel_o      ( o_otp_sel        ),
        .otp_auto_we_o       ( o_otp_we         ),
        .otp_vpp_en_o        ( otp_vpp_request_raw ),
        .otp_vrr_ctrl_o      ( o_otp_vrr_ctrl   ),
        .otp_busy_o          ( otp_busy         ),
        .por_load_done_o     ( otp_por_done     ),
        .otp_image_valid_o   ( otp_image_valid  ),
        .otp_crc_err_o       ( otp_crc_err      ),
        .active_page_o       ( otp_active_page  ),
        .otp_data_out        ( otp_payload      ),
        .otp_buf_req_start_i ( otp_stream_start ),
        .otp_buf_data_o      ( otp_stream_data  ),
        .otp_buf_data_vld_o  ( otp_stream_valid ),
        .otp_buf_data_done_o ( otp_stream_done  ),
        .OTP_VREF            ( OTP_VREF         ),
        .OTP_VDD             ( OTP_VDD          ),
        .OTP_VSS             ( OTP_VSS          ),
        .OTP_VPP             ( OTP_VPP          ),
        .OTP_VRR             ( OTP_VRR          ),
        .otp_bus             ( u_otp_bus        )
    );

    // Keep isolation outside the logic under test. Startup completion stays
    // low from POR through LBIST recovery, including the skipped-test decision.
    // The OTP loader remains autonomous. Block core requests at its ILB boundary.
    assign u_otp_bus.reg_req        = startup_done & u_core_otp_bus.reg_req;
    assign u_otp_bus.reg_sel        = startup_done & u_core_otp_bus.reg_sel;
    assign u_otp_bus.reg_write      = startup_done & u_core_otp_bus.reg_write;
    assign u_otp_bus.reg_addr       = u_core_otp_bus.reg_addr;
    assign u_otp_bus.reg_wdata      = u_core_otp_bus.reg_wdata;
    assign u_core_otp_bus.reg_ready = u_otp_bus.reg_ready;
    assign u_core_otp_bus.reg_error = u_otp_bus.reg_error;
    assign u_core_otp_bus.reg_rdata = u_otp_bus.reg_rdata;

    assign o_gh1                = startup_done ? core_gh1                  : '0;
    assign o_gh2                = startup_done ? core_gh2                  : '0;
    assign o_gh3                = startup_done ? core_gh3                  : '0;
    assign o_gl1                = startup_done ? core_gl1                  : '0;
    assign o_gl2                = startup_done ? core_gl2                  : '0;
    assign o_gl3                = startup_done ? core_gl3                  : '0;
    assign o_dadc_en            = startup_done ? core_dadc_en              : '0;
    assign o_dadc_en_conv       = startup_done ? core_dadc_en_conv         : '0;
    assign o_dadc_sense_en      = startup_done ? core_dadc_sense_en        : '0;
    assign o_dadc_reset_n       = startup_done ? core_dadc_reset_n         : '0;
    assign o_bypass_adc_ana     = startup_done ? core_bypass_adc_ana       : '0;
    assign o_scan_mode_out      = startup_done ? core_scan_mode_out        : '0;
    assign o_scan_fast_out      = startup_done ? core_scan_fast_out        : '0;
    assign o_en_iddq            = startup_done ? core_en_iddq              : '0;
    assign o_pll_bypass         = startup_done ? core_pll_bypass           : '0;
    assign dadc_clk_en          = startup_done ? core_dadc_clk_en          : '0;
    assign otp_factory_write_en = startup_done ? core_otp_factory_write_en : '0;

    // Insert Logic BIST into this functional core hierarchy.
    lbist_top #(
        .UDLY ( UDLY )
    ) u_lbist_top (
        .otp_busy_i           ( otp_busy            ),
        .otp_por_done_i       ( otp_por_done        ),
        .otp_image_valid_i    ( otp_image_valid     ),
        .otp_crc_err_i        ( otp_crc_err         ),
        .dadc_trim_offset_i   ( dadc_trim_offset    ),
        .otp_active_page_i    ( otp_active_page     ),
        .otp_stream_start_o   ( otp_stream_start    ),
        .otp_stream_data_i    ( otp_stream_data     ),
        .otp_stream_valid_i   ( otp_stream_valid    ),
        .otp_stream_done_i    ( otp_stream_done     ),
        .otp_bus              ( u_core_otp_bus      ),
        .lbist_clk_i          ( lbist_clk           ),
        .lbist_rst_n_i        ( sys_rst_n           ),
        .lbist_en_i           ( lbist_en            ),
        .lbist_start_i        ( lbist_start         ),
        .user_misr_signature    ( user_misr_signature     ),
        .user_prpg_seed          ( user_prpg_seed          ),
        .user_pattern_count_data ( user_pattern_count_data ),
        .lbist_state_i        ( lbist_state         ),
        .lbist_result_i       ( lbist_result        ),
        .lbist_done_i         ( lbist_done          ),
        .lbist_status_i       ( lbist_status        ),
        .lbist_recover_i      ( lbist_recover       ),
        .lbist_st_parity_ok_i ( lbist_st_parity_ok  ),
        .lbist_st_onehot_ok_i ( lbist_st_onehot_ok  ),
        .lbist_st_err_i       ( lbist_st_err        ),
        .otp_lbist_en_o       (                     ),
        .en_lbist_sel_o       ( en_lbist_sel        ),
        .fsm_lbist_en_o       ( fsm_lbist_en        ),
        .dadc_clk_sel_o       ( dadc_clk_sel        ),
        .dadc_clk_en_o        ( core_dadc_clk_en          ),
        .otp_factory_write_en_o ( core_otp_factory_write_en ),
        .lbist_status0_o      ( lbist_status0       ),
        .lbist_status1_o      ( lbist_status1       ),
        .lbist_st_err_clr_o   ( lbist_st_err_clr    ),
        .sadc_clk_i           ( sadc_clk            ),
        .sadc_clkn_i          ( sadc_clkn           ),
        .sadc_rst_n_i         ( sadc_rst_n          ),
        .dadc_clk_i           ( dadc_clk            ),
        .dadc_clkn_i          ( dadc_clkn           ),
        .dadc_rst_n_i         ( dadc_rst_n          ),
        .i_clk28m             ( sys_clk             ),
        .i_rst_n              ( core_rst_n          ),
        .i_mosi               ( i_mosi              ),
        .i_sck                ( spi_sck_clk         ),
        .spi_csn_clk_i        ( spi_csn_clk         ),
        .spi_frame_rst_n_i    ( spi_frame_rst_n     ),
        .spi_csn_idle_i       ( spi_csn_idle        ),
        .i_csn                ( i_csn               ),
        .o_miso               ( o_miso              ),
        .i_ih1_n              ( i_ih1_n             ),
        .i_ih2_n              ( i_ih2_n             ),
        .i_ih3_n              ( i_ih3_n             ),
        .i_il1                ( i_il1               ),
        .i_il2                ( i_il2               ),
        .i_il3                ( i_il3               ),
        .o_gh1                ( core_gh1                  ),
        .o_gh2                ( core_gh2                  ),
        .o_gh3                ( core_gh3                  ),
        .o_gl1                ( core_gl1                  ),
        .o_gl2                ( core_gl2                  ),
        .o_gl3                ( core_gl3                  ),
        .i_dadc_init_done     ( i_dadc_init_done    ),
        .i_dadc_conv_end      ( i_dadc_conv_end     ),
        .i_dadc_data_out1     ( i_dadc_data_out1    ),
        .i_dadc_data_out2     ( i_dadc_data_out2    ),
        .i_dadc_data_out3     ( i_dadc_data_out3    ),
        .o_dadc_en            ( core_dadc_en              ),
        .o_dadc_clk           ( o_dadc_clk          ),
        .o_dadc_en_conv       ( core_dadc_en_conv         ),
        .o_dadc_reset_n       ( core_dadc_reset_n         ),
        .o_dadc_sar_steps     ( o_dadc_sar_steps    ),
        .o_dadc_hsvds         ( o_dadc_hsvds        ),
        .o_dadc_sense_en      ( core_dadc_sense_en        ),
        .o_dadc_sel_vdhx      ( o_dadc_sel_vdhx     ),
        .o_dadc_comp_mode     ( o_dadc_comp_mode    ),
        .o_dadc_comp_vth1     ( o_dadc_comp_vth1    ),
        .o_dadc_comp_vth2     ( o_dadc_comp_vth2    ),
        .o_dadc_comp_vth3     ( o_dadc_comp_vth3    ),
        .o_bypass_adc_ana     ( core_bypass_adc_ana       ),
        .o_reg                ( o_reg               ),
        .i_reg                ( i_reg               ),
        .i_scan_mode          ( i_scan_mode         ),
        .i_scan_clk           ( i_scan_clk          ),
        .i_scan_rst_n         ( i_scan_rst_n        ),
        .i_scan_en            ( i_scan_en           ),
        .i_scan_fast          ( i_scan_fast         ),
        .i_scan_di0           ( i_scan_di0          ),
        .o_scan_do0           ( o_scan_do0          ),
        .i_factory_test_mode  ( i_factory_test_mode ),
        .o_scan_mode_out      ( core_scan_mode_out        ),
        .o_scan_fast_out      ( core_scan_fast_out        ),
        .o_en_iddq            ( core_en_iddq              ),
        .i_pll_bypass         ( i_pll_bypass        ),
        .o_pll_bypass         ( core_pll_bypass           ),
        .i_pll_reset_n        ( i_pll_reset_n       ),
        .i_ate_clk            ( i_ate_clk           )
    );

endmodule // dig_core
