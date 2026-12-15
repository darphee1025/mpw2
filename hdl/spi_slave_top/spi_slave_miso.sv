/*=====================================================================
Project    : JWQ79803
File       : spi_slave_miso.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : Pipelined SPI response transmitter
Description: Snapshots the stable response mailbox at CSN assertion,
             pre-drives bit23, and changes bits22:0 only on falling SPI edges.
=======================================================================*/
`timescale 1ns/10ps

module spi_slave_miso #(
    parameter integer UDLY = 1
) (
    input  logic                                 spi_sck_clk_i     ,// from cru: SPI SCK clock, falling-edge launch
    input  logic                                 rst_n_i           ,// from cru: active-low SPI/system reset
    input  logic                                 csn_clk_i         ,// from cru: CSN event clock; falling edge snapshots response
    input  logic                                 frame_rst_n_i     ,// from cru: active-low asynchronous frame reset
    input  logic                                 csn_idle_i        ,// from cru: active-high idle level, not a clock/reset
    input  logic [23:0]                          response_mailbox_i,// from spi_sync: stable next-frame response mailbox
    output logic                                 miso_o             // to SPI pad: serial response data, idle clamped low
);
    localparam logic [4:0] FIRST_CLOCKED_BIT = 5'd22;

    logic [23:0] tx_frame_reg    ;
    logic [ 4:0] tx_bit_count_reg;
    logic        first_bit_reg   ;
    logic        miso_reg        ;

    // Snapshot the mailbox at CSN assertion for use throughout this frame.
    always_ff @(negedge csn_clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            tx_frame_reg <= #UDLY '0;
        end else begin
            tx_frame_reg <= #UDLY response_mailbox_i;
        end
    end

    // Point to the next bit to launch, holding at bit zero after the last bit.
    always_ff @(negedge spi_sck_clk_i or negedge frame_rst_n_i) begin
        if (!frame_rst_n_i) begin
            tx_bit_count_reg <= #UDLY FIRST_CLOCKED_BIT;
        end else if (first_bit_reg) begin
            tx_bit_count_reg <= #UDLY (FIRST_CLOCKED_BIT - 1'b1);
        end else if (tx_bit_count_reg != 0) begin
            tx_bit_count_reg <= #UDLY tx_bit_count_reg - 1'b1;
        end
    end

    // Select the pre-driven MSB until the first falling edge in this frame.
    always_ff @(negedge spi_sck_clk_i or negedge frame_rst_n_i) begin
        if (!frame_rst_n_i) begin
            first_bit_reg <= #UDLY 1'b1;
        end else if (first_bit_reg) begin
            first_bit_reg <= #UDLY 1'b0;
        end
    end

    // Launch bits 22 through 0 on falling edges for sampling on rising edges.
    always_ff @(negedge spi_sck_clk_i or negedge frame_rst_n_i) begin
        if (!frame_rst_n_i) begin
            miso_reg <= #UDLY 1'b0;
        end else if (first_bit_reg) begin
            miso_reg <= #UDLY tx_frame_reg[FIRST_CLOCKED_BIT];
        end else begin
            miso_reg <= #UDLY tx_frame_reg[tx_bit_count_reg];
        end
    end

    // Bit 23 is pre-driven at CSN assertion; later bits use the edge register.
    assign miso_o = csn_idle_i ? 1'b0 : (first_bit_reg ? tx_frame_reg[23] : miso_reg);

endmodule
