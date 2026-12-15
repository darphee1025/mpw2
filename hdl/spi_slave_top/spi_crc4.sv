/*=====================================================================
Project    : JWQ79803
File       : spi_crc4.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : Combinational SPI CRC4 calculator
Description: Calculates MSB-first CRC4 over 20 protected bits using
             polynomial x^4+x+1 and initial value 4'b0100.
=======================================================================*/
`timescale 1ns/10ps

module spi_crc4 #(
    /* verilator lint_off UNUSEDPARAM */
    parameter integer UDLY = 1
    /* verilator lint_on UNUSEDPARAM */
) (
    input  logic [19:0]                          data_i,// from spi_sync: protected command/response payload, MSB first
    output logic [3:0]                           crc_o  // to spi_sync: combinational CRC4 result
);
    localparam logic [3:0] CRC_INIT = 4'b0100;
    localparam logic [3:0] CRC_TAPS = 4'b0011;

    integer     bit_idx ;
    logic [3:0] crc     ;
    logic       feedback;

    // Process the protected field MSB first. The XOR mask omits the implicit
    // x^4 term, matching the serial LFSR form of polynomial x^4+x+1.
    always_comb begin
        crc = CRC_INIT;
        for (bit_idx = 19; bit_idx >= 0; bit_idx = bit_idx - 1) begin
            feedback = data_i[bit_idx] ^ crc[3];
            if (feedback) begin
                crc = {crc[2:0], 1'b0} ^ CRC_TAPS;
            end else begin
                crc = {crc[2:0], 1'b0};
            end
        end
        crc_o = crc;
    end
endmodule
