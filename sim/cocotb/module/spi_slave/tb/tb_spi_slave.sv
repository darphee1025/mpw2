/*=====================================================================
Project    : JWQ79803
File       : tb_spi_slave.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : SPI slave module verification wrapper
Description: Connects reg_bus_if to a zero-wait 256-byte register model and
             exposes protocol events for cocotb verification.
=======================================================================*/
`timescale 1ns/10ps

module tb_spi_slave;
    logic       clk_i;
    logic       rst_n_i;
    logic       sck_i;
    logic       csn_i;
    logic       spi_frame_rst_n;
    logic       mosi_i;
    logic       miso_o;
    logic       spi_crc4_sel_i;
    logic       frame_bit7_en_i;
    logic       page_sel_i;
    logic [4:0] device_status_i;
    logic       frame_event_o;
    logic       frame_valid_o;
    logic       protocol_error_o;
    logic       err_spi_frame_set_o;
    logic       err_spi_crc_set_o;
    logic       err_spi_to_set_o;
    logic       spi_add_invalid_set_o;
    logic       rd_0x00_en_o;
    logic       reg_error_i;
    logic       reg_ready_enable_i;
    logic       reg_req_o;
    logic       reg_write_o;
    logic [7:0] reg_addr_o;
    logic [7:0] reg_wdata_o;
    logic       command_full_o;
    logic       command_empty_o;
    logic [23:0] response_mailbox_o;
    logic [23:0] tx_frame_o;
    logic [5:0] rx_bit_count_o;
    logic [4:0] tx_bit_count_o;
    logic       timeout_pending_o;
    logic [7:0] memory [0:255];
    integer     memory_index;

    reg_bus_if reg_bus();

    assign spi_frame_rst_n = rst_n_i && !csn_i;

    assign reg_bus.reg_ready = reg_bus.reg_req && reg_bus.reg_sel && reg_ready_enable_i;
    assign reg_bus.reg_error = reg_bus.reg_ready && reg_error_i;
    assign reg_req_o     = reg_bus.reg_req;
    assign reg_write_o   = reg_bus.reg_write;
    assign reg_addr_o    = reg_bus.reg_addr;
    assign reg_wdata_o   = reg_bus.reg_wdata;
    assign command_full_o      = u_dut.command_full;
    assign command_empty_o     = u_dut.command_empty;
    assign response_mailbox_o  = u_dut.response_mailbox;
    assign tx_frame_o          = u_dut.u_spi_slave_miso.tx_frame_reg;
    assign rx_bit_count_o      = u_dut.u_spi_slave_mosi.bit_count_reg;
    assign tx_bit_count_o      = u_dut.u_spi_slave_miso.tx_bit_count_reg;
    assign timeout_pending_o   = u_dut.timeout_abort_pending_reg;

    initial begin
        for (memory_index = 0; memory_index < 256; memory_index = memory_index + 1)
            memory[memory_index] = '0;
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i)
            reg_bus.reg_rdata <= '0;
        else if (reg_bus.reg_req && reg_bus.reg_sel && reg_bus.reg_ready && !reg_bus.reg_error && !reg_bus.reg_write)
            reg_bus.reg_rdata <= memory[reg_bus.reg_addr];
    end

    always_ff @(posedge clk_i) begin
        if (reg_bus.reg_req && reg_bus.reg_sel && reg_bus.reg_ready && !reg_bus.reg_error && reg_bus.reg_write)
            memory[reg_bus.reg_addr] <= reg_bus.reg_wdata;
    end

    spi_slave_top #(
        .TIMEOUT_CYCLES (100)
    ) u_dut (
        .clk_i                   (clk_i),
        .rst_n_i                 (rst_n_i),
        .spi_sck_clk_i           (sck_i),
        .spi_csn_clk_i           (csn_i),
        .spi_frame_rst_n_i       (spi_frame_rst_n),
        .spi_csn_idle_i          (csn_i),
        .mosi_i                  (mosi_i),
        .miso_o                  (miso_o),
        .spi_crc4_sel_i          (spi_crc4_sel_i),
        .frame_bit7_en_i         (frame_bit7_en_i),
        .page_sel_i              (page_sel_i),
        .device_status_i         (device_status_i),
        .reg_bus                 (reg_bus),
        .frame_event_o           (frame_event_o),
        .frame_valid_o           (frame_valid_o),
        .protocol_error_o        (protocol_error_o),
        .err_spi_frame_set_o     (err_spi_frame_set_o),
        .err_spi_crc_set_o       (err_spi_crc_set_o),
        .err_spi_to_set_o        (err_spi_to_set_o),
        .spi_add_invalid_set_o   (spi_add_invalid_set_o),
        .rd_0x00_en_o            (rd_0x00_en_o)
    );
endmodule
