/*=====================================================================
Project    : JWQ79803
File       : valid_ready_slice.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : One-entry valid-ready pipeline slice
Description: Buffers one transfer while preserving ready/valid backpressure.
=======================================================================*/
`timescale 1ns/10ps

module valid_ready_slice #(
    parameter int unsigned WIDTH = 8
) (
    input  logic                                 clk_i      ,
    input  logic                                 rst_ni     ,
    input  logic                                 clr_i      ,
    input  logic [WIDTH-1:0]                     in_data_i  ,
    input  logic                                 in_valid_i ,
    output logic                                 in_ready_o ,
    output logic [WIDTH-1:0]                     out_data_o ,
    output logic                                 out_valid_o,
    input  logic                                 out_ready_i
);
    logic [WIDTH-1:0] data_q    ;
    logic             valid_q   ;
    logic             accept_in ;
    logic             accept_out;
    assign in_ready_o  = !valid_q || out_ready_i   ;
    assign accept_in   = in_valid_i && in_ready_o  ;
    assign accept_out  = out_valid_o && out_ready_i;
    assign out_data_o  = data_q                    ;
    assign out_valid_o = valid_q                   ;
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) valid_q <= 1'b0;
        else if (clr_i) valid_q <= 1'b0;
        else if (accept_in) valid_q <= 1'b1;
        else if (accept_out) valid_q <= 1'b0;
    end
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) data_q <= '0;
        else if (clr_i) data_q <= '0;
        else if (accept_in) data_q <= in_data_i;
    end
endmodule
