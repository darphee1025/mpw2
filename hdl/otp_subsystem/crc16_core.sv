/*=====================================================================
Project    : JWQ79825
File       : crc16_core.sv
Author     : dfxiao
Date       : 2026-10-28
Function   : 32-bit sequential CRC16 MODBUS accumulator
Description: Generator: gen_crc_ai, verilog 32 16 8005 crc16_core.
=======================================================================*/
`timescale 1ns/10ps

module crc16_core #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i                 ,// from IP clock: accumulate on rising edge
    input  logic                                 rst_n_i               ,// from IP reset: active-low asynchronous reset to 0xFFFF
    input  logic                                 sync_reset_i          ,// from CRC controller: active-high synchronous initialization
    input  logic                                 crc_en_i              ,// from controller: level enable, one full word per active edge
    input  logic [31:0]                          data_i                ,// from data scheduler: low byte first, each byte LSB first
    output logic [15:0]                          crc_o                  // to CRC checker: accumulated MODBUS state, no final XOR
);

    logic [15:0] crc_q;
    logic [15:0] crc_next;

    // Direct parallel MODBUS equations; inputs and outputs need no preprocessing.
    assign crc_next[ 0] = crc_q[15] ^ crc_q[14] ^ crc_q[13] ^ crc_q[12] ^ crc_q[11] ^ crc_q[10] ^ crc_q[9] ^ crc_q[8] ^ crc_q[7] ^ crc_q[6] ^ crc_q[5] ^ crc_q[2] ^ crc_q[1] ^ crc_q[0] ^ data_i[31] ^ data_i[30] ^ data_i[29] ^ data_i[28] ^ data_i[27] ^ data_i[26] ^ data_i[25] ^ data_i[24] ^ data_i[23] ^ data_i[22] ^ data_i[21] ^ data_i[20] ^ data_i[19] ^ data_i[17] ^ data_i[16] ^ data_i[15] ^ data_i[14] ^ data_i[13] ^ data_i[12] ^ data_i[11] ^ data_i[10] ^ data_i[9] ^ data_i[8] ^ data_i[7] ^ data_i[6] ^ data_i[5] ^ data_i[2] ^ data_i[1] ^ data_i[0];
    assign crc_next[ 1] = crc_q[5] ^ crc_q[3] ^ data_i[19] ^ data_i[18] ^ data_i[5] ^ data_i[3];
    assign crc_next[ 2] = crc_q[6] ^ crc_q[4] ^ data_i[20] ^ data_i[19] ^ data_i[6] ^ data_i[4];
    assign crc_next[ 3] = crc_q[7] ^ crc_q[5] ^ data_i[21] ^ data_i[20] ^ data_i[7] ^ data_i[5];
    assign crc_next[ 4] = crc_q[8] ^ crc_q[6] ^ data_i[22] ^ data_i[21] ^ data_i[8] ^ data_i[6];
    assign crc_next[ 5] = crc_q[9] ^ crc_q[7] ^ data_i[23] ^ data_i[22] ^ data_i[9] ^ data_i[7];
    assign crc_next[ 6] = crc_q[10] ^ crc_q[8] ^ data_i[24] ^ data_i[23] ^ data_i[10] ^ data_i[8];
    assign crc_next[ 7] = crc_q[11] ^ crc_q[9] ^ data_i[25] ^ data_i[24] ^ data_i[11] ^ data_i[9];
    assign crc_next[ 8] = crc_q[12] ^ crc_q[10] ^ data_i[26] ^ data_i[25] ^ data_i[12] ^ data_i[10];
    assign crc_next[ 9] = crc_q[13] ^ crc_q[11] ^ data_i[27] ^ data_i[26] ^ data_i[13] ^ data_i[11];
    assign crc_next[10] = crc_q[14] ^ crc_q[12] ^ crc_q[0] ^ data_i[28] ^ data_i[27] ^ data_i[14] ^ data_i[12] ^ data_i[0];
    assign crc_next[11] = crc_q[15] ^ crc_q[13] ^ crc_q[1] ^ crc_q[0] ^ data_i[29] ^ data_i[28] ^ data_i[15] ^ data_i[13] ^ data_i[1] ^ data_i[0];
    assign crc_next[12] = crc_q[14] ^ crc_q[2] ^ crc_q[1] ^ crc_q[0] ^ data_i[30] ^ data_i[29] ^ data_i[16] ^ data_i[14] ^ data_i[2] ^ data_i[1] ^ data_i[0];
    assign crc_next[13] = crc_q[15] ^ crc_q[3] ^ crc_q[2] ^ crc_q[1] ^ crc_q[0] ^ data_i[31] ^ data_i[30] ^ data_i[17] ^ data_i[15] ^ data_i[3] ^ data_i[2] ^ data_i[1] ^ data_i[0];
    assign crc_next[14] = crc_q[15] ^ crc_q[14] ^ crc_q[13] ^ crc_q[12] ^ crc_q[11] ^ crc_q[10] ^ crc_q[9] ^ crc_q[8] ^ crc_q[7] ^ crc_q[6] ^ crc_q[5] ^ crc_q[4] ^ crc_q[3] ^ crc_q[0] ^ data_i[30] ^ data_i[29] ^ data_i[28] ^ data_i[27] ^ data_i[26] ^ data_i[25] ^ data_i[24] ^ data_i[23] ^ data_i[22] ^ data_i[21] ^ data_i[20] ^ data_i[19] ^ data_i[18] ^ data_i[17] ^ data_i[15] ^ data_i[14] ^ data_i[13] ^ data_i[12] ^ data_i[11] ^ data_i[10] ^ data_i[9] ^ data_i[8] ^ data_i[7] ^ data_i[6] ^ data_i[5] ^ data_i[4] ^ data_i[3] ^ data_i[0];
    assign crc_next[15] = crc_q[15] ^ crc_q[14] ^ crc_q[13] ^ crc_q[12] ^ crc_q[11] ^ crc_q[10] ^ crc_q[9] ^ crc_q[8] ^ crc_q[7] ^ crc_q[6] ^ crc_q[5] ^ crc_q[4] ^ crc_q[1] ^ crc_q[0] ^ data_i[31] ^ data_i[30] ^ data_i[29] ^ data_i[28] ^ data_i[27] ^ data_i[26] ^ data_i[25] ^ data_i[24] ^ data_i[23] ^ data_i[22] ^ data_i[21] ^ data_i[20] ^ data_i[19] ^ data_i[18] ^ data_i[16] ^ data_i[15] ^ data_i[14] ^ data_i[13] ^ data_i[12] ^ data_i[11] ^ data_i[10] ^ data_i[9] ^ data_i[8] ^ data_i[7] ^ data_i[6] ^ data_i[5] ^ data_i[4] ^ data_i[1] ^ data_i[0];

    assign crc_o = crc_q;

    // Hold the running state across disabled cycles; reset begins an independent message.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            crc_q <= #UDLY 16'hFFFF;
        end else if (sync_reset_i) begin
            crc_q <= #UDLY 16'hFFFF;
        end else if (crc_en_i) begin
            crc_q <= #UDLY crc_next;
        end else begin
            crc_q <= #UDLY crc_q;
        end
    end

endmodule : crc16_core
