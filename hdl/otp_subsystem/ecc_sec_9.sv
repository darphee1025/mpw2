/*=====================================================================
Project    : JWQ79825
File       : ecc_sec_9.sv
Author     : dfxiao
Date       : 2026-10-28
Function   : Parameterized combinational nine-parity-bit SEC decoder
Description: Shortened even-parity Hamming code with nine parity columns.
             DATA_WIDTH is 1..487 (default 167). ecc_code_i[p] has column
             2**p; payload bits use increasing non-power-of-two columns.
             Corrects a single payload or parity bit. No DED guarantee:
             multiple errors can alias a single-bit syndrome. Physical OTP
             placement and byte packing belong to the caller.
=======================================================================*/
`timescale 1ns/10ps

module ecc_sec_9 #(
    /* verilator lint_off UNUSEDPARAM */
    parameter integer UDLY       = 1,
    /* verilator lint_on UNUSEDPARAM */
    parameter integer DATA_WIDTH = 167
)(
    input  logic [DATA_WIDTH-1:0]                ecc_data_i            ,// from raw buffer unpacker: payload excluding ECC and CRC
    input  logic [8:0]                           ecc_code_i            ,// from raw buffer unpacker: parity bits 0 through 8
    output logic [DATA_WIDTH-1:0]                ecc_data_out_o        ,// to data consumer: single-bit-corrected payload
    output logic [8:0]                           ecc_code_o            ,// to codeword repacker: single-bit-corrected parity
    output logic                                 ecc_corrected_o        // to status: combinational single-bit correction indication, not DED
);

    logic [8:0]            syndrome;
    logic [DATA_WIDTH-1:0] data_flip;
    logic [8:0]            code_flip;

    // Map payload index to an increasing Hamming column, skipping parity powers of two.
    function automatic integer data_position(input integer data_index);
        integer position;
        begin
            position = data_index + 1;
            for (integer parity = 0; parity < 9; parity = parity + 1) begin
                position = position + ((position >= (1 << parity)) ? 1 : 0);
            end
            data_position = position;
        end
    endfunction

    // Constant masks make each syndrome bit a parallel reduction XOR at synthesis.
    function automatic logic [DATA_WIDTH-1:0] parity_mask(input integer parity_index);
        begin
            for (integer data_index = 0; data_index < DATA_WIDTH; data_index = data_index + 1) begin
                parity_mask[data_index] = 1'((data_position(data_index) >> parity_index) & 1);
            end
        end
    endfunction

    generate
        for (genvar parity = 0; parity < 9; parity = parity + 1) begin : gen_parity
            localparam logic [DATA_WIDTH-1:0] MASK   = parity_mask(parity);
            localparam logic [8:0]            COLUMN = 9'(1 << parity);
            assign syndrome[parity]   = (^(ecc_data_i & MASK)) ^ ecc_code_i[parity];
            assign code_flip[parity]  = (syndrome == COLUMN);
            assign ecc_code_o[parity] = ecc_code_i[parity] ^ code_flip[parity];
        end
        for (genvar data_index = 0; data_index < DATA_WIDTH; data_index = data_index + 1) begin : gen_data
            localparam logic [8:0] COLUMN = 9'(data_position(data_index));
            assign data_flip[data_index]      = (syndrome == COLUMN);
            assign ecc_data_out_o[data_index] = ecc_data_i[data_index] ^ data_flip[data_index];
        end
    endgenerate

    assign ecc_corrected_o = (|data_flip) | (|code_flip);

    `ifdef RTL_SIM
    // Parameter legality is a simulation/elaboration check, not datapath logic.
    initial begin
        assert ((DATA_WIDTH >= 1) && (DATA_WIDTH <= 487))
            else $fatal(1, "ecc_sec_9 DATA_WIDTH must be within 1..487");
    end
    `endif

endmodule : ecc_sec_9
