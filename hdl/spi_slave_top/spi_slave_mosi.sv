/*=====================================================================
Project    : JWQ79803
File       : spi_slave_mosi.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : SPI receive shift path and frame qualification
Description: Samples MOSI on rising SCK edges. CSN release commits the frame
             and its mode snapshot when the rising-edge count is 24 and the
             command FIFO has space.
=======================================================================*/
`timescale 1ns/10ps

module spi_slave_mosi #(
    parameter integer UDLY = 1
) (
    input  logic                                 spi_sck_clk_i       ,// from cru: SPI SCK clock, up to 10 MHz
    input  logic                                 rst_n_i             ,// from cru: active-low SPI/system reset
    input  logic                                 csn_clk_i           ,// from cru: CSN event clock; falling=open, rising=close
    input  logic                                 frame_rst_n_i       ,// from cru: active-low asynchronous frame reset
    input  logic                                 mosi_i              ,// from SPI pad: serial command data, MSB first
    input  logic                                 spi_crc4_sel_i      ,// from efuse decode 0x10[4]: CRC3/CRC4 mode
    input  logic                                 frame_bit7_en_i     ,// from efuse decode 0x1d[7]: direct address bit7 enable
    input  logic                                 frame_full_i        ,// from command FIFO: full level blocks frame commit
    output logic [25:0]                          frame_data_o        ,// to command FIFO: {crc4_mode,direct_addr,frame[23:0]}
    output logic                                 frame_valid_o       ,// to command FIFO: CSN-close write enable level
    output logic                                 frame_error_toggle_o // to spi_slave_top: invalid-frame toggle event
);
    localparam logic [5:0] FRAME_BITS = 6'd24;
    localparam logic [5:0] COUNT_MAX  = 6'h3f;

    logic [23:0] rx_shift_reg   ;
    logic [ 5:0] bit_count_reg  ;
    logic        crc4_mode_reg  ;
    logic        direct_addr_reg;

    assign frame_data_o  = {crc4_mode_reg, direct_addr_reg, rx_shift_reg};
    assign frame_valid_o = (bit_count_reg == FRAME_BITS) && !frame_full_i;

    // Keep the CRC mode selected at CSN assertion for the entire frame.
    always_ff @(negedge csn_clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            crc4_mode_reg <= #UDLY 1'b0;
        end else begin
            crc4_mode_reg <= #UDLY spi_crc4_sel_i;
        end
    end

    // Keep the address mode from the same CSN assertion as the CRC mode.
    always_ff @(negedge csn_clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            direct_addr_reg <= #UDLY 1'b0;
        end else begin
            direct_addr_reg <= #UDLY frame_bit7_en_i;
        end
    end

    // Shift MOSI on rising SCK edges while the frame reset is released.
    always_ff @(posedge spi_sck_clk_i or negedge frame_rst_n_i) begin
        if (!frame_rst_n_i) begin
            rx_shift_reg <= #UDLY '0;
        end else begin
            rx_shift_reg <= #UDLY {rx_shift_reg[22:0], mosi_i};
        end
    end

    // Saturation keeps an overlong frame from wrapping back to the valid count.
    always_ff @(posedge spi_sck_clk_i or negedge frame_rst_n_i) begin
        if (!frame_rst_n_i) begin
            bit_count_reg <= #UDLY '0;
        end else if (bit_count_reg != COUNT_MAX) begin
            bit_count_reg <= #UDLY bit_count_reg + 1'b1;
        end
    end

    // Toggle at CSN release for a bad length or a full command FIFO.
    always_ff @(posedge csn_clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            frame_error_toggle_o <= #UDLY 1'b0;
        end else if ((bit_count_reg != FRAME_BITS) || frame_full_i) begin
            frame_error_toggle_o <= #UDLY ~frame_error_toggle_o;
        end
    end

endmodule
