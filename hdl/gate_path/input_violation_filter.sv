/*=====================================================================
Project    : JWQ79803
File       : input_violation_filter.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : Single-channel input-violation filter
Description: Counts a continuously active diagnostic violation and emits
             one clock event when the filter time is reached. This module
             is a diagnostic side path and never controls GH/GL.
=======================================================================*/
`timescale 1ns/10ps

module input_violation_filter #(
    parameter integer UDLY = 1,
    // 21 clocks at 28 MHz are approximately 750 ns.
    parameter logic   [7:0] FILTER_CYCLES = 8'd21
) (
    input  logic                                 clk_i            ,// from input_pattern_monitor: 28 MHz diagnostic clock
    input  logic                                 rst_n_i          ,// from input_pattern_monitor: active-low reset
    input  logic                                 enable_i         ,// from registers 0x01[4] in_diag_act
    input  logic                                 violation_i      ,// from input_pattern_monitor: one violation level
    output logic                                 violation_event_o // to input_pattern_monitor: one-clock set event
);

    logic [7:0] violation_cnt;
    logic [7:0] filter_last  ;
    logic       filter_done  ;

    // For FILTER_CYCLES=21, the event is asserted when the previous count
    // is 20, which is the 21st consecutive sampled violation.
    assign filter_last = FILTER_CYCLES - 1'b1                                   ;
    assign filter_done = enable_i & violation_i & (violation_cnt == filter_last);

    // Counter block: count only while the same violation remains active.
    // The counter stops at FILTER_CYCLES, so one continuous violation can
    // generate only one event. Recovery clears the counter and rearms it.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            violation_cnt <= #UDLY 8'd0;
        end else if (!enable_i || !violation_i) begin
            violation_cnt <= #UDLY 8'd0;
        end else if (violation_cnt < FILTER_CYCLES) begin
            violation_cnt <= #UDLY violation_cnt + 1'b1;
        end
    end

    // Event block: register filter_done for exactly one clock. Sticky and
    // read-clear behavior are intentionally handled by the register block.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            violation_event_o <= #UDLY 1'b0;
        end else begin
            violation_event_o <= #UDLY filter_done;
        end
    end

endmodule
