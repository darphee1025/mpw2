/*=====================================================================
Project    : JWQ79803
File       : adc_subsystem.sv
Author     : dfxiao
Date       : 2026-07-17 22:32:21
Function   : ADC subsystem integration
Description: Integrates the single-ended and high-voltage ADC control paths,
             register controls, analog interfaces, and diagnostic outputs.
=======================================================================*/
`timescale 1ns/10ps

module adc_subsystem #(
    parameter integer UDLY = 1
) (
    // SADC clock, reset, analog interface, and register controls
    input  logic                                 sys_clk             ,
    input  logic                                 sys_rst_n           ,
    input  logic                                 sadc_clk            ,// from clock control: SADC clock
    input  logic                                 sadc_clkn           ,//
    input  logic                                 sadc_rst_n          ,// from reset control: active-low SADC reset
    input  logic                                 i_inh_n             ,// from analog/digital interface: active-low inhibit
    input  logic                                 i_sadc_init_done    ,// from analog/digital interface: SADC initialization done
    input  logic [7:0]                           i_sadc_data_out     ,// from analog/digital interface: SADC conversion data
    input  logic                                 i_sadc_conv_end     ,// from analog/digital interface: SADC conversion complete
    input  logic                                 sadc_flip_msb       ,// from registers: SADC data MSB control
    input  logic                                 sadc_stop_conv      ,// from registers: stop SADC conversion
    input  logic [3:0]                           sadc_sar_step       ,// from registers: SADC SAR step
    input  logic [4:0]                           sadc_channel        ,// from registers: SADC channel selection
    input  logic                                 vcc_select          ,// from registers: VCC measurement selection
    input  logic [1:0]                           sadc_clk_sel        ,// from registers: SADC clock divider selection
    input  logic                                 sadc_en             ,// from registers: SADC enable
    input  logic                                 sadc_en_sample_clk  ,// from registers: SADC sample-clock enable
    input  logic                                 sadc_reset_z        ,// from registers: SADC analog reset, active low
    input  logic                                 sadc_mannual_mode   ,// from registers: manual trigger mode
    input  logic                                 sadc_trig           ,// from registers: SADC trigger pulse
    input  logic [1:0]                           sadc_sample_time    ,// from registers: SADC sample time
    input  logic                                 idle_m              ,// from system FSM: idle mode
    input  logic                                 i_ot_w              ,// from analog/digital interface: overtemperature warning
    input  logic                                 i_ot_sd             ,// from analog/digital interface: overtemperature shutdown
    input  logic                                 dis_ov_ld_vdhp      ,// from registers: disable VDH load overvoltage
    input  logic                                 dis_sd_vdh          ,// from registers: disable VDH shutdown
    input  logic [3:0]                           tl_ov_vs            ,// from registers: VS overvoltage threshold
    input  logic [3:0]                           tl_uv_vs            ,// from registers: VS undervoltage threshold
    input  logic [3:0]                           tl_ov_vdh           ,// from registers: VDH overvoltage threshold
    input  logic [3:0]                           tl_uv_vdh           ,// from registers: VDH undervoltage threshold
    input  logic [3:0]                           tl_uv_cb            ,// from registers: CB undervoltage threshold
    input  logic [1:0]                           tl_ov_vcc           ,// from registers: VCC overvoltage threshold
    input  logic [1:0]                           tl_uv_vcc           ,// from registers: VCC undervoltage threshold
    input  logic [1:0]                           f_uv_vs             ,// from registers: VS undervoltage filter
    input  logic [1:0]                           f_uv_vdp            ,// from registers: VDH undervoltage filter
    input  logic [1:0]                           f_uv_cb             ,// from registers: CB undervoltage filter
    input  logic [1:0]                           f_uv_vcc            ,// from registers: VCC undervoltage filter
    input  logic [1:0]                           f_ov_vs             ,// from registers: VS overvoltage filter
    input  logic [1:0]                           f_ov_vdh            ,// from registers: VDH overvoltage filter
    input  logic [1:0]                           f_ov_vcc            ,// from registers: VCC overvoltage filter
    input  logic [1:0]                           f_ot_w              ,// from registers: overtemperature warning filter
    input  logic                                 f_ot_sd             ,// from registers: overtemperature shutdown filter

    // DADC clock, analog interface, register controls, and self-test controls
    input  logic                                 dadc_clk            ,// from clock control: DADC clock
    input  logic                                 dadc_clk_n          ,// from clock control: inverted DADC clock
    input  logic                                 dadc_rst_n          ,// from reset control: active-low DADC reset
    input  logic [11:0]                          dadc_trim_offset_i  ,// checked OTP: 4 bits per channel, DADC1 in [3:0]
    input  logic [2:0]                           i_dadc_init_done    ,// from analog/digital interface: per-channel initialization done
    input  logic [7:0]                           i_dadc_data_out1    ,// from analog/digital interface: DADC1 conversion data
    input  logic [7:0]                           i_dadc_data_out2    ,// from analog/digital interface: DADC2 conversion data
    input  logic [7:0]                           i_dadc_data_out3    ,// from analog/digital interface: DADC3 conversion data
    input  logic [2:0]                           i_dadc_conv_end     ,// from analog/digital interface: per-channel conversion complete
    input  logic                                 dadc_en             ,// from registers: DADC enable
    input  logic                                 dadc_reset_z        ,// from registers: DADC analog reset, active low
    input  logic                                 dadc_sense_en       ,// from registers: DADC sense enable
    input  logic                                 dadc_hsvds          ,// from registers: HS/VDS selection
    input  logic [2:0]                           dadc_comp_mode      ,// from registers: comparator mode
    input  logic [7:0]                           dadc_comp_vth_reg0  ,// from registers: comparator threshold
    input  logic [7:0]                           dadc_comp_vth_reg1  ,// from registers: comparator threshold
    input  logic [7:0]                           dadc_comp_vth_reg2  ,// from registers: comparator threshold
    input  logic [1:0]                           dadc_comp_hys_reg0  ,// from registers: comparator hysteresis
    input  logic [1:0]                           dadc_comp_hys_reg1  ,// from registers: comparator hysteresis
    input  logic [1:0]                           dadc_comp_hys_reg2  ,// from registers: comparator hysteresis
    input  logic                                 dadc_sel_vdhx       ,// from registers: VDH channel selection
    input  logic                                 dadc_bypass_ana     ,// from registers 0x41[6]: analog ADC bypass
    input  logic                                 dadc_trigger_mode   ,// from registers: DADC trigger mode
    input  logic                                 dadc_hadc_trig      ,// from user 0x12[0]: rising edge requests a DADC trigger
    input  logic [1:0]                           dadc_sample_time    ,// from registers: DADC sample time
    input  logic [1:0]                           dadc_clk_sel        ,// from registers: DADC clock divider selection
    input  logic [2:0]                           f_bl_scd            ,// from registers: SCD blanking filter
    input  logic [1:0]                           f_fi_scd            ,// from registers: SCD filter
    input  logic [1:0]                           f_bl_rdm            ,// from registers: RDM blanking filter
    input  logic [7:0]                           sc_hs_1             ,// from registers: HS1 short-circuit threshold
    input  logic [7:0]                           sc_hs_2             ,// from registers: HS2 short-circuit threshold
    input  logic [7:0]                           sc_hs_3             ,// from registers: HS3 short-circuit threshold
    input  logic [7:0]                           sc_ls_1             ,// from registers: LS1 short-circuit threshold
    input  logic [7:0]                           sc_ls_2             ,// from registers: LS2 short-circuit threshold
    input  logic [7:0]                           sc_ls_3             ,// from registers: LS3 short-circuit threshold
    input  logic                                 ds_hs1              ,// from registers: HS1 DSM marker
    input  logic                                 ds_hs2              ,// from registers: HS2 DSM marker
    input  logic                                 ds_hs3              ,// from registers: HS3 DSM marker
    input  logic                                 ds_ls1              ,// from registers: LS1 DSM marker
    input  logic                                 ds_ls2              ,// from registers: LS2 DSM marker
    input  logic                                 ds_ls3              ,// from registers: LS3 DSM marker
    input  logic                                 drev_hs1            ,// from registers: HS1 RDM marker
    input  logic                                 drev_hs2            ,// from registers: HS2 RDM marker
    input  logic                                 drev_hs3            ,// from registers: HS3 RDM marker
    input  logic                                 drev_ls1            ,// from registers: LS1 RDM marker
    input  logic                                 drev_ls2            ,// from registers: LS2 RDM marker
    input  logic                                 drev_ls3            ,// from registers: LS3 RDM marker
    input  logic                                 self_test_m         ,// from system FSM: self-test mode
    input  logic                                 i_gh1               ,// from gate path: phase-1 high-side gate state
    input  logic                                 i_gh2               ,// from gate path: phase-2 high-side gate state
    input  logic                                 i_gh3               ,// from gate path: phase-3 high-side gate state
    input  logic                                 i_gl1               ,// from gate path: phase-1 low-side gate state
    input  logic                                 i_gl2               ,// from gate path: phase-2 low-side gate state
    input  logic                                 i_gl3               ,// from gate path: phase-3 low-side gate state
    input  logic                                 i_pfb_1             ,// user 0x18[0]: phase-1 feedback
    input  logic                                 i_pfb_2             ,// user 0x18[1]: phase-2 feedback
    input  logic                                 i_pfb_3             ,// user 0x18[2]: phase-3 feedback
    input  logic                                 st_scd_hs           ,// from self-test: high-side SCD stimulus
    input  logic                                 st_scd_ls           ,// from self-test: low-side SCD stimulus
    input  logic                                 st_hs               ,// from self-test: high-side stimulus
    input  logic                                 st_ls               ,// from self-test: low-side stimulus
    input  logic                                 spi_rd_dsm_hs1      ,// from register logic: read HS1 DSM pulse
    input  logic                                 spi_rd_dsm_hs2      ,// from register logic: read HS2 DSM pulse
    input  logic                                 spi_rd_dsm_hs3      ,// from register logic: read HS3 DSM pulse
    input  logic                                 spi_rd_dsm_ls1      ,// from register logic: read LS1 DSM pulse
    input  logic                                 spi_rd_dsm_ls2      ,// from register logic: read LS2 DSM pulse
    input  logic                                 spi_rd_dsm_ls3      ,// from register logic: read LS3 DSM pulse
    input  logic                                 spi_rd_rdm_hs1      ,// from register logic: read HS1 RDM pulse
    input  logic                                 spi_rd_rdm_hs2      ,// from register logic: read HS2 RDM pulse
    input  logic                                 spi_rd_rdm_hs3      ,// from register logic: read HS3 RDM pulse
    input  logic                                 spi_rd_rdm_ls1      ,// from register logic: read LS1 RDM pulse
    input  logic                                 spi_rd_rdm_ls2      ,// from register logic: read LS2 RDM pulse
    input  logic                                 spi_rd_rdm_ls3      ,// from register logic: read LS3 RDM pulse

    //sadc output
    output logic                                 o_sadc_en           ,//o
    output logic                                 o_sadc_en_sample_clk,//o
    output logic [4:0]                           o_sadc_mux_sel      ,//o [4:0]
    output logic                                 o_sadc_reset_z      ,//o
    output logic                                 o_sadc_en_conv      ,//o
    output logic [7:0]                           res_vs              ,//o [7:0]
    output logic [7:0]                           res_vdh             ,//o [7:0]
    output logic [7:0]                           res_cb              ,//o [7:0]
    output logic [7:0]                           res_vcc             ,//o [7:0]
    output logic [7:0]                           temp_hs1            ,//o [7:0]
    output logic [7:0]                           temp_hs2            ,//o [7:0]
    output logic [7:0]                           temp_hs3            ,//o [7:0]
    output logic [7:0]                           temp_ls1            ,//o [7:0]
    output logic [7:0]                           temp_ls2            ,//o [7:0]
    output logic [7:0]                           temp_ls3            ,//o [7:0]
    output logic [7:0]                           res_dvdd            ,//o [7:0]
    output logic [7:0]                           res_avdd            ,//o [7:0]
    output logic [7:0]                           res_pvdd            ,//o [7:0]
    output logic [7:0]                           res_csa1_vdd        ,//o [7:0]
    output logic [7:0]                           res_csa2_vdd        ,//o [7:0]
    output logic [7:0]                           res_csa3_vdd        ,//o [7:0]
    output logic                                 err_uv_cb           ,//o
    output logic                                 err_uv_vs           ,//o
    output logic                                 err_uv_vcc          ,//o
    output logic                                 err_uv_vdh          ,//o
    output logic                                 err_ov_vs           ,//o
    output logic                                 err_ov_vdh          ,//o
    output logic                                 err_ov_vcc          ,//o
    output logic                                 err_ot              ,//o
    output logic                                 err_op3_ov          ,//o
    output logic                                 err_op3_uv          ,//o
    output logic                                 err_op2_ov          ,//o
    output logic                                 err_op2_uv          ,//o
    output logic                                 err_op1_ov          ,//o
    output logic                                 err_op1_uv          ,//o
    output logic                                 sd_ot               ,//o
    output logic                                 sd_ov_vs            ,//o
    output logic                                 sd_ov_vdh           ,//o
    output logic                                 sd_uv_cb            ,//o
    output logic                                 err_ov_ld_vdh       ,//o
    //dadc output
    output logic [7:0]                           dsm_hs3             ,//o
    output logic [7:0]                           dsm_hs2             ,//o
    output logic [7:0]                           dsm_hs1             ,//o
    output logic [7:0]                           dsm_ls3             ,//o
    output logic [7:0]                           dsm_ls2             ,//o
    output logic [7:0]                           dsm_ls1             ,//o
    output logic [7:0]                           rdm_hs3             ,//o
    output logic [7:0]                           rdm_hs2             ,//o
    output logic [7:0]                           rdm_hs1             ,//o
    output logic [7:0]                           rdm_ls3             ,//o
    output logic [7:0]                           rdm_ls2             ,//o
    output logic [7:0]                           rdm_ls1             ,//o
    output logic                                 err_scd_hs3         ,//o
    output logic                                 err_scd_hs2         ,//o
    output logic                                 err_scd_hs1         ,//o
    output logic                                 err_scd_ls3         ,//o
    output logic                                 err_scd_ls2         ,//o
    output logic                                 err_scd_ls1         ,//o
    output logic                                 hs3_extension       ,//o
    output logic                                 hs2_extension       ,//o
    output logic                                 hs1_extension       ,//o
    output logic                                 ls3_extension       ,//o
    output logic                                 ls2_extension       ,//o
    output logic                                 ls1_extension       ,//o
    output logic [2:0]                           o_dadc_en           ,//o
    output logic [2:0]                           o_dadc_en_conv      ,//o
    output logic [2:0]                           o_dadc_reset_n      ,//o
    output logic [2:0]                           o_dadc_sel_hsvds    ,//o
    output logic [2:0]                           o_dadc_sense_en     ,//o
    output logic [7:0]                           o_dadc_comp_vth1    ,//o
    output logic [7:0]                           o_dadc_comp_vth2    ,//o
    output logic [7:0]                           o_dadc_comp_vth3     //o
);

    logic sadc_trig_sync     ;
    logic dadc_hadc_trig_sync;
    logic dadc_hadc_trig_q   ;
    logic dadc_hadc_trig_pulse;
    logic spi_rd_dsm_hs1_sync;
    logic spi_rd_dsm_hs2_sync;
    logic spi_rd_dsm_hs3_sync;
    logic spi_rd_dsm_ls1_sync;
    logic spi_rd_dsm_ls2_sync;
    logic spi_rd_dsm_ls3_sync;
    logic spi_rd_rdm_hs1_sync;
    logic spi_rd_rdm_hs2_sync;
    logic spi_rd_rdm_hs3_sync;
    logic spi_rd_rdm_ls1_sync;
    logic spi_rd_rdm_ls2_sync;
    logic spi_rd_rdm_ls3_sync;

    // The user register holds its value; send one request per 0-to-1 transition.
    always_ff @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            dadc_hadc_trig_q <= #UDLY 1'b0;
        end else begin
            dadc_hadc_trig_q <= #UDLY dadc_hadc_trig;
        end
    end
    assign dadc_hadc_trig_pulse = dadc_hadc_trig & ~dadc_hadc_trig_q;

    ///////////system clk domain pulse syc to dadc/sadc domain////////////
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_sadc_trig (
        .i_aclk   ( sys_clk        ),
        .i_arst_n ( sys_rst_n      ),
        .i_a      ( sadc_trig      ),
        .i_bclk   ( sadc_clk       ),
        .i_brst_n ( sadc_rst_n     ),
        .o_b      ( sadc_trig_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_dadc_trig (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( dadc_hadc_trig_pulse),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( dadc_hadc_trig_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_dsm_hs1 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_dsm_hs1      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_dsm_hs1_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_dsm_hs2 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_dsm_hs2      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_dsm_hs2_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_dsm_hs3 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_dsm_hs3      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_dsm_hs3_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_dsm_ls1 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_dsm_ls1      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_dsm_ls1_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_dsm_ls2 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_dsm_ls2      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_dsm_ls2_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_dsm_ls3 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_dsm_ls3      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_dsm_ls3_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_rdm_hs1 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_rdm_hs1      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_rdm_hs1_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_rdm_hs2 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_rdm_hs2      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_rdm_hs2_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_rdm_hs3 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_rdm_hs3      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_rdm_hs3_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_rdm_ls1 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_rdm_ls1      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_rdm_ls1_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_rdm_ls2 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_rdm_ls2      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_rdm_ls2_sync )
    );
    cdc_pulse #(
        .UDLY ( UDLY )
    ) u_spi_rd_rdm_ls3 (
        .i_aclk   ( sys_clk             ),
        .i_arst_n ( sys_rst_n           ),
        .i_a      ( spi_rd_rdm_ls3      ),
        .i_bclk   ( dadc_clk            ),
        .i_brst_n ( dadc_rst_n          ),
        .o_b      ( spi_rd_rdm_ls3_sync )
    );
    //////////////////////////////////////////////////////////////////////
    se_adc_top #(
        .UDLY ( UDLY )
    ) u_se_adc_top (
        .clk                 ( sadc_clk             ),//i
        .clkn                ( sadc_clkn            ),//i
        .rst_n               ( sadc_rst_n           ),//i
        .inh_n               ( i_inh_n              ),//i       //from a/d interface
        .init_done           ( i_sadc_init_done     ),//i       //from a/d interface
        .adc_out             ( i_sadc_data_out      ),//i [7:0] //from a/d interface
        .conv_end            ( i_sadc_conv_end      ),//i       //from a/d interface
        .flip_msb            ( sadc_flip_msb        ),//i       //direct from register
        .stop_conv           ( sadc_stop_conv       ),//i       //direct from register
        .conv_step           ( sadc_sar_step        ),//i [3:0] //direct from register
        .chn_sel_reg         ( sadc_channel         ),//i [4:0] //direct from register
        .vcc_select          ( vcc_select           ),//i       //direct from register
        .clk_div_sel         ( sadc_clk_sel         ),//i [1:0] //direct from register
        .en_adc_reg          ( sadc_en              ),//i       //direct from register
        .en_sample_clk_reg   ( sadc_en_sample_clk   ),//i       //direct from register
        .reset_z_reg         ( sadc_reset_z         ),//i       //direct from register add register level
        .trigger_mode        ( sadc_mannual_mode    ),//i       //direct from register
        .sadc_trig           ( sadc_trig_sync       ),//i       //direct from register add register pulse
        .sample_time         ( sadc_sample_time     ),//i [1:0] //direct from register add register
        .idle_m              ( idle_m               ),//i       //from fsm
        .i_ot_w              ( i_ot_w               ),//i       //from a/d interface
        .i_ot_sd             ( i_ot_sd              ),//i       //from a/d interface
        .dis_ov_ld_vdhp      ( dis_ov_ld_vdhp       ),//i       //direct from register
        .dis_sd_vdh          ( dis_sd_vdh           ),//i       //direct from register
        .tl_ov_vs            ( tl_ov_vs             ),//i [3:0] //direct from register
        .tl_uv_vs            ( tl_uv_vs             ),//i [3:0] //direct from register
        .tl_ov_vdh           ( tl_ov_vdh            ),//i [3:0] //direct from register
        .tl_uv_vdh           ( tl_uv_vdh            ),//i [3:0] //direct from register
        .tl_uv_cb            ( tl_uv_cb             ),//i [3:0] //direct from register
        .tl_ov_vcc           ( tl_ov_vcc            ),//i [1:0] //direct from register
        .tl_uv_vcc           ( tl_uv_vcc            ),//i [1:0] //direct from register
        .f_uv_vs             ( f_uv_vs              ),//i [1:0] //direct from register
        .f_uv_vdp            ( f_uv_vdp             ),//i [1:0] //direct from register
        .f_uv_cb             ( f_uv_cb              ),//i [1:0] //direct from register
        .f_uv_vcc            ( f_uv_vcc             ),//i [1:0] //direct from register
        .f_ov_vs             ( f_ov_vs              ),//i [1:0] //direct from register
        .f_ov_vdh            ( f_ov_vdh             ),//i [1:0] //direct from register
        .f_ov_vcc            ( f_ov_vcc             ),//i [1:0] //direct from register
        .f_ot_w              ( f_ot_w               ),//i [1:0] //direct from register
        .f_ot_sd             ( f_ot_sd              ),//i       //direct from register
        .en_adc              ( o_sadc_en            ),//o
        .en_sample_clk       ( o_sadc_en_sample_clk ),//o
        .chn_sel             ( o_sadc_mux_sel       ),//o [4:0]
        .reset_z             ( o_sadc_reset_z       ),//o
        .en_conv             ( o_sadc_en_conv       ),//o
        .vs_adc_out          ( res_vs               ),//o [7:0]
        .vdhp_adc_out        ( res_vdh              ),//o [7:0]
        .cb_adc_out          ( res_cb               ),//o [7:0]
        .vcc_adc_out         ( res_vcc              ),//o [7:0]
        .hs1_temp_adc_out    ( temp_hs1             ),//o [7:0]
        .hs2_temp_adc_out    ( temp_hs2             ),//o [7:0]
        .hs3_temp_adc_out    ( temp_hs3             ),//o [7:0]
        .ls1_temp_adc_out    ( temp_ls1             ),//o [7:0]
        .ls2_temp_adc_out    ( temp_ls2             ),//o [7:0]
        .ls3_temp_adc_out    ( temp_ls3             ),//o [7:0]
        .v5v_dvdd_adc_out    ( res_dvdd             ),//o [7:0]
        .v5v_avdd_adc_out    ( res_avdd             ),//o [7:0]
        .v5v_pvdd_adc_out    ( res_pvdd             ),//o [7:0]
        .v5v_csavdd1_adc_out ( res_csa1_vdd         ),//o [7:0]
        .v5v_csavdd2_adc_out ( res_csa2_vdd         ),//o [7:0]
        .v5v_csavdd3_adc_out ( res_csa3_vdd         ),//o [7:0]
        .err_uv_cb           ( err_uv_cb            ),//o
        .err_uv_vs           ( err_uv_vs            ),//o
        .err_uv_vcc          ( err_uv_vcc           ),//o
        .err_uv_vdh          ( err_uv_vdh           ),//o
        .err_ov_vs           ( err_ov_vs            ),//o
        .err_ov_vdh          ( err_ov_vdh           ),//o
        .err_ov_vcc          ( err_ov_vcc           ),//o
        .err_ot              ( err_ot               ),//o
        .err_op3_ov          ( err_op3_ov           ),//o
        .err_op3_uv          ( err_op3_uv           ),//o
        .err_op2_ov          ( err_op2_ov           ),//o
        .err_op2_uv          ( err_op2_uv           ),//o
        .err_op1_ov          ( err_op1_ov           ),//o
        .err_op1_uv          ( err_op1_uv           ),//o
        .sd_ot               ( sd_ot                ),//o
        .sd_ov_vs            ( sd_ov_vs             ),//o
        .sd_ov_vdh           ( sd_ov_vdh            ),//o
        .sd_uv_cb            ( sd_uv_cb             ),//o
        .err_ov_ld_vdh       ( err_ov_ld_vdh        ) //o

    );

    //dadc output define width
    wire [2:0][7:0] dadc_data     = {i_dadc_data_out3, i_dadc_data_out2, i_dadc_data_out1}         ;
    wire [2:0][7:0] sc_hs         = {sc_hs_3, sc_hs_2, sc_hs_1}                                    ;
    wire [2:0][7:0] sc_ls         = {sc_ls_3, sc_ls_2, sc_ls_1}                                    ;
    wire [2:0]      ds_mark_hs    = {ds_hs3, ds_hs2, ds_hs1}                                       ;
    wire [2:0]      ds_mark_ls    = {ds_ls3, ds_ls2, ds_ls1}                                       ;
    wire [2:0]      drev_mark_hs  = {drev_hs3, drev_hs2, drev_hs1}                                 ;
    wire [2:0]      drev_mark_ls  = {drev_ls3, drev_ls2, drev_ls1}                                 ;
    wire [2:0]      spi_rd_hs_dsm = {spi_rd_dsm_hs3_sync, spi_rd_dsm_hs2_sync, spi_rd_dsm_hs1_sync};
    wire [2:0]      spi_rd_ls_dsm = {spi_rd_dsm_ls3_sync, spi_rd_dsm_ls2_sync, spi_rd_dsm_ls1_sync};
    wire [2:0]      spi_rd_hs_rdm = {spi_rd_rdm_hs3_sync, spi_rd_rdm_hs2_sync, spi_rd_rdm_hs1_sync};
    wire [2:0]      spi_rd_ls_rdm = {spi_rd_rdm_ls3_sync, spi_rd_rdm_ls2_sync, spi_rd_rdm_ls1_sync};
    wire [2:0]      pfb           = {i_pfb_3, i_pfb_2, i_pfb_1}                                    ;
    wire [2:0]      gh            = {i_gh3, i_gh2, i_gh1}                                          ;
    wire [2:0]      gl            = {i_gl3, i_gl2, i_gl1}                                          ;
    wire [2:0][7:0] dadc_comp_vth = {dadc_comp_vth_reg2, dadc_comp_vth_reg1, dadc_comp_vth_reg0}   ;
    wire [2:0][1:0] dadc_comp_hys = {dadc_comp_hys_reg2, dadc_comp_hys_reg1, dadc_comp_hys_reg0}   ;
    //dadc output define width
    wire [2:0][7:0] o_dadc_comp_vth;
    wire [2:0][7:0] dsm_hs         ;
    wire [2:0][7:0] dsm_ls         ;
    wire [2:0][7:0] rdm_hs         ;
    wire [2:0][7:0] rdm_ls         ;
    wire [2:0]      err_scd_hs     ;
    wire [2:0]      err_scd_ls     ;
    wire [2:0]      hs_extension   ;
    wire [2:0]      ls_extension   ;

    wire [3:0] trim_offset [0:2];
    genvar i;
    generate
        for (i = 0; i < 3; i = i + 1) begin : g_dadc
            assign trim_offset[i] = dadc_trim_offset_i[4*i +: 4];
            hv_adc_top u_hv_adc_top (
                .rst_n         ( dadc_rst_n                ),//i
                .clk           ( dadc_clk                  ),//i
                .clkn          ( dadc_clk_n                ),//i
                .en_adc_reg    ( dadc_en                   ),//i      //direct from register , add register
                .reset_z_reg   ( dadc_reset_z              ),//i      //direct from register , add register
                .sense_en_reg  ( dadc_sense_en             ),//i      //direct from register , add register
                .sel_hsvds_reg ( dadc_hsvds                ),//i      //direct from register , add register
                .comp_mode     ( dadc_comp_mode        [i] ),//i      //direct from register , add register
                .comp_vth_reg  ( dadc_comp_vth         [i] ),//i [7:0]//direct from register , add register
                .comp_hys      ( dadc_comp_hys         [i] ),//i [1:0]//direct from register , add register
                .sel_vdhx      ( dadc_sel_vdhx             ),//i      //direct from register , add register
                .bypass_ana    ( dadc_bypass_ana           ),//i      //from user register 0x41[6]
                .trigger_mode  ( dadc_trigger_mode         ),//i      //direct from register , add register
                .hadc_trig     ( dadc_hadc_trig_sync       ),//i      //direct from register , add register pulse need sync to dadc_clk
                .sample_time   ( dadc_sample_time          ),//i [1:0]//direct from register , add register
                .clk_div_sel   ( dadc_clk_sel              ),//i [1:0]//direct from register
                .f_bl_scd      ( f_bl_scd                  ),//i [2:0]//direct from register
                .f_fi_scd      ( f_fi_scd                  ),//i [1:0]//direct from register
                .f_bl_rdm      ( f_bl_rdm                  ),//i [1:0]//direct from register , add register
                .sc_hs         ( sc_hs                 [i] ),//i [7:0]//direct from register
                .sc_ls         ( sc_ls                 [i] ),//i [7:0]//direct from register
                .ds_mark_hs    ( ds_mark_hs            [i] ),//i      //direct from register
                .ds_mark_ls    ( ds_mark_ls            [i] ),//i      //direct from register
                .drev_mark_hs  ( drev_mark_hs          [i] ),//i      //direct from register
                .drev_mark_ls  ( drev_mark_ls          [i] ),//i      //direct from register
                .init_done     ( i_dadc_init_done      [i] ),//i      //from a/d interface
                .adc_in        ( dadc_data             [i] ),//i [7:0]//from a/d interface
                .conv_end      ( i_dadc_conv_end       [i] ),//i      //from a/d interface
                .idle_m        ( idle_m                    ),//i      //from fsm
                .self_test_m   ( self_test_m               ),//i      //from fsm
                .i_gh          ( gh                    [i] ),//i      //from gate path output
                .i_gl          ( gl                    [i] ),//i      //from gate path output
                .i_pfb         ( pfb                   [i] ),//i      //MPW software feedback
                .st_scd_hs     ( st_scd_hs                 ),//i      //from self-test
                .st_scd_ls     ( st_scd_ls                 ),//i      //from self-test
                .st_hs         ( st_hs                     ),//i      //from self-test
                .st_ls         ( st_ls                     ),//i      //from self-test
                .spi_rd_hs_dsm ( spi_rd_hs_dsm         [i] ),//i      //from register logic output , pulse need sync to dadc_clk
                .spi_rd_ls_dsm ( spi_rd_ls_dsm         [i] ),//i      //from register logic output , pulse need sync to dadc_clk
                .spi_rd_hs_rdm ( spi_rd_hs_rdm         [i] ),//i      //from register logic output , pulse need sync to dadc_clk
                .spi_rd_ls_rdm ( spi_rd_ls_rdm         [i] ),//i      //from register logic output , pulse need sync to dadc_clk
                .inh_n         ( i_inh_n                   ),
                .trim_adc_offset ( trim_offset          [i] ),
                .sd_uv_cb      ( sd_uv_cb                  ),//i
                .en_conv       ( o_dadc_en_conv        [i] ),//o      //to a/d interface
                .en_adc        ( o_dadc_en             [i] ),//o       //to a/d interface
                .reset_z       ( o_dadc_reset_n        [i] ),//o       //to a/d interface
                .comp_vth      ( o_dadc_comp_vth       [i] ),//o [7:0]
                .sel_hsvds     ( o_dadc_sel_hsvds      [i] ),//o       //to a/d interface
                .sense_en      ( o_dadc_sense_en       [i] ),//o       //to a/d interface
                .err_scd_hs    ( err_scd_hs            [i] ),//o
                .err_scd_ls    ( err_scd_ls            [i] ),//o
                .hs_extension  ( hs_extension          [i] ),//o
                .ls_extension  ( ls_extension          [i] ),//o
                .dsm_hs_o      ( dsm_hs                [i] ),//o [7:0]
                .dsm_ls_o      ( dsm_ls                [i] ),//o [7:0]
                .rdm_hs_o      ( rdm_hs                [i] ),//o [7:0]
                .rdm_ls_o      ( rdm_ls                [i] ) //o [7:0]
            );
        end
    endgenerate

    assign dsm_hs3 = dsm_hs[2];  //to register
    assign dsm_hs2 = dsm_hs[1];  //to register
    assign dsm_hs1 = dsm_hs[0];  //to register

    assign dsm_ls3 = dsm_ls[2];  //to register
    assign dsm_ls2 = dsm_ls[1];  //to register
    assign dsm_ls1 = dsm_ls[0];  //to register

    assign rdm_hs3 = rdm_hs[2];  //to register
    assign rdm_hs2 = rdm_hs[1];  //to register
    assign rdm_hs1 = rdm_hs[0];  //to register

    assign rdm_ls3 = rdm_ls[2];  //to register
    assign rdm_ls2 = rdm_ls[1];  //to register
    assign rdm_ls1 = rdm_ls[0];  //to register

    assign err_scd_hs3 = err_scd_hs[2];  //to error management
    assign err_scd_hs2 = err_scd_hs[1];  //to error management
    assign err_scd_hs1 = err_scd_hs[0];  //to error management

    assign err_scd_ls3 = err_scd_ls[2];  //to error management
    assign err_scd_ls2 = err_scd_ls[1];  //to error management
    assign err_scd_ls1 = err_scd_ls[0];  //to error management

    //for deadtime extension , reference register 0x33(drev_acc)
    //when happern(pulse) old deadtime careless, user new time
    assign hs3_extension = hs_extension[2];
    assign hs2_extension = hs_extension[1];
    assign hs1_extension = hs_extension[0];

    assign ls3_extension = ls_extension[2];
    assign ls2_extension = ls_extension[1];
    assign ls1_extension = ls_extension[0];

    assign o_dadc_comp_vth1 = o_dadc_comp_vth[0];  //to a/d interface
    assign o_dadc_comp_vth2 = o_dadc_comp_vth[1];  //to a/d interface
    assign o_dadc_comp_vth3 = o_dadc_comp_vth[2];  //to a/d interface

endmodule
