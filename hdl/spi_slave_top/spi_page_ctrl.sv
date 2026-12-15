/*=====================================================================
Project    : JWQ79803_MPW
File       : spi_page_ctrl.sv
Author     : dfxiao
Date       : 2026-12-09
Function   : SPI register page selection
Description: Qualifies page changes with the register-map 1, 2, 3 write
             sequence. Only accepted ILB writes advance the sequence.
=======================================================================*/
`timescale 1ns/10ps

module spi_page_ctrl #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i      ,// from cru: system clock
    input  logic                                 rst_n_i    ,// from cru: active-low reset
    input  logic                                 write_i    ,// from ILB: accepted write event
    input  logic [7:0]                           addr_i     ,// from ILB: system byte address
    input  logic [7:0]                           data_i     ,// from ILB: accepted write data
    output logic                                 page_sel_o ,// to SPI: selected address bit 7
    output logic                                 unlocked_o ,// to register bank: page-1 enable write permission
    output logic                                 page0_set_o // to register bank: accepted return to page 0
);
    localparam logic [1:0] SEQ_IDLE  = 2'd0;
    localparam logic [1:0] SEQ_ONE   = 2'd1;
    localparam logic [1:0] SEQ_TWO   = 2'd2;
    localparam logic [1:0] SEQ_READY = 2'd3;
    localparam logic [7:0] PAGE1_ADDR = 8'h69;
    localparam logic [7:0] PAGE0_ADDR = 8'hff;

    logic [1:0] seq_q;
    logic [1:0] seq_d;
    logic       page_d;

    assign unlocked_o  = !page_sel_o && (seq_q == SEQ_READY);
    assign page0_set_o = write_i && page_sel_o && (addr_i == PAGE0_ADDR) &&
                         (seq_q == SEQ_TWO) && (data_i[3:0] == 4'h3);

    always_comb begin
        seq_d  = seq_q;
        page_d = page_sel_o;
        if (write_i) begin
            if (!page_sel_o && (addr_i == PAGE1_ADDR)) begin
                case (seq_q)
                    SEQ_IDLE:  seq_d = (data_i[3:0] == 4'h1) ? SEQ_ONE : SEQ_IDLE;
                    SEQ_ONE:   seq_d = (data_i[3:0] == 4'h2) ? SEQ_TWO : SEQ_IDLE;
                    SEQ_TWO:   seq_d = (data_i[3:0] == 4'h3) ? SEQ_READY : SEQ_IDLE;
                    SEQ_READY: begin
                        seq_d  = SEQ_IDLE;
                        page_d = (data_i[6:5] == 2'b01) ? 1'b1 : page_sel_o;
                    end
                    default: seq_d = SEQ_IDLE;
                endcase
            end else if (page_sel_o && (addr_i == PAGE0_ADDR)) begin
                case (seq_q)
                    SEQ_IDLE:  seq_d = (data_i[3:0] == 4'h1) ? SEQ_ONE : SEQ_IDLE;
                    SEQ_ONE:   seq_d = (data_i[3:0] == 4'h2) ? SEQ_TWO : SEQ_IDLE;
                    SEQ_TWO: begin
                        seq_d  = SEQ_IDLE;
                        page_d = (data_i[3:0] == 4'h3) ? 1'b0 : page_sel_o;
                    end
                    default: seq_d = SEQ_IDLE;
                endcase
            end else begin
                seq_d = SEQ_IDLE;
            end
        end else begin
            seq_d  = seq_q;
            page_d = page_sel_o;
        end
    end

    // Clear any partial password on reset and when the sequence is broken.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) seq_q <= #UDLY SEQ_IDLE;
        else          seq_q <= #UDLY seq_d;
    end

    // The selected page remains stable until its complete transition sequence.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) page_sel_o <= #UDLY 1'b0;
        else          page_sel_o <= #UDLY page_d;
    end
endmodule
