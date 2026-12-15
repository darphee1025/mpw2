/*=====================================================================
Project    : JWQ79803
File       : monitor_top.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Physical and gate-path monitor integration
Description: Integrates direct, ADC-derived, DDP, OSF, SCD, input-pattern and
             output-pad monitoring. It emits independent 32-source action and
             96-bit register-detail vectors while keeping fast-off, sticky
             status and final fault action ownership outside this module.
=======================================================================*/
`timescale 1ns/10ps

module monitor_top #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk_i                ,// planned from cru: 28 MHz monitor/status clock
    input  logic                                 rst_n_i              ,// planned from rst_gen: active-low digital reset
    input  logic                                 normal_mode_i        ,// planned from operation_mode_ctrl: normal-operation level
    input  logic                                 self_test_mode_i     ,// planned from operation_mode_ctrl: self-test level
    input  logic                                 safe_state_i         ,// planned from operation_mode_ctrl: safe/error/off level
    input  logic [2:0]                           hb_enable_i          ,// planned from mode/registers: {HB3,HB2,HB1}

    input  logic [2:0]                           gh_cmd_i             ,// from gate_path: post-protection {GH3,GH2,GH1}
    input  logic [2:0]                           gl_cmd_i             ,// from gate_path: post-protection {GL3,GL2,GL1}
    input  logic [2:0]                           hs_req_i             ,// from gate_path: decoded {HS3,HS2,HS1} request
    input  logic [2:0]                           ls_req_i             ,// from gate_path: decoded {LS3,LS2,LS1} request
    input  logic [5:0]                           input_pattern_event_i,// from gate_path: {IH1,IH2,IH3,IL1,IL2,IL3} events
    input  logic [2:0]                           ddp_gh_obs_i         ,// planned from digital driver boundary: independent GH observation
    input  logic [2:0]                           ddp_gl_obs_i         ,// planned from digital driver boundary: independent GL observation
    input  logic [2:0]                           hsdrv_erfb_i         ,// from dig_core i_hsdrv_erfb: {HS3,HS2,HS1}
    input  logic [2:0]                           lsdrv_erfb_i         ,// from dig_core i_lsdrv_erfb: {LS3,LS2,LS1}

    input  logic                                 cb_ov_i              ,// from dig_core i_cb_ov: asynchronous CB overvoltage
    input  logic                                 ch2_cl2_ov_i         ,// from dig_core i_ch2_cl2_ov: asynchronous CP2 overvoltage
    input  logic [2:0]                           bh_sh_ov_i           ,// from dig_core i_bh_sh_ov: {BS3,BS2,BS1}
    input  logic [2:0]                           bh_sh_uv_i           ,// from dig_core i_bh_sh_uv: {BS3,BS2,BS1}
    input  logic                                 vs_old_i             ,// from dig_core i_vs_old: asynchronous VS overload
    input  logic                                 cp1_old_i            ,// from dig_core i_cp1_old: asynchronous CP1 overload
    input  logic                                 cp2_old_i            ,// from dig_core i_cp2_old: asynchronous CP2 overload
    input  logic                                 ot_sd_i              ,// from dig_core i_ot_sd: asynchronous thermal shutdown
    input  logic                                 ot_w_i               ,// from dig_core i_ot_w: asynchronous thermal warning
    input  logic                                 uv_vcc_rom_i         ,// from dig_core i_err_uv_vcc_rom: ROM UV
    input  logic                                 uv_reg5_i            ,// from dig_core i_err_uv_reg5: internal regulator UV
    input  logic                                 uv_reg6_i            ,// from dig_core i_err_uv_reg6: internal regulator UV
    input  logic                                 ov_reg6_i            ,// from dig_core i_err_ov_reg6: internal regulator OV
    input  logic                                 uv_reg4_i            ,// from dig_core i_err_uv_reg4: internal regulator UV
    input  logic                                 ov_reg1_i            ,// from dig_core i_err_ov_reg1: internal regulator OV
    input  logic [2:0]                           csa_oc_i             ,// from dig_core: {OC3,OC2,OC1} direct comparator levels

    input  logic                                 adc_vs_uv_i          ,// planned from adc_subsystem: confirmed VS UV level
    input  logic                                 adc_vs_ov_i          ,// planned from adc_subsystem: confirmed VS OV level
    input  logic                                 adc_vdhp_uv_i        ,// planned from adc_subsystem: confirmed VDHP UV level
    input  logic                                 adc_vdhp_ov_i        ,// planned from adc_subsystem: confirmed VDHP OV level
    input  logic                                 adc_vdhp_ld_i        ,// planned from adc_subsystem: confirmed VDHP load-dump level
    input  logic                                 adc_vcc_uv_i         ,// planned from adc_subsystem: confirmed VCC UV level
    input  logic                                 adc_vcc_ov_i         ,// planned from adc_subsystem: confirmed VCC OV level
    input  logic                                 adc_cb_uv_i          ,// planned from adc_subsystem: confirmed CB UV level
    input  logic [5:0]                           scd_cmp_i            ,// planned from adc_subsystem: {HS1,HS2,HS3,LS1,LS2,LS3}
    input  logic [5:0]                           scd_valid_i          ,// planned from adc_subsystem: per-FET comparison valid
    input  logic [4:0]                           output_fb_i          ,// from dig_core: {PFB3,PFB2,PFB1,MISO,ERR}

    input  logic [1:0]                           f_uv_bs_i            ,// from registers 0x0f[7:6] f_uv_bs
    input  logic [1:0]                           f_uv_cb_i            ,// from registers 0x0f[5:4] f_uv_cb
    input  logic [1:0]                           f_uv_vdh_i           ,// from registers 0x0f[3:2] f_uv_vdh
    input  logic [1:0]                           f_uv_vs_i            ,// from registers 0x0f[1:0] f_uv_vs
    input  logic [1:0]                           f_uv_vcc_i           ,// from registers 0x10[7:6] f_uv_vcc
    input  logic [1:0]                           f_ov_vcc_i           ,// from registers 0x10[5:4] f_ov_vcc
    input  logic [1:0]                           f_ov_vdh_i           ,// from registers 0x10[3:2] f_ov_vdh
    input  logic [1:0]                           f_ov_vs_i            ,// from registers 0x10[1:0] f_ov_vs
    input  logic                                 f_ot_sd_i            ,// from registers 0x11[7] f_ot_sd
    input  logic [1:0]                           f_ot_w_i             ,// from registers 0x11[6:5] f_ot_w
    input  logic [2:0]                           f_bl_scd_i           ,// planned from registers 0x11[4:2] f_bl_scd
    input  logic [1:0]                           f_fi_scd_i           ,// planned from registers 0x11[1:0] f_fi_scd
    input  logic [47:0]                          scd_threshold_i      ,// planned from registers 0x25-0x2a in Err_scd order
    input  logic                                 st_scd_hs_i          ,// planned from registers 0x35[6] st_scd_hs
    input  logic                                 st_scd_ls_i          ,// planned from registers 0x35[5] st_scd_ls

    output logic [31:0]                          fault_live_o         ,// to fault_manager: normalized action live levels
    output logic [31:0]                          fault_event_o        ,// to fault_manager: normalized one-clock events
    output logic [95:0]                          detail_live_o        ,// to fault_status_map: {0x4d,...,0x42} live levels
    output logic [95:0]                          detail_event_o       ,// to fault_status_map: {0x4d,...,0x42} set events
    output logic [5:0]                           scd_live_o           ,// to fault_subsystem: {LS3,LS2,LS1,HS3,HS2,HS1}
    output logic [5:0]                           scd_event_o          ,// to fault_subsystem: same order, one-clock events
    output logic                                 vdh_ov_live_o        ,// to fault_subsystem: confirmed VDHP OV level
    output logic                                 vdh_ov_event_o       ,// to fault_subsystem: one-clock VDHP OV event
    output logic [103:0]                         status_hw_clear_o    ,// to fault_status_clear: source-specific clear pulses
    output logic                                 fast_shutdown_all_o  ,// to fault_manager: raw asynchronous global fast-off
    output logic [2:0]                           fast_shutdown_hb_o   ,// to fault_manager: {HB3,HB2,HB1} fast-off
    output logic [2:0]                           fast_shutdown_hs_o   ,// to fault_manager: {HS3,HS2,HS1} fast-off
    output logic [2:0]                           fast_shutdown_ls_o   ,// to fault_manager: {LS3,LS2,LS1} fast-off
    output logic [4:0]                           output_disable_req_o ,// to fault_manager/output controls: pad-disable levels
    output logic [15:0]                          self_test_result_o   ,// planned to self_test_ctrl: SCD test observation
    output logic                                 self_test_done_o      // planned to self_test_ctrl: one-clock completion event
);

    import monitor_map_pkg::*;

    localparam integer DIR_CB_OV      = 0 ;
    localparam integer DIR_CH2_OV     = 1 ;
    localparam integer DIR_BS_OV1     = 2 ;
    localparam integer DIR_BS_OV2     = 3 ;
    localparam integer DIR_BS_OV3     = 4 ;
    localparam integer DIR_BS_UV1     = 5 ;
    localparam integer DIR_BS_UV2     = 6 ;
    localparam integer DIR_BS_UV3     = 7 ;
    localparam integer DIR_VS_OLD     = 8 ;
    localparam integer DIR_CP1_OLD    = 9 ;
    localparam integer DIR_CP2_OLD    = 10;
    localparam integer DIR_OT_SD      = 11;
    localparam integer DIR_OT_W       = 12;
    localparam integer DIR_UV_VCC_ROM = 13;
    localparam integer DIR_UV_REG5    = 14;
    localparam integer DIR_UV_REG6    = 15;
    localparam integer DIR_OV_REG6    = 16;
    localparam integer DIR_UV_REG4    = 17;
    localparam integer DIR_OV_REG1    = 18;
    localparam integer DIR_OC1        = 19;
    localparam integer DIR_OC2        = 20;
    localparam integer DIR_OC3        = 21;

    localparam integer ADC_VS_UV   = 0;
    localparam integer ADC_VS_OV   = 1;
    localparam integer ADC_VDHP_UV = 2;
    localparam integer ADC_VDHP_OV = 3;
    localparam integer ADC_VDHP_LD = 4;
    localparam integer ADC_VCC_UV  = 5;
    localparam integer ADC_VCC_OV  = 6;
    localparam integer ADC_CB_UV   = 7;

    logic [       21:0] direct_fault        ;
    logic [       21:0] direct_live         ;
    logic [       21:0] direct_event        ;
    logic [        7:0] adc_fault           ;
    logic [        7:0] adc_live            ;
    logic [        7:0] adc_event           ;
    logic [(22*16)-1:0] direct_filter_cycles;
    logic [ (8*16)-1:0] adc_filter_cycles   ;
    logic [       15:0] f_uv_bs_cycles      ;
    logic [       15:0] f_uv_cb_cycles      ;
    logic [       15:0] f_uv_vdh_cycles     ;
    logic [       15:0] f_uv_vs_cycles      ;
    logic [       15:0] f_uv_vcc_cycles     ;
    logic [       15:0] f_ov_vcc_cycles     ;
    logic [       15:0] f_ov_vdh_cycles     ;
    logic [       15:0] f_ov_vs_cycles      ;
    logic [       15:0] f_ot_sd_cycles      ;
    logic [       15:0] f_ot_w_cycles       ;
    logic               ddp_live            ;
    logic               ddp_event           ;
    logic [        2:0] osf_hs_live         ;
    logic [        2:0] osf_ls_live         ;
    logic [        2:0] osf_hs_event        ;
    logic [        2:0] osf_ls_event        ;
    logic [        5:0] scd_fet_on          ;
    logic [        5:0] scd_live            ;
    logic [        5:0] scd_event           ;
    logic [        4:0] output_live         ;
    logic [        4:0] output_event        ;
    logic [        4:0] output_disable      ;
    logic               gate_monitor_en     ;
    logic               scd_monitor_en      ;
    logic               scd_test_active     ;

    function logic [15:0] decode_10_25_50_100_us(input logic [1:0] cfg_i);
        begin
            case (cfg_i)
                2'b00:   decode_10_25_50_100_us = 16'd280;
                2'b01:   decode_10_25_50_100_us = 16'd700;
                2'b10:   decode_10_25_50_100_us = 16'd1400;
                2'b11:   decode_10_25_50_100_us = 16'd2800;
                default: decode_10_25_50_100_us = 16'd2800;
            endcase
        end
    endfunction

    function logic [15:0] decode_uv_bs_cycles(input logic [1:0] cfg_i);
        begin
            case (cfg_i)
                2'b00:   decode_uv_bs_cycles = 16'd28;
                2'b01:   decode_uv_bs_cycles = 16'd84;
                2'b10:   decode_uv_bs_cycles = 16'd140;
                2'b11:   decode_uv_bs_cycles = 16'd280;
                default: decode_uv_bs_cycles = 16'd280;
            endcase
        end
    endfunction

    function logic [15:0] decode_ot_sd_cycles(input logic cfg_i);
        begin
            if (cfg_i) begin
                decode_ot_sd_cycles = 16'd1400;
            end else begin
                decode_ot_sd_cycles = 16'd280;
            end
        end
    endfunction

    function logic [15:0] decode_ot_w_cycles(input logic [1:0] cfg_i);
        begin
            case (cfg_i)
                2'b00:   decode_ot_w_cycles = 16'd280;
                2'b01:   decode_ot_w_cycles = 16'd1400;
                2'b10:   decode_ot_w_cycles = 16'd2800;
                2'b11:   decode_ot_w_cycles = 16'd14000;
                default: decode_ot_w_cycles = 16'd14000;
            endcase
        end
    endfunction

    assign gate_monitor_en = normal_mode_i & ~safe_state_i                 ;
    assign scd_test_active = self_test_mode_i & (st_scd_hs_i | st_scd_ls_i);
    assign scd_monitor_en  = gate_monitor_en | scd_test_active             ;

    assign f_uv_bs_cycles  = decode_uv_bs_cycles(f_uv_bs_i)    ;
    assign f_uv_cb_cycles  = decode_10_25_50_100_us(f_uv_cb_i) ;
    assign f_uv_vdh_cycles = decode_10_25_50_100_us(f_uv_vdh_i);
    assign f_uv_vs_cycles  = decode_10_25_50_100_us(f_uv_vs_i) ;
    assign f_uv_vcc_cycles = decode_10_25_50_100_us(f_uv_vcc_i);
    assign f_ov_vcc_cycles = decode_10_25_50_100_us(f_ov_vcc_i);
    assign f_ov_vdh_cycles = decode_10_25_50_100_us(f_ov_vdh_i);
    assign f_ov_vs_cycles  = decode_10_25_50_100_us(f_ov_vs_i) ;
    assign f_ot_sd_cycles  = decode_ot_sd_cycles(f_ot_sd_i)    ;
    assign f_ot_w_cycles   = decode_ot_w_cycles(f_ot_w_i)      ;

    // Direct vector uses explicit named indexes so physical origin remains auditable.
    always @(*) begin
        direct_fault                 = '0;
        direct_fault[DIR_CB_OV]      = cb_ov_i;
        direct_fault[DIR_CH2_OV]     = ch2_cl2_ov_i;
        direct_fault[DIR_BS_OV1]     = bh_sh_ov_i[0];
        direct_fault[DIR_BS_OV2]     = bh_sh_ov_i[1];
        direct_fault[DIR_BS_OV3]     = bh_sh_ov_i[2];
        direct_fault[DIR_BS_UV1]     = bh_sh_uv_i[0];
        direct_fault[DIR_BS_UV2]     = bh_sh_uv_i[1];
        direct_fault[DIR_BS_UV3]     = bh_sh_uv_i[2];
        direct_fault[DIR_VS_OLD]     = vs_old_i;
        direct_fault[DIR_CP1_OLD]    = cp1_old_i;
        direct_fault[DIR_CP2_OLD]    = cp2_old_i;
        direct_fault[DIR_OT_SD]      = ot_sd_i;
        direct_fault[DIR_OT_W]       = ot_w_i;
        direct_fault[DIR_UV_VCC_ROM] = uv_vcc_rom_i;
        direct_fault[DIR_UV_REG5]    = uv_reg5_i;
        direct_fault[DIR_UV_REG6]    = uv_reg6_i;
        direct_fault[DIR_OV_REG6]    = ov_reg6_i;
        direct_fault[DIR_UV_REG4]    = uv_reg4_i;
        direct_fault[DIR_OV_REG1]    = ov_reg1_i;
        direct_fault[DIR_OC1]        = csa_oc_i[0];
        direct_fault[DIR_OC2]        = csa_oc_i[1];
        direct_fault[DIR_OC3]        = csa_oc_i[2];
    end

    assign adc_fault = {adc_cb_uv_i, adc_vcc_ov_i, adc_vcc_uv_i, adc_vdhp_ld_i, adc_vdhp_ov_i, adc_vdhp_uv_i, adc_vs_ov_i, adc_vs_uv_i};

    // Most direct sources are immediate after CDC; spec-defined Ft fields
    // override only their named sources.
    always @(*) begin
        direct_filter_cycles                      = {22{16'd1}};
        direct_filter_cycles[(DIR_BS_UV1*16)+:16] = f_uv_bs_cycles;
        direct_filter_cycles[(DIR_BS_UV2*16)+:16] = f_uv_bs_cycles;
        direct_filter_cycles[(DIR_BS_UV3*16)+:16] = f_uv_bs_cycles;
        direct_filter_cycles[(DIR_OT_SD*16)+:16]  = f_ot_sd_cycles;
        direct_filter_cycles[(DIR_OT_W*16)+:16]   = f_ot_w_cycles;
    end

    // ADC-derived supply faults consume the Ft_1/Ft_2 timing fields after
    // threshold comparison and before action/status mapping.
    always @(*) begin
        adc_filter_cycles                       = {8{16'd1}};
        adc_filter_cycles[(ADC_VS_UV*16)+:16]   = f_uv_vs_cycles;
        adc_filter_cycles[(ADC_VS_OV*16)+:16]   = f_ov_vs_cycles;
        adc_filter_cycles[(ADC_VDHP_UV*16)+:16] = f_uv_vdh_cycles;
        adc_filter_cycles[(ADC_VDHP_OV*16)+:16] = f_ov_vdh_cycles;
        adc_filter_cycles[(ADC_VDHP_LD*16)+:16] = f_ov_vdh_cycles;
        adc_filter_cycles[(ADC_VCC_UV*16)+:16]  = f_uv_vcc_cycles;
        adc_filter_cycles[(ADC_VCC_OV*16)+:16]  = f_ov_vcc_cycles;
        adc_filter_cycles[(ADC_CB_UV*16)+:16]   = f_uv_cb_cycles;
    end

    // Err_scd order is intentionally unlike the internal phase-vector order.
    assign scd_fet_on = {hs_req_i[0], hs_req_i[1], hs_req_i[2], ls_req_i[0], ls_req_i[1], ls_req_i[2]};

    direct_fault_monitor #(
        .UDLY             ( UDLY ),
        .DIRECT_FAULT_NUM ( 22   ),
        .ADC_FAULT_NUM    ( 8    )
    ) u_direct_fault_monitor (
        .clk_i                  ( clk_i                ),
        .rst_n_i                ( rst_n_i              ),
        .direct_fault_i         ( direct_fault         ),
        .adc_fault_i            ( adc_fault            ),
        .direct_filter_cycles_i ( direct_filter_cycles ),
        .adc_filter_cycles_i    ( adc_filter_cycles    ),
        .direct_live_o          ( direct_live          ),
        .direct_event_o         ( direct_event         ),
        .adc_live_o             ( adc_live             ),
        .adc_event_o            ( adc_event            )
    );

    ddp_monitor #(
        .UDLY          ( UDLY   ),
        .FILTER_CYCLES ( 16'd14 )
    ) u_ddp_monitor (
        .clk_i         ( clk_i           ),
        .rst_n_i       ( rst_n_i         ),
        .enable_i      ( gate_monitor_en ),
        .gh_cmd_i      ( gh_cmd_i        ),
        .gl_cmd_i      ( gl_cmd_i        ),
        .gh_obs_i      ( ddp_gh_obs_i    ),
        .gl_obs_i      ( ddp_gl_obs_i    ),
        .fault_live_o  ( ddp_live        ),
        .fault_event_o ( ddp_event       )
    );

    osf_monitor #(
        .UDLY          ( UDLY   ),
        .BLANK_CYCLES  ( 16'd70 ),
        .FILTER_CYCLES ( 16'd84 )
    ) u_osf_monitor (
        .clk_i            ( clk_i           ),
        .rst_n_i          ( rst_n_i         ),
        .enable_i         ( gate_monitor_en ),
        .hb_enable_i      ( hb_enable_i     ),
        .gh_cmd_i         ( gh_cmd_i        ),
        .gl_cmd_i         ( gl_cmd_i        ),
        .hs_error_i       ( hsdrv_erfb_i    ),
        .ls_error_i       ( lsdrv_erfb_i    ),
        .hs_fault_live_o  ( osf_hs_live     ),
        .ls_fault_live_o  ( osf_ls_live     ),
        .hs_fault_event_o ( osf_hs_event    ),
        .ls_fault_event_o ( osf_ls_event    )
    );

    scd_monitor #(
        .UDLY ( UDLY )
    ) u_scd_monitor (
        .clk_i           ( clk_i           ),
        .rst_n_i         ( rst_n_i         ),
        .enable_i        ( scd_monitor_en  ),
        .fet_on_i        ( scd_fet_on      ),
        .compare_i       ( scd_cmp_i       ),
        .compare_valid_i ( scd_valid_i     ),
        .blank_cfg_i     ( f_bl_scd_i      ),
        .filter_cfg_i    ( f_fi_scd_i      ),
        .threshold_i     ( scd_threshold_i ),
        .fault_live_o    ( scd_live        ),
        .fault_event_o   ( scd_event       )
    );

    output_overload_monitor #(
        .UDLY ( UDLY )
    ) u_output_overload_monitor (
        .clk_i         ( clk_i          ),
        .rst_n_i       ( rst_n_i        ),
        .feedback_i    ( output_fb_i    ),
        .fault_live_o  ( output_live    ),
        .fault_event_o ( output_event   ),
        .disable_req_o ( output_disable )
    );

    // Maps detailed monitor results into the independent 32-source action space.
    always @(*) begin
        fault_live_o                        = '0;
        fault_event_o                       = '0;

        fault_live_o[ACTION_VS_UV]          = adc_live[ADC_VS_UV];
        fault_event_o[ACTION_VS_UV]         = adc_event[ADC_VS_UV];
        fault_live_o[ACTION_VS_OV]          = adc_live[ADC_VS_OV];
        fault_event_o[ACTION_VS_OV]         = adc_event[ADC_VS_OV];
        fault_live_o[ACTION_VDHP_UV]        = adc_live[ADC_VDHP_UV];
        fault_event_o[ACTION_VDHP_UV]       = adc_event[ADC_VDHP_UV];
        fault_live_o[ACTION_VDHP_OV]        = adc_live[ADC_VDHP_OV] | adc_live[ADC_VDHP_LD];
        fault_event_o[ACTION_VDHP_OV]       = adc_event[ADC_VDHP_OV] | adc_event[ADC_VDHP_LD];
        fault_live_o[ACTION_VCC_UV]         = adc_live[ADC_VCC_UV] | direct_live[DIR_UV_VCC_ROM];
        fault_event_o[ACTION_VCC_UV]        = adc_event[ADC_VCC_UV] | direct_event[DIR_UV_VCC_ROM];
        fault_live_o[ACTION_VCC_OV]         = adc_live[ADC_VCC_OV];
        fault_event_o[ACTION_VCC_OV]        = adc_event[ADC_VCC_OV];
        fault_live_o[ACTION_CB_UV]          = adc_live[ADC_CB_UV];
        fault_event_o[ACTION_CB_UV]         = adc_event[ADC_CB_UV];
        fault_live_o[ACTION_CB_OV]          = direct_live[DIR_CB_OV];
        fault_event_o[ACTION_CB_OV]         = direct_event[DIR_CB_OV];
        fault_live_o[ACTION_CP]             = direct_live[DIR_CH2_OV] | direct_live[DIR_VS_OLD] | direct_live[DIR_CP1_OLD] | direct_live[DIR_CP2_OLD];
        fault_event_o[ACTION_CP]            = direct_event[DIR_CH2_OV] | direct_event[DIR_VS_OLD] | direct_event[DIR_CP1_OLD] | direct_event[DIR_CP2_OLD];
        fault_live_o[ACTION_OT_WARNING]     = direct_live[DIR_OT_W];
        fault_event_o[ACTION_OT_WARNING]    = direct_event[DIR_OT_W];
        fault_live_o[ACTION_OT_SHUTDOWN]    = direct_live[DIR_OT_SD];
        fault_event_o[ACTION_OT_SHUTDOWN]   = direct_event[DIR_OT_SD];

        fault_live_o[ACTION_SCD_HB1]        = (scd_live[5] | scd_live[2]) & normal_mode_i;
        fault_event_o[ACTION_SCD_HB1]       = (scd_event[5] | scd_event[2]) & normal_mode_i;
        fault_live_o[ACTION_SCD_HB2]        = (scd_live[4] | scd_live[1]) & normal_mode_i;
        fault_event_o[ACTION_SCD_HB2]       = (scd_event[4] | scd_event[1]) & normal_mode_i;
        fault_live_o[ACTION_SCD_HB3]        = (scd_live[3] | scd_live[0]) & normal_mode_i;
        fault_event_o[ACTION_SCD_HB3]       = (scd_event[3] | scd_event[0]) & normal_mode_i;
        fault_live_o[ACTION_OSF_HB1]        = osf_hs_live[0] | osf_ls_live[0];
        fault_event_o[ACTION_OSF_HB1]       = osf_hs_event[0] | osf_ls_event[0];
        fault_live_o[ACTION_OSF_HB2]        = osf_hs_live[1] | osf_ls_live[1];
        fault_event_o[ACTION_OSF_HB2]       = osf_hs_event[1] | osf_ls_event[1];
        fault_live_o[ACTION_OSF_HB3]        = osf_hs_live[2] | osf_ls_live[2];
        fault_event_o[ACTION_OSF_HB3]       = osf_hs_event[2] | osf_ls_event[2];
        fault_live_o[ACTION_DDP]            = ddp_live;
        fault_event_o[ACTION_DDP]           = ddp_event;
        fault_event_o[ACTION_INPUT_PATTERN] = |input_pattern_event_i;
        fault_live_o[ACTION_OUTPUT_PIN]     = |output_live;
        fault_event_o[ACTION_OUTPUT_PIN]    = |output_event;
        fault_live_o[ACTION_CSA_OC1]        = direct_live[DIR_OC1];
        fault_event_o[ACTION_CSA_OC1]       = direct_event[DIR_OC1];
        fault_live_o[ACTION_CSA_OC2]        = direct_live[DIR_OC2];
        fault_event_o[ACTION_CSA_OC2]       = direct_event[DIR_OC2];
        fault_live_o[ACTION_CSA_OC3]        = direct_live[DIR_OC3];
        fault_event_o[ACTION_CSA_OC3]       = direct_event[DIR_OC3];
        fault_live_o[ACTION_INTERNAL]       = |direct_live[DIR_OV_REG1:DIR_UV_REG5];
        fault_event_o[ACTION_INTERNAL]      = |direct_event[DIR_OV_REG1:DIR_UV_REG5];
    end

    // Maps only physical monitor details; other functional owners fill their fields later.
    always @(*) begin
        detail_live_o                                     = '0;
        detail_event_o                                    = '0;

        detail_live_o[STATUS_OT_WARNING]                  = direct_live[DIR_OT_W];
        detail_event_o[STATUS_OT_WARNING]                 = direct_event[DIR_OT_W];
        detail_live_o[STATUS_UV_CB]                       = adc_live[ADC_CB_UV];
        detail_event_o[STATUS_UV_CB]                      = adc_event[ADC_CB_UV];
        detail_live_o[STATUS_UV_REG5]                     = direct_live[DIR_UV_REG5];
        detail_event_o[STATUS_UV_REG5]                    = direct_event[DIR_UV_REG5];
        detail_live_o[STATUS_UV_REG6]                     = direct_live[DIR_UV_REG6];
        detail_event_o[STATUS_UV_REG6]                    = direct_event[DIR_UV_REG6];
        detail_live_o[STATUS_OV_REG6]                     = direct_live[DIR_OV_REG6];
        detail_event_o[STATUS_OV_REG6]                    = direct_event[DIR_OV_REG6];
        detail_live_o[STATUS_UV_REG4]                     = direct_live[DIR_UV_REG4];
        detail_event_o[STATUS_UV_REG4]                    = direct_event[DIR_UV_REG4];
        detail_live_o[STATUS_UV_VCC_ROM]                  = direct_live[DIR_UV_VCC_ROM];
        detail_event_o[STATUS_UV_VCC_ROM]                 = direct_event[DIR_UV_VCC_ROM];
        detail_live_o[STATUS_OV_REG1]                     = direct_live[DIR_OV_REG1];
        detail_event_o[STATUS_OV_REG1]                    = direct_event[DIR_OV_REG1];

        detail_live_o[STATUS_OV_BS1]                      = direct_live[DIR_BS_OV1];
        detail_event_o[STATUS_OV_BS1]                     = direct_event[DIR_BS_OV1];
        detail_live_o[STATUS_OV_BS2]                      = direct_live[DIR_BS_OV2];
        detail_event_o[STATUS_OV_BS2]                     = direct_event[DIR_BS_OV2];
        detail_live_o[STATUS_OV_BS3]                      = direct_live[DIR_BS_OV3];
        detail_event_o[STATUS_OV_BS3]                     = direct_event[DIR_BS_OV3];
        detail_live_o[STATUS_CP1]                         = direct_live[DIR_CP1_OLD];
        detail_event_o[STATUS_CP1]                        = direct_event[DIR_CP1_OLD];
        detail_live_o[STATUS_CP2]                         = direct_live[DIR_CP2_OLD] | direct_live[DIR_CH2_OV];
        detail_event_o[STATUS_CP2]                        = direct_event[DIR_CP2_OLD] | direct_event[DIR_CH2_OV];
        detail_live_o[STATUS_UV_BS1]                      = direct_live[DIR_BS_UV1];
        detail_event_o[STATUS_UV_BS1]                     = direct_event[DIR_BS_UV1];
        detail_live_o[STATUS_UV_BS2]                      = direct_live[DIR_BS_UV2];
        detail_event_o[STATUS_UV_BS2]                     = direct_event[DIR_BS_UV2];
        detail_live_o[STATUS_UV_BS3]                      = direct_live[DIR_BS_UV3];
        detail_event_o[STATUS_UV_BS3]                     = direct_event[DIR_BS_UV3];

        detail_live_o[STATUS_OV_LD_VDH]                   = adc_live[ADC_VDHP_LD];
        detail_event_o[STATUS_OV_LD_VDH]                  = adc_event[ADC_VDHP_LD];
        detail_live_o[STATUS_OV_VCC]                      = adc_live[ADC_VCC_OV];
        detail_event_o[STATUS_OV_VCC]                     = adc_event[ADC_VCC_OV];
        detail_live_o[STATUS_UV_VCC]                      = adc_live[ADC_VCC_UV];
        detail_event_o[STATUS_UV_VCC]                     = adc_event[ADC_VCC_UV];
        detail_live_o[STATUS_UV_VS]                       = adc_live[ADC_VS_UV];
        detail_event_o[STATUS_UV_VS]                      = adc_event[ADC_VS_UV];
        detail_live_o[STATUS_OV_VS]                       = adc_live[ADC_VS_OV];
        detail_event_o[STATUS_OV_VS]                      = adc_event[ADC_VS_OV];
        detail_live_o[STATUS_UV_VDH]                      = adc_live[ADC_VDHP_UV];
        detail_event_o[STATUS_UV_VDH]                     = adc_event[ADC_VDHP_UV];
        detail_live_o[STATUS_OV_VDH]                      = adc_live[ADC_VDHP_OV];
        detail_event_o[STATUS_OV_VDH]                     = adc_event[ADC_VDHP_OV];

        detail_live_o[STATUS_SD_OT]                       = direct_live[DIR_OT_SD];
        detail_event_o[STATUS_SD_OT]                      = direct_event[DIR_OT_SD];
        detail_live_o[STATUS_SD_OV_VS]                    = adc_live[ADC_VS_OV];
        detail_event_o[STATUS_SD_OV_VS]                   = adc_event[ADC_VS_OV];
        detail_live_o[STATUS_SD_OV_VDH]                   = adc_live[ADC_VDHP_OV] | adc_live[ADC_VDHP_LD];
        detail_event_o[STATUS_SD_OV_VDH]                  = adc_event[ADC_VDHP_OV] | adc_event[ADC_VDHP_LD];
        detail_live_o[STATUS_SD_UV_CB]                    = adc_live[ADC_CB_UV];
        detail_event_o[STATUS_SD_UV_CB]                   = adc_event[ADC_CB_UV];
        detail_live_o[STATUS_SD_OV_CP]                    = direct_live[DIR_CB_OV] | direct_live[DIR_CH2_OV];
        detail_event_o[STATUS_SD_OV_CP]                   = direct_event[DIR_CB_OV] | direct_event[DIR_CH2_OV];
        detail_live_o[STATUS_SD_CP1]                      = direct_live[DIR_VS_OLD] | direct_live[DIR_CP1_OLD];
        detail_event_o[STATUS_SD_CP1]                     = direct_event[DIR_VS_OLD] | direct_event[DIR_CP1_OLD];
        detail_live_o[STATUS_SD_DDP]                      = ddp_live;
        detail_event_o[STATUS_SD_DDP]                     = ddp_event;

        detail_live_o[STATUS_SCD_HS1]                     = scd_live[5] & normal_mode_i;
        detail_event_o[STATUS_SCD_HS1]                    = scd_event[5] & normal_mode_i;
        detail_live_o[STATUS_SCD_HS2]                     = scd_live[4] & normal_mode_i;
        detail_event_o[STATUS_SCD_HS2]                    = scd_event[4] & normal_mode_i;
        detail_live_o[STATUS_SCD_HS3]                     = scd_live[3] & normal_mode_i;
        detail_event_o[STATUS_SCD_HS3]                    = scd_event[3] & normal_mode_i;
        detail_live_o[STATUS_SCD_LS1]                     = scd_live[2] & normal_mode_i;
        detail_event_o[STATUS_SCD_LS1]                    = scd_event[2] & normal_mode_i;
        detail_live_o[STATUS_SCD_LS2]                     = scd_live[1] & normal_mode_i;
        detail_event_o[STATUS_SCD_LS2]                    = scd_event[1] & normal_mode_i;
        detail_live_o[STATUS_SCD_LS3]                     = scd_live[0] & normal_mode_i;
        detail_event_o[STATUS_SCD_LS3]                    = scd_event[0] & normal_mode_i;

        detail_event_o[STATUS_IND_HS1]                    = input_pattern_event_i[5];
        detail_event_o[STATUS_IND_HS2]                    = input_pattern_event_i[4];
        detail_event_o[STATUS_IND_HS3]                    = input_pattern_event_i[3];
        detail_event_o[STATUS_IND_LS1]                    = input_pattern_event_i[2];
        detail_event_o[STATUS_IND_LS2]                    = input_pattern_event_i[1];
        detail_event_o[STATUS_IND_LS3]                    = input_pattern_event_i[0];

        detail_live_o[STATUS_OSF_HS3]                     = osf_hs_live[2];
        detail_event_o[STATUS_OSF_HS3]                    = osf_hs_event[2];
        detail_live_o[STATUS_OSF_HS2]                     = osf_hs_live[1];
        detail_event_o[STATUS_OSF_HS2]                    = osf_hs_event[1];
        detail_live_o[STATUS_OSF_HS1]                     = osf_hs_live[0];
        detail_event_o[STATUS_OSF_HS1]                    = osf_hs_event[0];
        detail_live_o[STATUS_OSF_LS3]                     = osf_ls_live[2];
        detail_event_o[STATUS_OSF_LS3]                    = osf_ls_event[2];
        detail_live_o[STATUS_OSF_LS2]                     = osf_ls_live[1];
        detail_event_o[STATUS_OSF_LS2]                    = osf_ls_event[1];
        detail_live_o[STATUS_OSF_LS1]                     = osf_ls_live[0];
        detail_event_o[STATUS_OSF_LS1]                    = osf_ls_event[0];

        detail_live_o[STATUS_OC_OP1]                      = direct_live[DIR_OC1];
        detail_event_o[STATUS_OC_OP1]                     = direct_event[DIR_OC1];
        detail_live_o[STATUS_OC_OP2]                      = direct_live[DIR_OC2];
        detail_event_o[STATUS_OC_OP2]                     = direct_event[DIR_OC2];
        detail_live_o[STATUS_OC_OP3]                      = direct_live[DIR_OC3];
        detail_event_o[STATUS_OC_OP3]                     = direct_event[DIR_OC3];
        detail_live_o[STATUS_OUTP_PFB3:STATUS_OUTP_ERRN]  = output_live;
        detail_event_o[STATUS_OUTP_PFB3:STATUS_OUTP_ERRN] = output_event;
    end

    // Only faults with fixed immediate safety requirements enter this raw OR tree.
    assign fast_shutdown_all_o  = ot_sd_i | cb_ov_i | vs_old_i | cp1_old_i;
    assign fast_shutdown_hb_o   = '0                                      ;
    assign fast_shutdown_hs_o   = '0                                      ;
    assign fast_shutdown_ls_o   = '0                                      ;
    assign output_disable_req_o = output_disable                          ;
    assign status_hw_clear_o    = '0                                      ;

    // fault_subsystem special-action order differs from Err_scd software order.
    assign scd_live_o     = {scd_live[0], scd_live[1], scd_live[2], scd_live[3], scd_live[4], scd_live[5]}      ;
    assign scd_event_o    = {scd_event[0], scd_event[1], scd_event[2], scd_event[3], scd_event[4], scd_event[5]};
    assign vdh_ov_live_o  = adc_live[ADC_VDHP_OV]                                                               ;
    assign vdh_ov_event_o = adc_event[ADC_VDHP_OV]                                                              ;

    // SCD self-test observes the same six physical channels without setting runtime status.
    assign self_test_result_o = {4'b0000, scd_live, scd_event};
    assign self_test_done_o   = self_test_mode_i & |scd_event ;

endmodule
