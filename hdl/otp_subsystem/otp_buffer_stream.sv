/*=====================================================================
Project    : ILB_OTP
File       : otp_buffer_stream.sv
Author     : dfxiao
Date       : 2026-12-09
Function   : Stream the checked OTP payload one byte per clock
Description: Reads the existing checked payload without a snapshot. A
             concurrent image change aborts the transfer without done.
=======================================================================*/
`timescale 1ns/10ps

module otp_buffer_stream #(
    parameter integer UDLY       = 1,
    parameter integer DATA_WIDTH = 1000
)(
    input  logic                                 clk_i                 ,// from otp_top: OTP working clock
    input  logic                                 por_ni                ,// from otp_top: active-low POR
    input  logic                                 start_i               ,// from system: one-clock read request
    input  logic                                 image_valid_i         ,// from otp_top: checked image valid
    input  logic                                 otp_busy_i            ,// from otp_top: automatic operation active
    input  logic                                 invalidate_i          ,// from otp_top: pending image change
    input  logic                                 page_all_i            ,// from otp_top: both pages loaded
    input  logic [DATA_WIDTH-1:0]                payload_i             ,// from otp_top: checked payload, byte 0 lowest
    output logic [7:0]                           data_o                ,// to system: current payload byte
    output logic                                 data_vld_o            ,// to system: sample data on rising edge
    output logic                                 data_done_o            // to system: final valid byte
);
    localparam integer BYTE_COUNT      = (DATA_WIDTH + 7) / 8;
    localparam integer SINGLE_BYTES    = (BYTE_COUNT < 125) ? BYTE_COUNT : 125;
    localparam integer PADDED_WIDTH    = BYTE_COUNT * 8;
    localparam logic [7:0] SINGLE_LAST = 8'(SINGLE_BYTES - 1);
    localparam logic [7:0] BOTH_LAST   = 8'(BYTE_COUNT - 1);

    logic                       active_q    ;
    logic                       page_all_q  ;
    logic [7:0]                 index_q     ;
    wire  [PADDED_WIDTH-1:0]    padded_data ;
    wire                        available   ;
    wire                        accept      ;
    wire                        last_byte   ;

    assign padded_data = {{(PADDED_WIDTH-DATA_WIDTH){1'b0}}, payload_i};
    assign available   = image_valid_i && (!otp_busy_i) && (!invalidate_i);
    assign accept      = start_i && (!active_q) && available;
    assign last_byte   = (index_q == (page_all_q ? BOTH_LAST : SINGLE_LAST));
    assign data_vld_o  = active_q && available;
    assign data_done_o = data_vld_o && last_byte;
    assign data_o      = data_vld_o ? padded_data[(8 * index_q) +: 8] : 8'h00;

    // Active only while the accepted image remains available.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            active_q <= #UDLY 1'b0;
        end else if (active_q && ((!available) || last_byte)) begin
            active_q <= #UDLY 1'b0;
        end else if (accept) begin
            active_q <= #UDLY 1'b1;
        end
    end

    // Retain the selected image length for the lifetime of a transfer.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page_all_q <= #UDLY 1'b0;
        end else if (accept) begin
            page_all_q <= #UDLY page_all_i;
        end
    end

    // Advance only when the current byte can be sampled by the receiver.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            index_q <= #UDLY 8'h00;
        end else if (accept) begin
            index_q <= #UDLY 8'h00;
        end else if (active_q && available && (!last_byte)) begin
            index_q <= #UDLY index_q + 1'b1;
        end
    end
endmodule
