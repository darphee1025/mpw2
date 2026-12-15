/*=====================================================================
Project    : JWQ79803
File       : clk_mux.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Clock multiplexer cell model
Description: Selects clk1 when clk1_sel is asserted, otherwise clk0.
=======================================================================*/
`timescale 1ns/10ps

module clk_mux (
    input  logic                                 clk0_i    ,
    input  logic                                 clk1_i    ,
    input  logic                                 clk1_sel_i,
    output logic                                 clk_o
);
    assign clk_o = clk1_sel_i ? clk1_i : clk0_i;
endmodule
