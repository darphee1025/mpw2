/*=====================================================================
Project    : JWQ79803_MPW
File       : startup_ctrl.sv
Author     : dfxiao
Date       : 2026-12-10
Function   : Startup completion and LBIST request
Description: Waits for the OTP load attempt, requests optional LBIST once,
             and retains startup completion after LBIST recovery. CRC and
             LBIST results are reported separately and do not block release.
=======================================================================*/
`timescale 1ns/10ps

module startup_ctrl #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i              ,// from cru: startup clock
    input  logic                                 rst_n_i            ,// from cru: startup-domain reset, active low
    input  logic                                 otp_load_done_i    ,// from otp_top: POR load attempt completed, sticky level
    input  logic                                 lbist_enable_i     ,// planned from startup-domain OTP configuration: LBIST enable
    input  logic                                 lbist_recover_i    ,// from lbist_ctrl: recovery complete pulse
    output logic                                 lbist_start_o      ,// to lbist_ctrl: one-clock startup request
    output logic                                 startup_done_o      // to cru: startup completed, sticky until startup reset
);
    logic decision_made_q;
    logic lbist_pending_q;

    // Decide once per startup-domain reset, regardless of CRC status.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            decision_made_q <= #UDLY 1'b0;
        end else if (otp_load_done_i) begin
            decision_made_q <= #UDLY 1'b1;
        end
    end

    // Remember that this startup actually requested LBIST until recovery.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            lbist_pending_q <= #UDLY 1'b0;
        end else if ((!decision_made_q) && otp_load_done_i) begin
            lbist_pending_q <= #UDLY lbist_enable_i;
        end else if (lbist_pending_q && lbist_recover_i) begin
            lbist_pending_q <= #UDLY 1'b0;
        end
    end

    // Generate a single request; lbist_ctrl retains its own execution state.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            lbist_start_o <= #UDLY 1'b0;
        end else begin
            lbist_start_o <= #UDLY ((!decision_made_q) && otp_load_done_i && lbist_enable_i);
        end
    end

    // A skipped LBIST or a completed recovery permits core reset release.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            startup_done_o <= #UDLY 1'b0;
        end else if (((!decision_made_q) && otp_load_done_i && (!lbist_enable_i)) ||
                     (lbist_pending_q && lbist_recover_i)) begin
            startup_done_o <= #UDLY 1'b1;
        end
    end
endmodule
