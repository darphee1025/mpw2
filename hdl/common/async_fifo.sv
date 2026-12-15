/*=====================================================================
Project    : JWQ79803
File       : async_fifo.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : Dual-clock asynchronous FIFO
Description: Transfers bundled words using binary local pointers, Gray-code
             CDC pointers and two-stage ASYNC_REG synchronizers.
=======================================================================*/
`timescale 1ns/10ps

module async_fifo #(
    parameter integer UDLY       = 1 ,
    parameter integer DATA_WIDTH = 24,
    parameter integer ADDR_WIDTH = 2
) (
    input  logic                                 wr_clk_i  ,// from source domain: FIFO write clock
    input  logic                                 wr_rst_n_i,// from source domain: active-low asynchronous reset
    input  logic                                 wr_en_i   ,// from source domain: write request, ignored while full
    input  logic [DATA_WIDTH-1:0]                wr_data_i ,// from source domain: bundled write payload
    output logic                                 wr_full_o ,// to source domain: registered full level
    input  logic                                 rd_clk_i  ,// from destination domain: FIFO read clock
    input  logic                                 rd_rst_n_i,// from destination domain: active-low asynchronous reset
    input  logic                                 rd_en_i   ,// from destination domain: read request, ignored while empty
    output logic [DATA_WIDTH-1:0]                rd_data_o ,// to destination domain: first-word fall-through payload
    output logic                                 rd_empty_o // to destination domain: registered empty level
);
    localparam integer PTR_WIDTH = ADDR_WIDTH + 1;

    logic [DATA_WIDTH-1:0] mem              [0:(1 << ADDR_WIDTH)-1];
    logic [ PTR_WIDTH-1:0] wr_bin_reg                              ;
    logic [ PTR_WIDTH-1:0] wr_gray_reg                             ;
    logic [ PTR_WIDTH-1:0] rd_bin_reg                              ;
    logic [ PTR_WIDTH-1:0] rd_gray_reg                             ;
    logic [ PTR_WIDTH-1:0] wr_bin_next                             ;
    logic [ PTR_WIDTH-1:0] wr_gray_next                            ;
    logic [ PTR_WIDTH-1:0] rd_bin_next                             ;
    logic [ PTR_WIDTH-1:0] rd_gray_next                            ;

    (* ASYNC_REG = "TRUE" *)logic [ PTR_WIDTH-1:0] rd_gray_meta_reg;
    (* ASYNC_REG = "TRUE" *)logic [ PTR_WIDTH-1:0] rd_gray_sync_reg;
    (* ASYNC_REG = "TRUE" *)logic [ PTR_WIDTH-1:0] wr_gray_meta_reg;
    (* ASYNC_REG = "TRUE" *)logic [ PTR_WIDTH-1:0] wr_gray_sync_reg;

    logic wr_fire      ;
    logic rd_fire      ;
    logic wr_full_next ;
    logic rd_empty_next;

    assign wr_fire       = wr_en_i && !wr_full_o                                                                        ;
    assign rd_fire       = rd_en_i && !rd_empty_o                                                                       ;
    assign wr_bin_next   = wr_bin_reg + wr_fire                                                                         ;
    assign wr_gray_next  = (wr_bin_next >> 1) ^ wr_bin_next                                                             ;
    assign rd_bin_next   = rd_bin_reg + rd_fire                                                                         ;
    assign rd_gray_next  = (rd_bin_next >> 1) ^ rd_bin_next                                                             ;
    assign wr_full_next  = wr_gray_next == {~rd_gray_sync_reg[PTR_WIDTH-1:PTR_WIDTH-2], rd_gray_sync_reg[PTR_WIDTH-3:0]};
    assign rd_empty_next = rd_gray_next == wr_gray_sync_reg                                                             ;

    // First-word fall-through keeps rd_data_o stable until rd_fire.
    assign rd_data_o = mem[rd_bin_reg[ADDR_WIDTH-1:0]];

    always_ff @(posedge wr_clk_i or negedge wr_rst_n_i) begin
        if (!wr_rst_n_i) wr_bin_reg <= #UDLY '0;
        else wr_bin_reg <= #UDLY wr_bin_next;
    end

    always_ff @(posedge wr_clk_i or negedge wr_rst_n_i) begin
        if (!wr_rst_n_i) wr_gray_reg <= #UDLY '0;
        else wr_gray_reg <= #UDLY wr_gray_next;
    end

    always_ff @(posedge wr_clk_i or negedge wr_rst_n_i) begin
        if (!wr_rst_n_i) wr_full_o <= #UDLY 1'b0;
        else wr_full_o <= #UDLY wr_full_next;
    end

    always_ff @(posedge wr_clk_i) begin
        if (wr_fire) mem[wr_bin_reg[ADDR_WIDTH-1:0]] <= #UDLY wr_data_i;
    end

    always_ff @(posedge rd_clk_i or negedge rd_rst_n_i) begin
        if (!rd_rst_n_i) rd_bin_reg <= #UDLY '0;
        else rd_bin_reg <= #UDLY rd_bin_next;
    end

    always_ff @(posedge rd_clk_i or negedge rd_rst_n_i) begin
        if (!rd_rst_n_i) rd_gray_reg <= #UDLY '0;
        else rd_gray_reg <= #UDLY rd_gray_next;
    end

    always_ff @(posedge rd_clk_i or negedge rd_rst_n_i) begin
        if (!rd_rst_n_i) rd_empty_o <= #UDLY 1'b1;
        else rd_empty_o <= #UDLY rd_empty_next;
    end

    always_ff @(posedge wr_clk_i or negedge wr_rst_n_i) begin
        if (!wr_rst_n_i) rd_gray_meta_reg <= #UDLY '0;
        else rd_gray_meta_reg <= #UDLY rd_gray_reg;
    end

    always_ff @(posedge wr_clk_i or negedge wr_rst_n_i) begin
        if (!wr_rst_n_i) rd_gray_sync_reg <= #UDLY '0;
        else rd_gray_sync_reg <= #UDLY rd_gray_meta_reg;
    end

    always_ff @(posedge rd_clk_i or negedge rd_rst_n_i) begin
        if (!rd_rst_n_i) wr_gray_meta_reg <= #UDLY '0;
        else wr_gray_meta_reg <= #UDLY wr_gray_reg;
    end

    always_ff @(posedge rd_clk_i or negedge rd_rst_n_i) begin
        if (!rd_rst_n_i) wr_gray_sync_reg <= #UDLY '0;
        else wr_gray_sync_reg <= #UDLY wr_gray_meta_reg;
    end
endmodule
