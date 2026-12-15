/*=====================================================================
Project    : JWQ79803
File       : spi_reg_bus_top.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : SPI and three-bank ILB fabric
Description: Connects the SPI ILB master to the spec, OTP and user bank ports.
             Bank storage and protocol-independent access controls are external.
=======================================================================*/
`timescale 1ns/10ps

module spi_reg_bus_top #(
    parameter integer      UDLY           = 1   ,
    parameter int unsigned TIMEOUT_CYCLES = 1274
) (
    input  logic                                 clk_i                ,// from cru: 28 MHz system/register-bus clock
    input  logic                                 rst_n_i              ,// from cru: active-low SPI/system reset
    input  logic                                 spi_sck_clk_i        ,// from cru: SPI SCK clock, up to 10 MHz
    input  logic                                 spi_csn_clk_i        ,// from cru: CSN event clock for frame boundaries/FIFO write
    input  logic                                 spi_frame_rst_n_i    ,// from cru: active-low asynchronous frame reset
    input  logic                                 spi_csn_idle_i       ,// from cru: active-high CSN idle level, not clock/reset
    input  logic                                 mosi_i               ,// from SPI pad: serial command data, MSB first
    output logic                                 miso_o               ,// to SPI pad: serial response data, MSB first
    input  logic                                 spi_crc4_sel_i       ,// from efuse decode 0x10[4]: CRC3/CRC4 selection
    input  logic                                 frame_bit7_en_i      ,// from efuse decode 0x1d[7]: direct address bit7 enable
    input  logic                                 page_sel_i           ,// from register page control: software address bit7
    input  logic [4:0]                           device_status_i      ,// from fault/status logic: response status[4:0]
    reg_bus_if.master                            spec_bus             ,// to spec bank: addresses 00-69
    reg_bus_if.master                            otp_bus              ,// to OTP bank: local addresses 00-15
    reg_bus_if.master                            user_bus             ,// to user bank: local offsets 00-7f
    output logic                                 frame_event_o        ,// to register/page control: one-clock completed-frame event
    output logic                                 frame_valid_o        ,// to register/page control: one-clock accepted-frame event
    output logic                                 protocol_error_o     ,// to register/page control: one-clock protocol-error event
    output logic                                 err_spi_frame_set_o  ,// to register 0x4a[0]: one-clock sticky set event
    output logic                                 err_spi_crc_set_o    ,// to register 0x4a[3]: one-clock sticky set event
    output logic                                 err_spi_to_set_o     ,// to register 0x4a[1]: one-clock sticky set event
    output logic                                 spi_add_invalid_set_o,// to register 0x4a[4]: one-clock sticky set event
    output logic                                 rd_0x00_en_o          // to WWD: one-clock qualified 0x00 read service event
);
    reg_bus_if upstream();

    spi_slave_top #(
        .UDLY           ( UDLY           ),
        .TIMEOUT_CYCLES ( TIMEOUT_CYCLES )
    ) u_spi_slave_top (
        .clk_i                    ( clk_i                    ),
        .rst_n_i                  ( rst_n_i                  ),
        .spi_sck_clk_i            ( spi_sck_clk_i            ),
        .spi_csn_clk_i            ( spi_csn_clk_i            ),
        .spi_frame_rst_n_i        ( spi_frame_rst_n_i        ),
        .spi_csn_idle_i           ( spi_csn_idle_i           ),
        .mosi_i                   ( mosi_i                   ),
        .miso_o                   ( miso_o                   ),
        .spi_crc4_sel_i           ( spi_crc4_sel_i           ),
        .frame_bit7_en_i          ( frame_bit7_en_i          ),
        .page_sel_i               ( page_sel_i               ),
        .device_status_i          ( device_status_i          ),
        .reg_bus                  ( upstream                 ),
        .frame_event_o            ( frame_event_o            ),
        .frame_valid_o            ( frame_valid_o            ),
        .protocol_error_o         ( protocol_error_o         ),
        .err_spi_frame_set_o      ( err_spi_frame_set_o      ),
        .err_spi_crc_set_o        ( err_spi_crc_set_o        ),
        .err_spi_to_set_o         ( err_spi_to_set_o         ),
        .spi_add_invalid_set_o    ( spi_add_invalid_set_o    ),
        .rd_0x00_en_o             ( rd_0x00_en_o             )
    );

    reg_bus_matrix #(
        .UDLY ( UDLY )
    ) u_reg_bus_matrix (
        .clk_i    ( clk_i    ),
        .rst_ni   ( rst_n_i  ),
        .upstream ( upstream ),
        .spec_bus ( spec_bus ),
        .user_bus ( user_bus ),
        .otp_bus  ( otp_bus  )
    );
endmodule
