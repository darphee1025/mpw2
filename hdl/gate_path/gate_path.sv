/*=====================================================================
Project    : JWQ79803
File       : gate_path.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : Three-phase gate-path integration
Description: Integrates three identical half bridges, global enable and
             shutdown actions, dead-time configuration and six-bit input
             diagnostics. Internal phase vectors use bit 0 for HB1; the
             software-visible diagnostic order is centralized here.
=======================================================================*/
`timescale 1ns/10ps

module gate_path #(
    parameter integer       UDLY                = 1    ,
    parameter logic   [7:0] INPUT_FILTER_CYCLES = 8'd21
) (
    input  logic                                 clk_i                ,// planned from cru: 28 MHz dead-time/diagnostic clock
    input  logic                                 rst_n_i              ,// planned from rst_gen: active-low digital reset
    input  logic [2:0]                           ih_n_i               ,// from dig_core/input_adapter: {IH3_N,IH2_N,IH1_N}
    input  logic [2:0]                           il_i                 ,// from dig_core/input_adapter: {IL3,IL2,IL1}
    input  logic                                 output_stage_en_i    ,// planned from operation_mode_ctrl: output-stage enable
    input  logic [2:0]                           hb_enable_i          ,// planned from registers: per-half-bridge enables
    input  logic                                 normal_mode_i        ,// planned from operation_mode_ctrl: normal-mode level
    input  logic                                 ena_i                ,// from input_adapter: external ENA high-active allow
    input  logic                                 inh_n_i              ,// from input_adapter: external INH_N high-active allow
    input  logic                                 soff_n_i             ,// from input_adapter: asynchronous safe-off, low shuts down
    input  logic                                 dt_bypass_i          ,// user 0x37[0]: external dead-time request
    input  logic [7:0]                           dt_hs_i              ,// from registers 0x0d[7:0] dths: LS-off to HS-on
    input  logic [7:0]                           dt_ls_i              ,// from registers 0x0e[7:0] dtls: HS-off to LS-on
    input  logic                                 input_diag_en_i      ,// from registers 0x01[4] in_diag_act
    input  logic                                 shutdown_all_i       ,// planned from fault_manager: global shutdown level
    input  logic [2:0]                           shutdown_hb_i        ,// planned from fault_manager: per-half-bridge shutdown
    input  logic [2:0]                           shutdown_hs_i        ,// planned from fault_manager: per-high-side shutdown
    input  logic [2:0]                           shutdown_ls_i        ,// planned from fault_manager: per-low-side shutdown
    input  logic [2:0]                           brake_hs_off_i       ,// from brake_ctrl: selected high sides forced off
    input  logic [2:0]                           brake_ls_on_i        ,// from brake_ctrl: selected low sides requested on
    output logic [2:0]                           gh_o                 ,// to dig_core/dig_top: {GH3,GH2,GH1} protected commands
    output logic [2:0]                           gl_o                 ,// to dig_core/dig_top: {GL3,GL2,GL1} protected commands
    output logic [2:0]                           gh_cmd_o             ,// planned to ddp_monitor: post-protection expected GH
    output logic [2:0]                           gl_cmd_o             ,// planned to ddp_monitor: post-protection expected GL
    output logic [2:0]                           hs_req_o             ,// planned to monitor_top: decoded HS request levels
    output logic [2:0]                           ls_req_o             ,// planned to monitor_top: decoded LS request levels
    output logic [2:0]                           hs_dt_ready_o        ,// to dig_core observability: HS dead-time ready levels
    output logic [2:0]                           ls_dt_ready_o        ,// to dig_core observability: LS dead-time ready levels
    output logic [2:0]                           shoot_through_o      ,// to dig_core observability: real-time double-on levels
    output logic [5:0]                           input_pattern_event_o // to monitor_top/Err_indiag[7:2]: one-clock set events
);

    logic       dt_bypass_q    ;
    logic       path_enable    ;
    logic [2:0] hs_dt_violation;
    logic [2:0] ls_dt_violation;
    logic [5:0] violation_level;

    // Common enable for all three half bridges. Every term has safe value 0.
    // shutdown_all_i is repeated in the per-side matrix for clarity at the
    // system boundary, but is collapsed here to keep the channel logic short.
    assign path_enable = output_stage_en_i & normal_mode_i & ena_i & inh_n_i & soff_n_i & ~shutdown_all_i;

    // Apply a single mode to all six gates. A write during operation
    // changes only the request, even during a fault or a PWM idle gap.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            dt_bypass_q <= #UDLY 1'b0;
        end else if (!output_stage_en_i) begin
            dt_bypass_q <= #UDLY dt_bypass_i;
        end else begin
            dt_bypass_q <= #UDLY dt_bypass_q;
        end
    end

    genvar phase;
    generate
        // Internal phase-vector order is [2:0] = {HB3, HB2, HB1}.
        // The same single-channel RTL is reused to keep delay and behavior
        // structurally equivalent among all three phases.
        for (phase = 0; phase < 3; phase = phase + 1) begin : g_half_bridge
            half_bridge_path #(
                .UDLY ( UDLY )
            ) u_half_bridge_path (
                .clk_i             ( clk_i                            ),
                .rst_n_i           ( rst_n_i                          ),
                .ih_n_i            ( ih_n_i            [phase]        ),
                .il_i              ( il_i              [phase]        ),
                .path_enable_i     ( path_enable & hb_enable_i[phase] ),
                .shutdown_hb_i     ( shutdown_hb_i     [phase]        ),
                .shutdown_hs_i     ( shutdown_hs_i     [phase]        ),
                .shutdown_ls_i     ( shutdown_ls_i     [phase]        ),
                .brake_hs_off_i    ( brake_hs_off_i    [phase]        ),
                .brake_ls_on_i     ( brake_ls_on_i     [phase]        ),
                .dt_bypass_i       ( dt_bypass_q                      ),
                .dt_hs_i           ( dt_hs_i                          ),
                .dt_ls_i           ( dt_ls_i                          ),
                .gh_o              ( gh_o              [phase]        ),
                .gl_o              ( gl_o              [phase]        ),
                .hs_req_o          ( hs_req_o          [phase]        ),
                .ls_req_o          ( ls_req_o          [phase]        ),
                .hs_dt_ready_o     ( hs_dt_ready_o     [phase]        ),
                .ls_dt_ready_o     ( ls_dt_ready_o     [phase]        ),
                .shoot_through_o   ( shoot_through_o   [phase]        ),
                .hs_dt_violation_o ( hs_dt_violation   [phase]        ),
                .ls_dt_violation_o ( ls_dt_violation   [phase]        )
            );
        end
    endgenerate

    // DDP expected commands must be observed after all digital protection,
    // not from raw IH/IL. Otherwise legal dead-time looks like a mismatch.
    assign gh_cmd_o = gh_o;
    assign gl_cmd_o = gl_o;

    // Err_indiag[7:2] order is {IH1, IH2, IH3, IL1, IL2, IL3}.
    // A shoot-through condition marks both affected pins; an early turn-on
    // request marks only the side that requested turn-on.
    assign violation_level[5] = shoot_through_o[0] | hs_dt_violation[0];
    assign violation_level[4] = shoot_through_o[1] | hs_dt_violation[1];
    assign violation_level[3] = shoot_through_o[2] | hs_dt_violation[2];
    assign violation_level[2] = shoot_through_o[0] | ls_dt_violation[0];
    assign violation_level[1] = shoot_through_o[1] | ls_dt_violation[1];
    assign violation_level[0] = shoot_through_o[2] | ls_dt_violation[2];

    input_pattern_monitor #(
        .UDLY          ( UDLY                ),
        .FILTER_CYCLES ( INPUT_FILTER_CYCLES )
    ) u_input_pattern_monitor (
        .clk_i             ( clk_i                 ),
        .rst_n_i           ( rst_n_i               ),
        .enable_i          ( input_diag_en_i       ),
        .violation_level_i ( violation_level       ),
        .violation_event_o ( input_pattern_event_o )
    );

endmodule
