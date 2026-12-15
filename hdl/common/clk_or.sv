/*=====================================================================
Project    : JWQ79803
File       : clk_or.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Clock OR cell model
Description: Behavioral clock OR model for RTL integration.
=======================================================================*/
`timescale 1ns/10ps

module clk_or (
    input  logic                                 clk_a_i,
    input  logic                                 clk_b_i,
    output logic                                 clk_o
);
    assign clk_o = clk_a_i | clk_b_i;
endmodule
