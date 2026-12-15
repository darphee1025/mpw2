/*=====================================================================
Project    : JWQ79803
File       : gray_to_bin.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Gray-to-binary converter
Description: Combinational conversion of a parameterized Gray-code vector.
=======================================================================*/
`timescale 1ns/10ps

module gray_to_bin #(
    parameter int unsigned WIDTH = 8
) (
    input  logic [WIDTH-1:0]                     gray_i,
    output logic [WIDTH-1:0]                     bin_o
);
    always_comb begin
        bin_o[WIDTH-1] = gray_i[WIDTH-1];
        for (int unsigned i = WIDTH - 1; i > 0; i--) bin_o[i-1] = bin_o[i] ^ gray_i[i-1];
    end
endmodule
