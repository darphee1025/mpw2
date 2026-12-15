/*=====================================================================
Project    : JWQ79803
File       : spi_timeout.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : SPI frame timeout supervision
Description: Synchronizes CSN into the system domain and emits one timeout
             event when a CSN-low interval exceeds the configured limit.
=======================================================================*/
`timescale 1ns/10ps

module spi_timeout #(
    parameter integer      UDLY           = 1   ,
    parameter int unsigned TIMEOUT_CYCLES = 1274
) (
    input  logic                                 clk_i        ,// from cru: 28 MHz system clock
    input  logic                                 rst_n_i      ,// from cru: active-low system reset
    input  logic                                 csn_i        ,// from cru: asynchronous active-high CSN idle level
    output logic                                 timeout_set_o // to spi_slave_top/register: one-clock timeout set event
);
    localparam int unsigned          CNT_WIDTH         = $clog2(TIMEOUT_CYCLES + 1)    ;
    localparam logic [CNT_WIDTH-1:0] TIMEOUT_COUNT_MAX = CNT_WIDTH'(TIMEOUT_CYCLES - 1);

    (* ASYNC_REG = "TRUE" *) logic [2:0] csn_sync_reg;

    logic [CNT_WIDTH-1:0] timeout_count_reg;
    logic                 timeout_seen_reg ;
    logic                 count_at_limit   ;
    logic                 timeout_due      ;

    assign count_at_limit = (timeout_count_reg == TIMEOUT_COUNT_MAX);
    assign timeout_due    = !timeout_seen_reg && count_at_limit     ;

    // Three stages reduce metastability propagation and give the counter a
    // clean system-domain representation of the asynchronous CSN input.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            csn_sync_reg <= #UDLY '1;
        end else begin
            csn_sync_reg <= #UDLY {csn_sync_reg[1:0], csn_i};
        end
    end

    // Count active-frame cycles up to the limit. CSN high clears the count.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            timeout_count_reg <= #UDLY '0;
        end else if (csn_sync_reg[2]) begin
            timeout_count_reg <= #UDLY '0;
        end else if (count_at_limit) begin
            // Hold the terminal count until CSN goes high.
        end else if (!timeout_seen_reg) begin
            timeout_count_reg <= #UDLY timeout_count_reg + 1'b1;
        end
    end

    // Remember the first expiry in this frame and rearm during CSN high.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            timeout_seen_reg <= #UDLY 1'b0;
        end else if (csn_sync_reg[2]) begin
            timeout_seen_reg <= #UDLY 1'b0;
        end else if (timeout_due) begin
            timeout_seen_reg <= #UDLY 1'b1;
        end
    end

    // Pulse on the cycle that records the first expiry of a CSN-low interval.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            timeout_set_o <= #UDLY 1'b0;
        end else if (csn_sync_reg[2]) begin
            timeout_set_o <= #UDLY 1'b0;
        end else if (timeout_due) begin
            timeout_set_o <= #UDLY 1'b1;
        end else begin
            timeout_set_o <= #UDLY 1'b0;
        end
    end

endmodule
