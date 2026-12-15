/*=====================================================================
Project    : JWQ79803
File       : scd_channel.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Single-FET short-circuit monitor channel
Description: Blanks turn-on transients, samples only valid comparator results,
             and filters persistent short-circuit indication. This diagnostic
             confirmation path is independent from any analog fast trip.
=======================================================================*/
`timescale 1ns/10ps

module scd_channel #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk_i          ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i        ,// from rst_gen: active-low reset
    input  logic                                 enable_i       ,// from scd_monitor: channel enabled and threshold legal
    input  logic                                 fet_on_i       ,// from gate_path: protected FET request level
    input  logic                                 compare_i      ,// from adc_subsystem: threshold exceeded level
    input  logic                                 compare_valid_i,// from adc_subsystem: comparison sample valid
    input  logic [15:0]                          blank_cycles_i ,// from SCD timing decode: turn-on blank cycles
    input  logic [15:0]                          filter_cycles_i,// from SCD timing decode: persistent bad samples
    output logic                                 fault_live_o   ,// to scd_monitor: confirmed channel live
    output logic                                 fault_event_o   // to scd_monitor: one-clock channel event
);

    logic [15:0] blank_cnt ;
    logic        blank_done;

    assign blank_done = (blank_cycles_i <= 1) | (blank_cnt >= blank_cycles_i);

    // A new FET off interval resets blanking for the next turn-on cycle.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            blank_cnt <= #UDLY '0;
        end else if (!enable_i | !fet_on_i) begin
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
        .clk_i           ( clk_i                            ),
        .rst_n_i         ( rst_n_i                          ),
        .enable_i        ( enable_i & fet_on_i & blank_done ),
        .sample_valid_i  ( compare_valid_i                  ),
        .fault_i         ( compare_i                        ),
        .filter_cycles_i ( filter_cycles_i                  ),
        .fault_live_o    ( fault_live_o                     ),
        .fault_event_o   ( fault_event_o                    )
    );

endmodule
