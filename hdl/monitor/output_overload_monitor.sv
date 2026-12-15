/*=====================================================================
Project    : JWQ79803
File       : output_overload_monitor.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Digital output pad overload monitor
Description: Synchronizes ERR, MISO and PFB overload feedback, reports five
             independent status channels and requests immediate logical pad
             disable independently of configurable bridge fault behavior.
=======================================================================*/
`timescale 1ns/10ps

module output_overload_monitor #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk_i        ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i      ,// from rst_gen: active-low reset
    input  logic [4:0]                           feedback_i   ,// from dig_core: {PFB3,PFB2,PFB1,MISO,ERR}
    output logic [4:0]                           fault_live_o ,// to monitor_top: synchronized overload levels
    output logic [4:0]                           fault_event_o,// to monitor_top: one-clock overload events
    output logic [4:0]                           disable_req_o // to fault_manager: pad-disable requests
);

    logic [4:0] feedback_sync1;
    logic [4:0] feedback_sync2;
    logic [4:0] feedback_prev ;

    // First CDC stage captures asynchronous pad protection feedback.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            feedback_sync1 <= #UDLY '0;
        end else begin
            feedback_sync1 <= #UDLY feedback_i;
        end
    end

    // Second CDC stage supplies stable software and action status.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            feedback_sync2 <= #UDLY '0;
        end else begin
            feedback_sync2 <= #UDLY feedback_sync1;
        end
    end

    // Previous state is retained solely to form a one-clock set event.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            feedback_prev <= #UDLY '0;
        end else begin
            feedback_prev <= #UDLY feedback_sync2;
        end
    end

    // Each output pad reports its own first confirmed overload assertion.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            fault_event_o <= #UDLY '0;
        end else begin
            fault_event_o <= #UDLY feedback_sync2 & ~feedback_prev;
        end
    end

    assign fault_live_o  = feedback_sync2;
    assign disable_req_o = feedback_sync2;

endmodule
