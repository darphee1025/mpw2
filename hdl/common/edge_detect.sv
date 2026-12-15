/*=====================================================================
Project    : JWQ79803
File       : edge_detect.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Synchronous edge detector
Description: Generates one-cycle rising, falling, and any-edge indications.
=======================================================================*/
`timescale 1ns/10ps

module edge_detect (
    input  logic                                 clk_i ,
    input  logic                                 rst_ni,
    input  logic                                 sig_i ,
    output logic                                 rise_o,
    output logic                                 fall_o,
    output logic                                 edge_o
);
    logic sig_q;
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) sig_q <= 1'b0;
        else sig_q <= sig_i;
    end
    assign rise_o = sig_i & ~sig_q;
    assign fall_o = ~sig_i & sig_q;
    assign edge_o = sig_i ^ sig_q ;
endmodule
