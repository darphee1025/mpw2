/*=====================================================================
Project    : JWQ79803
File       : cdc_pulse.sv
Author     : dfxiao
Date       : 2026-08-17
Function   : Toggle-based clock-domain pulse transfer
Description: Transfers a source-domain pulse into a one-cycle destination
             pulse through synchronized request and acknowledgement toggles.
=======================================================================*/
`timescale 1ns/10ps

module cdc_pulse #(
    parameter UDLY = 1'b1
) (
    //clock a domain
    input  logic                                 i_aclk  ,
    input  logic                                 i_arst_n,
    input  logic                                 i_a     ,
    //output logic                                 o_hand_over,
    //clock b domain
    input  logic                                 i_bclk  ,
    input  logic                                 i_brst_n,
    output logic                                 o_b
);

    localparam SYNC_HIER = 2            ;
    localparam REG_NUM   = SYNC_HIER + 1;

    //----------reg-------------
    logic [REG_NUM-1:0] ack_syn, req_syn;
    logic               req_a, ack_b    ;

    //====================aclk domain================

    always_ff @(posedge i_aclk, negedge i_arst_n) begin
        if (!i_arst_n) req_a <= #UDLY 1'b0;
        else if (i_a) req_a <= #UDLY ~req_a;
    end

    always_ff @(posedge i_aclk, negedge i_arst_n) begin
        if (!i_arst_n) ack_syn <= #UDLY '0;
        else ack_syn <= #UDLY{ack_syn[REG_NUM-2:0], ack_b};
    end

    //always_comb begin
    //    o_hand_over = ack_syn[REG_NUM-1] ^ ack_syn[REG_NUM-2];
    //end

    //====================bclk domain================
    always_ff @(posedge i_bclk, negedge i_brst_n) begin
        if (!i_brst_n) req_syn <= #UDLY '0;
        else req_syn <= #UDLY{req_syn[REG_NUM-2:0], req_a};
    end

    always_comb begin
        o_b = req_syn[REG_NUM-1] ^ req_syn[REG_NUM-2];
    end

    always_ff @(posedge i_bclk, negedge i_brst_n) begin
        if (!i_brst_n) ack_b <= #UDLY 1'b0;
        else if (o_b) ack_b <= #UDLY ~ack_b;
    end

endmodule
