/*=====================================================================
Project    : JWQ79803
File       : spi_crc3.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : Combinational SPI CRC3 calculator
Description: Calculates MSB-first CRC3 over 21 protected bits using
             polynomial x^3+x+1 and initial value 3'b100.
=======================================================================*/
`timescale 1ns/10ps

module spi_crc3 #(
    /* verilator lint_off UNUSEDPARAM */
    parameter integer UDLY = 1
    /* verilator lint_on UNUSEDPARAM */
) (
    input  logic [20:0]                          data_i,// from spi_sync: protected command/response payload, MSB first
    output logic [2:0]                           crc_o  // to spi_sync: combinational CRC3 result
);
    // Parallel expansion of the MSB-first, 21-bit CRC3 with initial 3'b100.
    logic [2:0]  lfsr_q ;
    logic [2:0]  lfsr_c ;
    logic [20:0] data_in;

    assign data_in = data_i;
    assign lfsr_q  = 3'b100;

    always_comb begin
        lfsr_c[0] = lfsr_q[0] ^ data_in[0]  ^ data_in[2]  ^ data_in[3]  ^ data_in[4]
                              ^ data_in[7]  ^ data_in[9]  ^ data_in[10] ^ data_in[11]
                              ^ data_in[14] ^ data_in[16] ^ data_in[17] ^ data_in[18];
        lfsr_c[1] = lfsr_q[1] ^ data_in[0]  ^ data_in[1]  ^ data_in[2]  ^ data_in[5]
                              ^ data_in[7]  ^ data_in[8]  ^ data_in[9]  ^ data_in[12]
                              ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[19];
        lfsr_c[2] = lfsr_q[2] ^ data_in[1]  ^ data_in[2]  ^ data_in[3]  ^ data_in[6]
                              ^ data_in[8]  ^ data_in[9]  ^ data_in[10] ^ data_in[13]
                              ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20];
        crc_o = lfsr_c;
    end

endmodule
