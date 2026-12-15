/*=====================================================================
Project    : JWQ79803
File       : ddp_monitor.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Digital driving path monitor
Description: Compares protected gate commands with an independent digital
             boundary observation and filters persistent mismatch for the
             fixed DDP shutdown source without loading the GH/GL fast path.
=======================================================================*/
`timescale 1ns/10ps

module ddp_monitor #(
    parameter integer        UDLY          = 1     ,
    parameter logic   [15:0] FILTER_CYCLES = 16'd14
) (
    input  logic                                 clk_i        ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i      ,// from rst_gen: active-low reset
    input  logic                                 enable_i     ,// from monitor_top: normal output-stage operation
    input  logic [2:0]                           gh_cmd_i     ,// from gate_path: {GH3,GH2,GH1} expected
    input  logic [2:0]                           gl_cmd_i     ,// from gate_path: {GL3,GL2,GL1} expected
    input  logic [2:0]                           gh_obs_i     ,// from driver boundary: independent GH observation
    input  logic [2:0]                           gl_obs_i     ,// from driver boundary: independent GL observation
    output logic                                 fault_live_o ,// to monitor_top: DDP confirmed live
    output logic                                 fault_event_o // to monitor_top: DDP one-clock event
);

    logic mismatch;

    assign mismatch = |(gh_cmd_i ^ gh_obs_i) | |(gl_cmd_i ^ gl_obs_i);

    monitor_filter #(
        .UDLY          ( UDLY ),
        .COUNTER_WIDTH ( 16   )
    ) u_monitor_filter (
        .clk_i           ( clk_i         ),
        .rst_n_i         ( rst_n_i       ),
        .enable_i        ( enable_i      ),
        .sample_valid_i  ( 1'b1          ),
        .fault_i         ( mismatch      ),
        .filter_cycles_i ( FILTER_CYCLES ),
        .fault_live_o    ( fault_live_o  ),
        .fault_event_o   ( fault_event_o )
    );

endmodule
