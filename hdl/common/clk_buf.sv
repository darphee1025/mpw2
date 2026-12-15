/*=====================================================================
Project    : JWQ79803
File       : clk_buf.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Clock buffer cell model
Description: Behavioral clock buffer for RTL integration.
=======================================================================*/
`timescale 1ns/10ps

module clk_buf (
    input  logic                                 clk_i,
    output logic                                 clk_o
);
    assign clk_o = clk_i;
endmodule
