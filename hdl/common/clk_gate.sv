/*=====================================================================
Project    : JWQ79803
File       : clk_gate.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Glitch-free clock gate cell model
Description: Latches functional or test enable while the clock is low.
=======================================================================*/
`timescale 1ns/10ps

module clk_gate (
    input  logic                                 clk_i    ,
    input  logic                                 en_i     ,
    input  logic                                 test_en_i,
    output logic                                 clk_o
);
    logic en_latched;
    always_latch begin
        if (!clk_i) en_latched = en_i | test_en_i;
    end
    assign clk_o = clk_i & en_latched;
endmodule
