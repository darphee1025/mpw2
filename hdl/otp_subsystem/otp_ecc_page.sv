/*=====================================================================
Project    : ILB_OTP
File       : otp_ecc_page.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : One-page SEC correction and ECC bypass
Description: Corrects three payload blocks and their parity bits before
             assembling the original byte layout for the CRC checker.
=======================================================================*/
`timescale 1ns/10ps

module otp_ecc_page #(
    parameter integer UDLY = 1
)(
    input  logic [1023:0]                        raw_i                 ,// from otp_ecc_crc: INFO and page bytes
    input  logic                                 ecc_disable_i         ,// from otp_ecc_crc: bypass SEC decoding
    output logic [1023:0]                        corrected_o           ,// to otp_ecc_crc: corrected physical layout
    output logic [2:0]                           corrected_flag_o       // to otp_ecc_crc: per block correction
);
    wire  [319:0]  data0          ;
    wire  [319:0]  data1          ;
    wire  [327:0]  data2          ;
    wire  [8:0]    code0          ;
    wire  [8:0]    code1          ;
    wire  [8:0]    code2          ;
    wire  [2:0]    corrected_flag ;
    logic [1023:0] corrected      ;

    wire [8:0] raw_code0;
    wire [8:0] raw_code1;
    wire [8:0] raw_code2;

    assign raw_code0 = {raw_i[8*125],   raw_i[8*122 +: 8]};
    assign raw_code1 = {raw_i[8*125+1], raw_i[8*123 +: 8]};
    assign raw_code2 = {raw_i[8*125+2], raw_i[8*124 +: 8]};

    ecc_sec_9 #(
        .UDLY       ( UDLY ),
        .DATA_WIDTH ( 320  )
    ) u_ecc_sec_9_0 (
        .ecc_data_i      ( raw_i          [8 +: 320]        ),
        .ecc_code_i      ( raw_code0                        ),
        .ecc_data_out_o  ( data0                            ),
        .ecc_code_o      ( code0                            ),
        .ecc_corrected_o ( corrected_flag [0]               )
    );
    ecc_sec_9 #(
        .UDLY       ( UDLY ),
        .DATA_WIDTH ( 320  )
    ) u_ecc_sec_9_1 (
        .ecc_data_i      ( raw_i          [8*41 +: 320]     ),
        .ecc_code_i      ( raw_code1                        ),
        .ecc_data_out_o  ( data1                            ),
        .ecc_code_o      ( code1                            ),
        .ecc_corrected_o ( corrected_flag [1]               )
    );
    ecc_sec_9 #(
        .UDLY       ( UDLY ),
        .DATA_WIDTH ( 328  )
    ) u_ecc_sec_9_2 (
        .ecc_data_i      ( raw_i          [8*81 +: 328]     ),
        .ecc_code_i      ( raw_code2                        ),
        .ecc_data_out_o  ( data2                            ),
        .ecc_code_o      ( code2                            ),
        .ecc_corrected_o ( corrected_flag [2]               )
    );
    // Preserve INFO, reserved bits and CRC while correcting data and parity.
    always_comb begin
        corrected = raw_i;
        if (!ecc_disable_i) begin
            corrected[8     +: 320] = data0;
            corrected[8*41  +: 320] = data1;
            corrected[8*81  +: 328] = data2;
            corrected[8*122 +:   8] = code0[7:0];
            corrected[8*123 +:   8] = code1[7:0];
            corrected[8*124 +:   8] = code2[7:0];
            corrected[8*125 +:   3] = {code2[8],code1[8],code0[8]};
        end else begin
            corrected = raw_i;
        end
    end
    assign corrected_o      = corrected                               ;
    assign corrected_flag_o = ecc_disable_i ? 3'b000 : corrected_flag ;
endmodule
