/*=====================================================================
Project    : ILB_OTP
File       : otp_vrruv_check.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : VRR undervoltage synchronization and LOAD qualification
Description: Synchronizes the external VRRUV status and wait enable,
             then qualifies LOAD after a continuous stable interval.
=======================================================================*/
`timescale 1ns/10ps

module otp_vrruv_check #(
    parameter integer UDLY        = 1       ,
    parameter integer CLK_FREQ_HZ = 28000000
)(
    input  logic                                 clk_i          ,// from otp_top: working clock
    input  logic                                 por_ni         ,// from otp_top: active-low asynchronous reset
    input  logic                                 vrruv_i        ,// from analog: active-high VRR undervoltage
    input  logic                                 wait_en_i      ,// from system: enable stable-time qualification
    output logic                                 load_ready_o   ,// to otp_top: LOAD startup qualification
    output logic                                 load_uv_o       // to otp_top: enabled synchronized undervoltage
);
    // Divide before scaling: ceil(1.5 * CLK_FREQ_HZ / 10000).
    // Quotient/remainder arithmetic avoids wide multiplication and rounding loss.
    localparam integer FREQ_QUOTIENT  =  CLK_FREQ_HZ / 20000;
    localparam integer FREQ_REMAINDER =  CLK_FREQ_HZ % 20000;
    localparam integer C_POR_WAIT     = (3 * FREQ_QUOTIENT) + ((3 * FREQ_REMAINDER + 19999) / 20000);
    localparam integer PRESCALE       = (C_POR_WAIT < 100) ? 1 : 100;
    localparam integer FULL_GROUPS    =  C_POR_WAIT / PRESCALE;
    localparam integer LAST_GROUP     =  C_POR_WAIT % PRESCALE;
    localparam integer PRE_W          = (PRESCALE    > 1) ? $clog2(PRESCALE) : 1;
    localparam integer GROUP_W        = (FULL_GROUPS > 1) ? $clog2(FULL_GROUPS + 1) : 1;

    logic                 uv_meta_q       ;
    logic                 uv_sync_q       ;
    logic                 wait_meta_q     ;
    logic                 wait_sync_q     ;
    logic [PRE_W-1:0]     prescale_q      ;
    logic [GROUP_W-1:0]   group_q         ;
    wire                  stable_done     ;
    wire                  group_terminal  ;

    assign group_terminal = (prescale_q == PRE_W'(PRESCALE - 1));
    assign stable_done    = (group_q    == GROUP_W'(FULL_GROUPS)) &&
                            (prescale_q == PRE_W'(LAST_GROUP));

    // Capture analog undervoltage before the synchronous qualification stage.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            uv_meta_q <= #UDLY 1'b1;
        end else begin
            uv_meta_q <= #UDLY vrruv_i;
        end
    end

    // Default to undervoltage until both synchronizer stages have settled.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            uv_sync_q <= #UDLY 1'b1;
        end else begin
            uv_sync_q <= #UDLY uv_meta_q;
        end
    end

    // Capture the external choice of VRRUV qualification.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            wait_meta_q <= #UDLY 1'b1;
        end else begin
            wait_meta_q <= #UDLY wait_en_i;
        end
    end

    // Default to enabled qualification while its synchronizer settles.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            wait_sync_q <= #UDLY 1'b1;
        end else begin
            wait_sync_q <= #UDLY wait_meta_q;
        end
    end

    // Prescaler and group counter restart together on each sampled undervoltage.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            prescale_q <= #UDLY '0;
        end else if (uv_sync_q) begin
            prescale_q <= #UDLY '0;
        end else if (!stable_done) begin
            if (group_terminal) 
                prescale_q <= #UDLY '0;
            else prescale_q <= #UDLY 
                prescale_q + 1'b1;
        end
    end

    // Retain the elapsed full groups until the complete interval has passed.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            group_q <= #UDLY '0;
        end else if (uv_sync_q) begin
            group_q <= #UDLY '0;
        end else if (!stable_done && group_terminal) begin
            group_q <= #UDLY group_q + 1'b1;
        end
    end

    assign load_uv_o    =   wait_sync_q && uv_sync_q;
    assign load_ready_o = (!wait_sync_q) || ((!uv_sync_q) && stable_done);
endmodule
