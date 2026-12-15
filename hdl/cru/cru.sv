/*=====================================================================
Project    : JWQ79803
File       : cru.sv
Author     : dfxiao
Date       : 2026-07-13 10:40:45
Function   : Clock and reset unit
Description: Selects functional/scan clocks, generates gated and divided
             domain clocks, and sequences domain resets for digital logic.
=======================================================================*/
`timescale 1ns/10ps

module cru #(
    parameter UDLY = 1
) (
    input  logic                                 scan_mode         ,//from a/d interface
    input  logic                                 scan_clk          ,//from a/d interface
    input  logic                                 scan_rst_n        ,//from a/d interface
    input  logic                                 osc_clk1_i        ,//from a/d interface
    input  logic                                 osc_clk2_i        ,//from a/d interface
    input  logic                                 csn_i             ,//from a/d interface, SPI frame boundary and functional clear source
    input  logic                                 sck_i             ,//from a/d interface
    input  logic                                 por_n_i           ,//from a/d interface
    input  logic                                 run_dig_i         ,//from a/d interface
    input  logic                                 soft_reset_i      ,//from register
    input  logic                                 lbist_rst_n_i     ,// from lbist_ctrl: active-low core reset request
    input  logic                                 startup_done_i    ,// from startup_ctrl: OTP and optional LBIST completed

    input  logic [1:0]                           csa_clk_sel_i     ,//default 4div
    input  logic [1:0]                           sadc_clk_sel_i    ,//default 4div
    input  logic [1:0]                           dadc_clk_sel_i    ,//default 4div
    input  logic                                 en_auto_cal_i     ,//csa cal reset
    input  logic                                 en_csa_i          ,
    input  logic                                 en_sadc_i         ,
    input  logic                                 en_dadc_i         ,
    input  logic                                 low_power_mode_i  ,//must from spi clk domain
    input  logic                                 user_reg_vld_i    ,
    input  logic                                 lbist_ctrl_en_i   ,// from operation_mode_ctrl: LBIST controller clock permission
    input  logic                                 lbist_clk_en_i    ,
    input  logic                                 osc_check_start_i ,

    //osc1 100Khz domain
    output logic                                 ref_clk           ,//ref clock 100KHz
    //spi 10MHz domain
    output logic                                 spi_sck_clk       ,//SPI SCK clock, up to 10MHz
    output logic                                 spi_csn_clk       ,//CSN event clock; scan_clk in scan mode
    output logic                                 spi_frame_rst_n   ,//combined low-active frame reset; scan controllable
    output logic                                 spi_csn_idle      ,//CSN level for timeout/output clamp; idle in scan mode
    //osc2 28MHz domain
    output logic                                 sys_clk           ,//system clock
    output logic                                 lbist_clk         ,//lbist clock
    output logic                                 lbist_ctrl_clk    ,//lbist ctrl clock
    output logic                                 user_reg_clk      ,//user reg bank clock
    output logic                                 csa_clk           ,//default 4div , 7MHz
    output logic                                 sadc_clk          ,//default 2div , 14MHz
    output logic                                 sadc_clkn         ,//default 2div , 14MHz inv
    output logic                                 dadc_clk          ,//default 28MHz
    output logic                                 dadc_clkn         ,//default 28MHz inv
    output logic                                 osc_check_busy    ,
    output logic                                 osc_check_en_clr  ,
    output logic                                 osc_check_done    ,
    output logic                                 osc_check_pass    ,
    output logic                                 osc_freq_fail     ,
    output logic                                 osc_stuck_fail    ,
    output logic                                 clkfail           ,
    output logic [18:0]                          osc_measured_count,
    //reset output
    output logic                                 ref_rst_n         ,
    output logic                                 sys_rst_n         ,
    output logic                                 core_rst_n        ,// to dig_core: LBIST-aware reset, async assert/sync release
    output logic                                 reg_rst_n         ,
    output logic                                 efuse_load        ,
    output logic                                 spi_rst_n         ,
    output logic                                 csa_rst_n         ,
    output logic                                 sadc_rst_n        ,
    output logic                                 dadc_rst_n
);

    // ====================================================================
    // LOGIC DESCRIPTION
    // ====================================================================
    logic por_n_mux, run_dig_mux            ;
    logic osc1_mux, osc1_gate, osc1_gate_mux;
    logic osc2_mux, osc2_gate, osc2_gate_mux;

    logic sck_mux, csn_mux;

    // The checker decision is made in the independent 100 kHz reference domain.
    // These raw results stay inside CRU; software-visible status uses only the
    // synchronized 28 MHz outputs below. If stuck-clock reporting is required
    // while sys_clk is stopped, an always-on fault latch must consume clkfail_ref.
    /* verilator lint_off UNUSEDSIGNAL */
    logic        osc_check_busy_ref    ;
    logic        osc_check_done_ref    ;
    logic        osc_check_pass_ref    ;
    logic        osc_freq_fail_ref     ;
    logic        osc_stuck_fail_ref    ;
    logic        clkfail_ref           ;
    logic [18:0] osc_measured_count_ref;
    /* verilator lint_on UNUSEDSIGNAL */

    logic csa_clk_div_mux, sadc_clk_div_mux, dadc_clk_div_mux;

    logic sadc_clk_div_inv, dadc_clk_div_inv        ;
    logic sadc_clk_div_inv_mux, dadc_clk_div_inv_mux;

    logic csa_clk_div, sadc_clk_div, dadc_clk_div            ;
    logic csa_clk_div_buf, sadc_clk_div_buf, dadc_clk_div_buf;

    logic user_reg_clk_gate, lbist_ctrl_clk_gate, lbist_clk_gate            ;
    logic user_reg_clk_gate_mux, lbist_ctrl_clk_gate_mux, lbist_clk_gate_mux;
    // ====================================================================
    // FUNCTION LOGIC
    // ====================================================================
    assign por_n_mux   = scan_mode ? scan_rst_n : por_n_i  ;
    assign run_dig_mux = scan_mode ? scan_rst_n : run_dig_i;

    clk_mux u_sck_clk_mux (
        .clk0_i     ( sck_i     ),
        .clk1_i     ( scan_clk  ),
        .clk1_sel_i ( scan_mode ),
        .clk_o      ( sck_mux   )
    );
    // Split CSN clocking from the frame-reset network. Functional frame reset is
    // asserted throughout CSN high; scan mode replaces it with scan_rst_n.
    clk_mux u_csn_clk_mux (
        .clk0_i     ( csn_i     ),
        .clk1_i     ( scan_clk  ),
        .clk1_sel_i ( scan_mode ),
        .clk_o      ( csn_mux   )
    );
    assign spi_frame_rst_n = scan_mode ? scan_rst_n : (sys_rst_n & ~csn_i);
    assign spi_csn_idle    = scan_mode ? 1'b1 : csn_i                     ;  //TODO can careless

    clk_mux u_osc1_clk_mux (
        .clk0_i     ( osc_clk1_i ),
        .clk1_i     ( scan_clk   ),
        .clk1_sel_i ( scan_mode  ),
        .clk_o      ( osc1_mux   )
    );
    clk_mux u_osc2_clk_mux (
        .clk0_i     ( osc_clk2_i ),
        .clk1_i     ( scan_clk   ),
        .clk1_sel_i ( scan_mode  ),
        .clk_o      ( osc2_mux   )
    );

    clk_gate u_osc1_gate (
        .clk_i     ( osc1_mux          ),
        .en_i      ( !low_power_mode_i ),
        .test_en_i ( scan_mode         ),
        .clk_o     ( osc1_gate         )
    );
    clk_gate u_osc2_gate (
        .clk_i     ( osc2_mux          ),
        .en_i      ( !low_power_mode_i ),
        .test_en_i ( scan_mode         ),
        .clk_o     ( osc2_gate         )
    );

    clk_mux u_sys_clk_mux (
        .clk0_i     ( osc1_gate     ),
        .clk1_i     ( scan_clk      ),
        .clk1_sel_i ( scan_mode     ),
        .clk_o      ( osc1_gate_mux )
    );
    clk_mux u_ref_clk_mux (
        .clk0_i     ( osc2_gate     ),
        .clk1_i     ( scan_clk      ),
        .clk1_sel_i ( scan_mode     ),
        .clk_o      ( osc2_gate_mux )
    );

    ///////////////////////////////////////////////////////////////////
    ////generate clk out
    ///////////////////////////////////////////////////////////////////
    //28MHz clock even div
    clk_div_even u_csa_clk (
        .clk_i     ( sys_clk       ),
        .rst_n_i   ( por_n_mux     ),
        .en_i      ( en_csa_i      ),
        .div_sel_i ( csa_clk_sel_i ),
        .clk_o     ( csa_clk_div   )
    );
    clk_div_even u_sadc_clk (
        .clk_i     ( sys_clk        ),
        .rst_n_i   ( por_n_mux      ),
        .en_i      ( en_sadc_i      ),
        .div_sel_i ( sadc_clk_sel_i ),
        .clk_o     ( sadc_clk_div   )
    );
    clk_div_even u_dadc_clk (
        .clk_i     ( sys_clk        ),
        .rst_n_i   ( por_n_mux      ),
        .en_i      ( en_dadc_i      ),
        .div_sel_i ( dadc_clk_sel_i ),
        .clk_o     ( dadc_clk_div   )
    );

`ifdef FPGA_VER
    BUFG u_csa_clk_div_buf (
        .I ( csa_clk_div     ),
        .O ( csa_clk_div_buf )
    );
    BUFG u_sadc_clk_div_buf (
        .I ( sadc_clk_div     ),
        .O ( sadc_clk_div_buf )
    );
    BUFG u_dadc_clk_div_buf (
        .I ( dadc_clk_div     ),
        .O ( dadc_clk_div_buf )
    );
`else
    clk_buf u_csa_clk_div_buf (
        .clk_i ( csa_clk_div     ),
        .clk_o ( csa_clk_div_buf )
    );
    clk_buf u_sadc_clk_div_buf (
        .clk_i ( sadc_clk_div     ),
        .clk_o ( sadc_clk_div_buf )
    );
    clk_buf u_dadc_clk_div_buf (
        .clk_i ( dadc_clk_div     ),
        .clk_o ( dadc_clk_div_buf )
    );
`endif

    //28MHz clock enen div for  sadc dadc invert
    clk_inv u_sadc_clk_inv (
        .clk_i ( sadc_clk_div_buf ),
        .clk_o ( sadc_clk_div_inv )
    );
    clk_inv u_dadc_clk_inv (
        .clk_i ( dadc_clk_div_buf ),
        .clk_o ( dadc_clk_div_inv )
    );
    //28MHz gate
    clk_gate u_user_reg_clk_gate (
        .clk_i     ( sys_clk           ),
        .en_i      ( user_reg_vld_i    ),
        .test_en_i ( scan_mode         ),
        .clk_o     ( user_reg_clk_gate )
    );
    clk_gate u_lbist_ctrl_clk_gate (
        .clk_i     ( sys_clk             ),
        .en_i      ( lbist_ctrl_en_i     ),
        .test_en_i ( scan_mode           ),
        .clk_o     ( lbist_ctrl_clk_gate )
    );
    clk_gate u_lbist_clk_gate (
        .clk_i     ( sys_clk        ),
        .en_i      ( lbist_clk_en_i ),
        .test_en_i ( scan_mode      ),
        .clk_o     ( lbist_clk_gate )
    );
    //clk output scan mux
    clk_mux u_user_reg_clk_mux (
        .clk0_i     ( user_reg_clk_gate     ),
        .clk1_i     ( scan_clk              ),
        .clk1_sel_i ( scan_mode             ),
        .clk_o      ( user_reg_clk_gate_mux )
    );
    clk_mux u_lbist_ctrl_clk_mux (
        .clk0_i     ( lbist_ctrl_clk_gate     ),
        .clk1_i     ( scan_clk                ),
        .clk1_sel_i ( scan_mode               ),
        .clk_o      ( lbist_ctrl_clk_gate_mux )
    );
    clk_mux u_lbist_clk_clk_mux (
        .clk0_i     ( lbist_clk_gate     ),
        .clk1_i     ( scan_clk           ),
        .clk1_sel_i ( scan_mode          ),
        .clk_o      ( lbist_clk_gate_mux )
    );
    clk_mux u_csa_clk_mux (
        .clk0_i     ( csa_clk_div_buf ),
        .clk1_i     ( scan_clk        ),
        .clk1_sel_i ( scan_mode       ),
        .clk_o      ( csa_clk_div_mux )
    );
    clk_mux u_sadc_clk_mux (
        .clk0_i     ( sadc_clk_div_buf ),
        .clk1_i     ( scan_clk         ),
        .clk1_sel_i ( scan_mode        ),
        .clk_o      ( sadc_clk_div_mux )
    );
    clk_mux u_dadc_clk_mux (
        .clk0_i     ( dadc_clk_div_buf ),
        .clk1_i     ( scan_clk         ),
        .clk1_sel_i ( scan_mode        ),
        .clk_o      ( dadc_clk_div_mux )
    );
    clk_mux u_sadc_clk_inv_mux (
        .clk0_i     ( sadc_clk_div_inv     ),
        .clk1_i     ( scan_clk             ),
        .clk1_sel_i ( scan_mode            ),
        .clk_o      ( sadc_clk_div_inv_mux )
    );
    clk_mux u_dadc_clk_inv_mux (
        .clk0_i     ( dadc_clk_div_inv     ),
        .clk1_i     ( scan_clk             ),
        .clk1_sel_i ( scan_mode            ),
        .clk_o      ( dadc_clk_div_inv_mux )
    );

    ////////////////////////////////////////////////////////////
    ////reset output
    ////////////////////////////////////////////////////////////
    logic ref_rst_n_o ;
    logic sys_rst_n_o ;
    logic reg_rst_n_o ;
    logic csa_rst_n_o ;
    logic sadc_rst_n_o;
    logic dadc_rst_n_o;

    rst_gen #(
        .UDLY ( UDLY )
    ) u_rst (
        .osc_clk28_i   ( sys_clk       ),
        .osc_100k_i    ( ref_clk       ),
        .csa_clk_i     ( csa_clk       ),
        .sadc_clk_i    ( sadc_clk      ),
        .dadc_clk_i    ( dadc_clk      ),
        .por_n_i       ( por_n_mux     ),
        .run_dig_i     ( run_dig_mux   ),
        .soft_reset_i  ( soft_reset_i  ),
        .en_auto_cal_i ( en_auto_cal_i ),
        //reset
        .efuse_load   ( efuse_load   ),
        .ref_rst_n_o  ( ref_rst_n_o  ),
        .sys_rst_n_o  ( sys_rst_n_o  ),
        .reg_rst_n_o  ( reg_rst_n_o  ),
        .csa_rst_n_o  ( csa_rst_n_o  ),
        .sadc_rst_n_o ( sadc_rst_n_o ),
        .dadc_rst_n_o ( dadc_rst_n_o )
    );

    // The startup domain stays alive while the functional core is held in
    // reset; assertion is asynchronous and release is synchronous to sys_clk.
    logic core_rst_async_n;
    logic core_rst_sync_n;

    assign core_rst_async_n = (sys_rst_n & lbist_rst_n_i) & startup_done_i;

    areset_srelease u_core_rst_n (
        .clk_i        ( sys_clk          ),
        .rst_async_ni ( core_rst_async_n ),
        .rst_sync_no  ( core_rst_sync_n  )
    );

    assign core_rst_n = scan_mode ? scan_rst_n : core_rst_sync_n;

    assign ref_rst_n  = scan_mode ? scan_rst_n : ref_rst_n_o ;
    assign sys_rst_n  = scan_mode ? scan_rst_n : sys_rst_n_o ;
    assign reg_rst_n  = scan_mode ? scan_rst_n : reg_rst_n_o ;
    assign spi_rst_n  = scan_mode ? scan_rst_n : sys_rst_n_o ;
    assign csa_rst_n  = scan_mode ? scan_rst_n : csa_rst_n_o ;
    assign sadc_rst_n = scan_mode ? scan_rst_n : sadc_rst_n_o;
    assign dadc_rst_n = scan_mode ? scan_rst_n : dadc_rst_n_o;

    ///////////////////////////////////////////////////////////////////
    ////oscillator check
    ///////////////////////////////////////////////////////////////////
    clock_check #(
        .UDLY ( UDLY )
    ) u_clock_check (
        .clk_i                ( sys_clk                ),
        .rst_n_i              ( sys_rst_n              ),
        .ref_clk_i            ( ref_clk                ),
        .ref_rst_n_i          ( ref_rst_n              ),
        .osc_check_start_i    ( osc_check_start_i      ),
        .osc_check_en_clr_o   ( osc_check_en_clr       ),
        .osc_check_busy_o     ( osc_check_busy_ref     ),
        .osc_check_done_o     ( osc_check_done_ref     ),
        .osc_check_pass_o     ( osc_check_pass_ref     ),
        .osc_freq_fail_o      ( osc_freq_fail_ref      ),
        .osc_stuck_fail_o     ( osc_stuck_fail_ref     ),
        .clkfail_o            ( clkfail_ref            ),
        .measured_count_o     ( osc_measured_count_ref ),
        .osc_check_busy_28m_o ( osc_check_busy         ),
        .osc_check_done_28m_o ( osc_check_done         ),
        .osc_check_pass_28m_o ( osc_check_pass         ),
        .osc_freq_fail_28m_o  ( osc_freq_fail          ),
        .osc_stuck_fail_28m_o ( osc_stuck_fail         ),
        .clkfail_28m_o        ( clkfail                ),
        .measured_count_28m_o ( osc_measured_count     )
    );

    ///////////////////////////////////////////////////////////////////
    ////create clk out
    ///////////////////////////////////////////////////////////////////
`ifdef FPGA_VER
    BUFG u_sys_clk_buf (
        .I ( osc1_gate_mux ),
        .O ( sys_clk       )
    );
    BUFG u_ref_clk_buf (
        .I ( osc2_gate_mux ),
        .O ( ref_clk       )
    );
    BUFG u_spi_clk_buf (
        .I ( sck_mux     ),
        .O ( spi_sck_clk )
    );
    BUFG u_spi_csn_clk_buf (
        .I ( csn_mux     ),
        .O ( spi_csn_clk )
    );
    BUFG u_user_reg_clk_buf (
        .I ( user_reg_clk_gate_mux ),
        .O ( user_reg_clk          )
    );
    BUFG u_lbist_ctrl_clk_buf (
        .I ( lbist_ctrl_clk_gate_mux ),
        .O ( lbist_ctrl_clk          )
    );
    BUFG u_lbist_clk_buf (
        .I ( lbist_clk_gate_mux ),
        .O ( lbist_clk          )
    );
    BUFG u_csa_clk_buf (
        .I ( csa_clk_div_mux ),
        .O ( csa_clk         )
    );
    BUFG u_sadc_clk_buf (
        .I ( sadc_clk_div_mux ),
        .O ( sadc_clk         )
    );
    BUFG u_dadc_clk_buf (
        .I ( dadc_clk_div_mux ),
        .O ( dadc_clk         )
    );
    BUFG u_sadc_clkn_buf (
        .I ( sadc_clk_div_inv_mux ),
        .O ( sadc_clkn            )
    );
    BUFG u_dadc_clkn_buf (
        .I ( dadc_clk_div_inv_mux ),
        .O ( dadc_clkn            )
    );
`else
    clk_buf u_sys_clk_buf (
        .clk_i ( osc1_gate_mux ),
        .clk_o ( sys_clk       )
    );
    clk_buf u_ref_clk_buf (
        .clk_i ( osc2_gate_mux ),
        .clk_o ( ref_clk       )
    );
    clk_buf u_spi_clk_buf (
        .clk_i ( sck_mux     ),
        .clk_o ( spi_sck_clk )
    );
    clk_buf u_spi_csn_clk_buf (
        .clk_i ( csn_mux     ),
        .clk_o ( spi_csn_clk )
    );
    clk_buf u_user_reg_clk_buf (
        .clk_i ( user_reg_clk_gate_mux ),
        .clk_o ( user_reg_clk          )
    );
    clk_buf u_lbist_ctrl_clk_buf (
        .clk_i ( lbist_ctrl_clk_gate_mux ),
        .clk_o ( lbist_ctrl_clk          )
    );
    clk_buf u_lbist_clk_buf (
        .clk_i ( lbist_clk_gate_mux ),
        .clk_o ( lbist_clk          )
    );
    clk_buf u_csa_clk_buf (
        .clk_i ( csa_clk_div_mux ),
        .clk_o ( csa_clk         )
    );
    clk_buf u_sadc_clk_buf (
        .clk_i ( sadc_clk_div_mux ),
        .clk_o ( sadc_clk         )
    );
    clk_buf u_dadc_clk_buf (
        .clk_i ( dadc_clk_div_mux ),
        .clk_o ( dadc_clk         )
    );
    clk_buf u_sadc_clkn_buf (
        .clk_i ( sadc_clk_div_inv_mux ),
        .clk_o ( sadc_clkn            )
    );
    clk_buf u_dadc_clkn_buf (
        .clk_i ( dadc_clk_div_inv_mux ),
        .clk_o ( dadc_clkn            )
    );
`endif

endmodule
