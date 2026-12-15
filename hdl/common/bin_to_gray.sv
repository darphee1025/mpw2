/*=====================================================================
Project    : JWQ79803
File       : bin_to_gray.sv
Author     : dfxiao
Date       : 2026-07-13
Function   : Binary-to-Gray converter
Description: Combinational conversion of a parameterized binary vector for
             safe transfer of a monotonically changing counter across CDC.
=======================================================================*/
`timescale 1ns/10ps

module bin_to_gray #(
    parameter int unsigned WIDTH = 8
) (
    input  logic [WIDTH-1:0]                     bin_i ,
    output logic [WIDTH-1:0]                     gray_o
);

    assign gray_o = (bin_i >> 1) ^ bin_i;

endmodule
