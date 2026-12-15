/*=====================================================================
Project    : JWQ79803
File       : osf_monitor.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Six-channel output-stage feedback integration
Description: Applies identical blanking and filtering to three high-side and
             three low-side feedback channels while preserving internal
             {phase3,phase2,phase1} order for explicit top-level mapping.
=======================================================================*/
`timescale 1ns/10ps

module osf_monitor #(
    parameter integer        UDLY          = 1     ,
    parameter logic   [15:0] BLANK_CYCLES  = 16'd70,
    parameter logic   [15:0] FILTER_CYCLES = 16'd84
) (
    input  logic                                 clk_i           ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i         ,// from rst_gen: active-low reset
    input  logic                                 enable_i        ,// from monitor_top: OSF domain enable
    input  logic [2:0]                           hb_enable_i     ,// from mode/registers: {HB3,HB2,HB1}
    input  logic [2:0]                           gh_cmd_i        ,// from gate_path: {GH3,GH2,GH1}
    input  logic [2:0]                           gl_cmd_i        ,// from gate_path: {GL3,GL2,GL1}
    input  logic [2:0]                           hs_error_i      ,// from dig_core hsdrv_erfb: {HS3,HS2,HS1}
    input  logic [2:0]                           ls_error_i      ,// from dig_core lsdrv_erfb: {LS3,LS2,LS1}
    output logic [2:0]                           hs_fault_live_o ,// to monitor_top: {HS3,HS2,HS1}
    output logic [2:0]                           ls_fault_live_o ,// to monitor_top: {LS3,LS2,LS1}
    output logic [2:0]                           hs_fault_event_o,// to monitor_top: {HS3,HS2,HS1}
    output logic [2:0]                           ls_fault_event_o // to monitor_top: {LS3,LS2,LS1}
);

    genvar phase;
    generate
        for (phase = 0; phase < 3; phase = phase + 1) begin : g_osf_phase
            osf_channel #(
                .UDLY          ( UDLY          ),
                .BLANK_CYCLES  ( BLANK_CYCLES  ),
                .FILTER_CYCLES ( FILTER_CYCLES )
            ) u_osf_channel_hs (
                .clk_i         ( clk_i                         ),
                .rst_n_i       ( rst_n_i                       ),
                .enable_i      ( enable_i & hb_enable_i[phase] ),
                .command_i     ( gh_cmd_i           [phase]    ),
                .error_i       ( hs_error_i         [phase]    ),
                .fault_live_o  ( hs_fault_live_o    [phase]    ),
                .fault_event_o ( hs_fault_event_o   [phase]    )
            );

            osf_channel #(
                .UDLY          ( UDLY          ),
                .BLANK_CYCLES  ( BLANK_CYCLES  ),
                .FILTER_CYCLES ( FILTER_CYCLES )
            ) u_osf_channel_ls (
                .clk_i         ( clk_i                         ),
                .rst_n_i       ( rst_n_i                       ),
                .enable_i      ( enable_i & hb_enable_i[phase] ),
                .command_i     ( gl_cmd_i           [phase]    ),
                .error_i       ( ls_error_i         [phase]    ),
                .fault_live_o  ( ls_fault_live_o    [phase]    ),
                .fault_event_o ( ls_fault_event_o   [phase]    )
            );
        end
    endgenerate

endmodule
