/*=====================================================================
Project    : ILB_OTP
File       : otp_ecc_crc.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : Page correction, CRC sweep and payload output
Description: Corrects each configured page independently and checks one
             selected 128-byte page through the shared CRC16 datapath.
=======================================================================*/
`timescale 1ns/10ps

module otp_ecc_crc #(
    parameter integer UDLY               = 1                               ,
    parameter logic   PAGE_ALL           = 1'b0                            ,
    parameter integer OTP_DATA_WIDTH     = PAGE_ALL ? 2000 : 1000
)(
    input  logic                                 clk_i                 ,// from otp_top: system clock
    input  logic                                 por_ni                ,// from otp_top: active-low reset
    input  logic [7:0]                           raw_i [0:(PAGE_ALL ? 256 : 128)-1] ,// from reg_bus_otp_buffer: raw byte by buffer address
    input  logic                                 raw_update_i          ,// from reg_bus_otp_buffer or otp_marco_fsm: abort stale CRC sweep
    input  logic                                 image_valid_i         ,// from reg_bus_otp_buffer or otp_marco_fsm: published image validity
    input  logic                                 page_all_i            ,// from reg_bus_otp_buffer or otp_marco_fsm: dual-page image mode
    input  logic                                 page_sel_i            ,// from reg_bus_otp_buffer or otp_marco_fsm: 0 base, 1 extension
    input  logic                                 crc_start_i           ,// from reg_bus_otp_buffer or otp_marco_fsm: start selected page CRC
    output logic                                 crc_busy_o            ,// to otp_marco_fsm or otp_top: sweep in progress
    output logic                                 crc_done_o            ,// to otp_marco_fsm or otp_top: one-cycle result event
    output logic                                 crc_pass_o            ,// to otp_marco_fsm or otp_top: retained CRC result
    output logic [2:0]                           ecc_corrected_o       ,// to otp_marco_fsm or otp_top: selected page SEC events
    output logic [OTP_DATA_WIDTH-1:0]            otp_data_out           // to otp_marco_fsm or otp_top: published payload
);
    wire  [1023:0] page0_raw       ;
    wire  [1023:0] page1_raw       ;
    wire  [1023:0] page0_corrected ;
    wire  [1023:0] page1_corrected ;
    wire  [2:0]    page0_flags     ;
    wire  [2:0]    page1_flags     ;
    wire  [1023:0] crc_page        ;
    wire  [31:0]   crc_data        ;
    wire  [15:0]   crc_value       ;
    wire           ecc_disable     ;
    logic [5:0]    word_index_q    ;
    logic          page_sel_q      ;
    logic          crc_busy_q      ;
    logic          crc_done_q      ;
    logic          crc_pass_q      ;
    logic [1999:0] payload         ;

    // Assemble the two page views locally: INFO is shared and index 0x80 is reserved.
    generate
        for (genvar i = 0; i < 128; i = i + 1) begin : g_page0_pack
            assign page0_raw[8*i +: 8] = raw_i[i];
        end
        if (PAGE_ALL) begin : g_page1_pack
            assign page1_raw[7:0] = raw_i[0];
            for (genvar i = 1; i < 128; i = i + 1) begin : g_byte
                assign page1_raw[8*i +: 8] = raw_i[128+i];
            end
        end else begin : g_no_page1_pack
            assign page1_raw = '0;
        end
    endgenerate
    assign ecc_disable    = raw_i[0][2];
    otp_ecc_page #(
        .UDLY ( UDLY )
    ) u_otp_ecc_page_0 (
        .raw_i            ( page0_raw       ),
        .ecc_disable_i    ( ecc_disable     ),
        .corrected_o      ( page0_corrected ),
        .corrected_flag_o ( page0_flags     )
    );
    generate
        if (PAGE_ALL) begin : g_page1
            otp_ecc_page #(
                .UDLY ( UDLY )
            ) u_otp_ecc_page_1 (
                .raw_i            ( page1_raw       ),
                .ecc_disable_i    ( ecc_disable     ),
                .corrected_o      ( page1_corrected ),
                .corrected_flag_o ( page1_flags     )
            );
        end else begin : g_no_page1
            assign page1_corrected = '0 ;
            assign page1_flags     = '0 ;
        end
    endgenerate
    assign crc_page        = page_sel_q ? page1_corrected : page0_corrected ;
    assign crc_data        = crc_page[32*word_index_q[4:0] +: 32]           ;
    assign ecc_corrected_o = page_sel_q ? page1_flags : page0_flags         ;
    assign crc_busy_o      = crc_busy_q                                     ;
    assign crc_done_o      = crc_done_q                                     ;
    assign crc_pass_o      = crc_pass_q                                     ;

    wire crc_sync_reset;
    wire crc_word_enable;

    assign crc_sync_reset  = (crc_start_i && !crc_busy_q) || raw_update_i;
    assign crc_word_enable = crc_busy_q && (word_index_q < 6'd32) && (!raw_update_i);

    crc16_core #(
        .UDLY ( UDLY )
    ) u_crc16_core (
        .clk_i        ( clk_i            ),
        .rst_n_i      ( por_ni           ),
        .sync_reset_i ( crc_sync_reset   ),
        .crc_en_i     ( crc_word_enable  ),
        .data_i       ( crc_data         ),
        .crc_o        ( crc_value        )
    );
    // Freeze the selected page throughout each CRC sweep.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page_sel_q <= #UDLY 1'b0;
        end else if (crc_start_i && !crc_busy_q && !raw_update_i) begin
            page_sel_q <= #UDLY page_sel_i;
        end
    end
    // One CRC sweep processes 32 words then samples the updated accumulator.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            crc_busy_q <= #UDLY 1'b0;
        end else if (raw_update_i) begin
            crc_busy_q <= #UDLY 1'b0;
        end else if (crc_start_i && !crc_busy_q) begin
            crc_busy_q <= #UDLY 1'b1;
        end else if (crc_busy_q && (word_index_q == 6'd32)) begin
            crc_busy_q <= #UDLY 1'b0;
        end
    end
    // Advance the CRC input word index through the selected page.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            word_index_q <= #UDLY '0;
        end else if ((crc_start_i && !crc_busy_q) || raw_update_i) begin
            word_index_q <= #UDLY '0;
        end else if (crc_busy_q && (word_index_q < 6'd32)) begin
            word_index_q <= #UDLY word_index_q + 1'b1;
        end
    end
    // Generate a single-cycle CRC completion event.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            crc_done_q <= #UDLY 1'b0;
        end else begin
            crc_done_q <= #UDLY (crc_busy_q && (word_index_q == 6'd32) && !raw_update_i);
        end
    end
    // Retain the last page CRC result until another check.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            crc_pass_q <= #UDLY 1'b0;
        end else if ((crc_start_i && !crc_busy_q) || raw_update_i) begin
            crc_pass_q <= #UDLY 1'b0;
        end else if (crc_busy_q && (word_index_q == 6'd32)) begin
            crc_pass_q <= #UDLY (crc_value == 16'h0000);
        end
    end
    // Exclude INFO, parity and CRC; disabled ECC releases four payload bytes.
    always_comb begin
        payload = '0;
        payload[967:0] = page0_corrected[8 +: 968];
        if (ecc_disable) payload[999:968] = page0_corrected[8*122 +: 32];
        else payload[999:968] = '0;
        if (PAGE_ALL && page_all_i) begin
            payload[1967:1000] = page1_corrected[8 +: 968];
            if (ecc_disable) payload[1999:1968] = page1_corrected[8*122 +: 32];
            else payload[1999:1968] = '0;
        end else begin
            payload[1999:1000] = '0;
        end
    end
    assign otp_data_out = image_valid_i ? payload[OTP_DATA_WIDTH-1:0] : '0;
    `ifdef RTL_SIM
    initial begin
        assert ((OTP_DATA_WIDTH >= 1) && (OTP_DATA_WIDTH <= 2000));
    end
    `endif
endmodule
