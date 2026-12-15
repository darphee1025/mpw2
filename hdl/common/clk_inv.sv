/*=====================================================================
Project    : JWQ79803
File       : clk_inv.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Clock inverter cell model
Description: Behavioral clock inverter for RTL integration.
=======================================================================*/
`timescale 1ns/10ps

module clk_inv (
    input  logic                                 clk_i,
    output logic                                 clk_o
);
    assign clk_o = ~clk_i;
endmodule
