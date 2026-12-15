`timescale 1ns/10ps

// Behavioral ILB slave: registered read output and optional wait/error injection.
module tb_bank #(
    parameter integer OTP = 0
)(
    input logic clk_i,
    input logic rst_n_i,
    input logic ready_enable_i,
    input logic force_error_i,
    reg_bus_if.slave bus
);
    logic [7:0] memory [0:255];
    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1) memory[i] = 0;
    end
    assign bus.reg_ready = bus.reg_req && bus.reg_sel && ready_enable_i;
    assign bus.reg_error = bus.reg_ready && (force_error_i || ((OTP != 0) && (bus.reg_addr > 8'h08)));
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) bus.reg_rdata <= 0;
        else if (bus.reg_ready && !bus.reg_error && !bus.reg_write) bus.reg_rdata <= memory[bus.reg_addr];
    end
    always_ff @(posedge clk_i) begin
        if (bus.reg_ready && !bus.reg_error && bus.reg_write) memory[bus.reg_addr] <= bus.reg_wdata;
    end
endmodule

module tb_spi_reg_bus;
    logic clk_i, rst_n_i, sck_i, csn_i, mosi_i, miso_o;
    logic spi_crc4_sel_i, frame_bit7_en_i, page_sel_i;
    logic [4:0] device_status_i;
    logic ready_enable_i, force_error_i;
    logic [2:0] selected_o;
    logic [7:0] spec_addr_o, otp_addr_o, user_addr_o;
    logic req_o, master_sel_o, write_o;
    logic [7:0] addr_o, wdata_o, rdata_o;
    logic ready_o, error_o;
    logic frame_event_o, frame_valid_o, protocol_error_o, err_spi_frame_set_o;
    logic err_spi_crc_set_o, err_spi_to_set_o, spi_add_invalid_set_o, rd_0x00_en_o;
    reg_bus_if spec_bus();
    reg_bus_if otp_bus();
    reg_bus_if user_bus();
    assign selected_o = {user_bus.reg_sel, otp_bus.reg_sel, spec_bus.reg_sel};
    assign spec_addr_o = spec_bus.reg_addr;
    assign otp_addr_o = otp_bus.reg_addr;
    assign user_addr_o = user_bus.reg_addr;
    assign req_o = u_dut.upstream.reg_req;
    assign master_sel_o = u_dut.upstream.reg_sel;
    assign write_o = u_dut.upstream.reg_write;
    assign addr_o = u_dut.upstream.reg_addr;
    assign wdata_o = u_dut.upstream.reg_wdata;
    assign rdata_o = u_dut.upstream.reg_rdata;
    assign ready_o = u_dut.upstream.reg_ready;
    assign error_o = u_dut.upstream.reg_error;

    spi_reg_bus_top #(
        .UDLY                  ( 1 ),
        .TIMEOUT_CYCLES        ( 100 )
    ) u_dut (
        .clk_i                 ( clk_i ),
        .rst_n_i               ( rst_n_i ),
        .spi_sck_clk_i         ( sck_i ),
        .spi_csn_clk_i         ( csn_i ),
        .spi_frame_rst_n_i     ( rst_n_i && !csn_i ),
        .spi_csn_idle_i        ( csn_i ),
        .mosi_i                ( mosi_i ),
        .miso_o                ( miso_o ),
        .spi_crc4_sel_i        ( spi_crc4_sel_i ),
        .frame_bit7_en_i       ( frame_bit7_en_i ),
        .page_sel_i            ( page_sel_i ),
        .device_status_i       ( device_status_i ),
        .spec_bus              ( spec_bus ),
        .otp_bus               ( otp_bus ),
        .user_bus              ( user_bus ),
        .frame_event_o         ( frame_event_o ),
        .frame_valid_o         ( frame_valid_o ),
        .protocol_error_o      ( protocol_error_o ),
        .err_spi_frame_set_o   ( err_spi_frame_set_o ),
        .err_spi_crc_set_o     ( err_spi_crc_set_o ),
        .err_spi_to_set_o      ( err_spi_to_set_o ),
        .spi_add_invalid_set_o ( spi_add_invalid_set_o ),
        .rd_0x00_en_o          ( rd_0x00_en_o )
    );
    tb_bank #(.OTP ( 0 )) u_spec (
        .clk_i ( clk_i ), .rst_n_i ( rst_n_i ), .ready_enable_i ( ready_enable_i ),
        .force_error_i ( force_error_i ), .bus ( spec_bus )
    );
    tb_bank #(.OTP ( 1 )) u_otp (
        .clk_i ( clk_i ), .rst_n_i ( rst_n_i ), .ready_enable_i ( ready_enable_i ),
        .force_error_i ( force_error_i ), .bus ( otp_bus )
    );
    tb_bank #(.OTP ( 0 )) u_user (
        .clk_i ( clk_i ), .rst_n_i ( rst_n_i ), .ready_enable_i ( ready_enable_i ),
        .force_error_i ( force_error_i ), .bus ( user_bus )
    );
endmodule
