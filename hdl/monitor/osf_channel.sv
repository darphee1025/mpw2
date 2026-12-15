/*=====================================================================
Project    : JWQ79803
File       : osf_channel.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Single output-stage feedback monitor channel
Description: Starts a blanking interval on command changes, then confirms a
             persistent output-stage feedback error. The channel is a side
             path and cannot modify its observed command.
=======================================================================*/
`timescale 1ns/10ps

module osf_channel #(
    parameter integer        UDLY          = 1     ,
    parameter logic   [15:0] BLANK_CYCLES  = 16'd70,
    parameter logic   [15:0] FILTER_CYCLES = 16'd84
) (
    input  logic                                 clk_i        ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i      ,// from rst_gen: active-low reset
    input  logic                                 enable_i     ,// from osf_monitor: channel monitor enable
    input  logic                                 command_i    ,// from gate_path: protected command level
    input  logic                                 error_i      ,// from analog output stage: feedback error level
    output logic                                 fault_live_o ,// to osf_monitor: confirmed channel live
    output logic                                 fault_event_o // to osf_monitor: one-clock channel event
);

    logic        command_q      ;
    logic [15:0] blank_cnt      ;
    logic        command_changed;
    logic        blank_done     ;

    assign command_changed = command_i ^ command_q                            ;
    assign blank_done      = (BLANK_CYCLES <= 1) | (blank_cnt >= BLANK_CYCLES);

    // Retains the previous protected command solely to detect a new transition.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            command_q <= #UDLY 1'b0;
        end else begin
            command_q <= #UDLY command_i;
        end
    end

    // Suppresses expected output-stage settling after every command transition.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            blank_cnt <= #UDLY '0;
        end else if (!enable_i | command_changed) begin
            blank_cnt <= #UDLY '0;
        end else if (!blank_done) begin
            blank_cnt <= #UDLY blank_cnt + 1'b1;
        end else begin
            blank_cnt <= #UDLY blank_cnt;
        end
    end

    monitor_filter #(
        .UDLY          ( UDLY ),
        .COUNTER_WIDTH ( 16   )
    ) u_monitor_filter (
        .clk_i           ( clk_i                 ),
        .rst_n_i         ( rst_n_i               ),
        .enable_i        ( enable_i & blank_done ),
        .sample_valid_i  ( 1'b1                  ),
        .fault_i         ( error_i               ),
        .filter_cycles_i ( FILTER_CYCLES         ),
        .fault_live_o    ( fault_live_o          ),
        .fault_event_o   ( fault_event_o         )
    );

endmodule
