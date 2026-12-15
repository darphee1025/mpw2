/*=====================================================================
Project    : JWQ79803
File       : spi_slave_top.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : Pipelined 24-bit SPI slave top
Description: Queues commands on CSN release, reports protocol events in the
             system domain and passes the response mailbox to the transmitter.
=======================================================================*/
`timescale 1ns/10ps

module spi_slave_top #(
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
    reg_bus_if.master                            reg_bus              ,// to registers: qualified request/response interface
    output logic                                 frame_event_o        ,// to register/page control: one-clock completed-frame event
    output logic                                 frame_valid_o        ,// to register/page control: one-clock accepted-frame event
    output logic                                 protocol_error_o     ,// to register/page control: one-clock protocol-error event
    output logic                                 err_spi_frame_set_o  ,// to register 0x4a[0]: one-clock sticky set event
    output logic                                 err_spi_crc_set_o    ,// to register 0x4a[3]: one-clock sticky set event
    output logic                                 err_spi_to_set_o     ,// to register 0x4a[1]: one-clock sticky set event
    output logic                                 spi_add_invalid_set_o,// to register 0x4a[4]: one-clock sticky set event
    output logic                                 rd_0x00_en_o          // to WWD: one-clock qualified 0x00 read service event
);
    // Command CDC path: one qualified frame plus its two mode snapshots.
    logic [25:0] command_write_data ;
    logic [25:0] command_read_data  ;
    logic        command_write_valid;
    logic        command_read_enable;
    logic        command_full       ;
    logic        command_empty      ;
    logic        frame_error_toggle ;

    (* ASYNC_REG = "TRUE" *) logic [2:0] frame_error_sync_reg;

    logic frame_error_pulse;

    // System-domain protocol results and the next-frame response mailbox.
    logic [23:0] response_mailbox      ;
    logic        sync_frame_event      ;
    logic        sync_frame_valid      ;
    logic        sync_protocol_error   ;
    logic        sync_frame_error_set  ;
    logic        sync_crc_error_set    ;
    logic        sync_address_error_set;

    // Suppress a frame-format event while a timeout is pending.
    logic timeout_error_set        ;
    logic timeout_abort_pending_reg;
    logic timeout_abort_consumed   ;
    logic qualified_frame_error    ;

    spi_slave_mosi #(
        .UDLY ( UDLY )
    ) u_spi_slave_mosi (
        .spi_sck_clk_i        ( spi_sck_clk_i       ),
        .rst_n_i              ( rst_n_i             ),
        .csn_clk_i            ( spi_csn_clk_i       ),
        .frame_rst_n_i        ( spi_frame_rst_n_i   ),
        .mosi_i               ( mosi_i              ),
        .spi_crc4_sel_i       ( spi_crc4_sel_i      ),
        .frame_bit7_en_i      ( frame_bit7_en_i     ),
        .frame_full_i         ( command_full        ),
        .frame_data_o         ( command_write_data  ),
        .frame_valid_o        ( command_write_valid ),
        .frame_error_toggle_o ( frame_error_toggle  )
    );

    // Commit at CSN release after the receiver checks its rising-edge count.
    async_fifo #(
        .UDLY       ( UDLY ),
        .DATA_WIDTH ( 26   ),
        .ADDR_WIDTH ( 2    )
    ) u_async_fifo_command (
        .wr_clk_i   ( spi_csn_clk_i       ),
        .wr_rst_n_i ( rst_n_i             ),
        .wr_en_i    ( command_write_valid ),
        .wr_data_i  ( command_write_data  ),
        .wr_full_o  ( command_full        ),
        .rd_clk_i   ( clk_i               ),
        .rd_rst_n_i ( rst_n_i             ),
        .rd_en_i    ( command_read_enable ),
        .rd_data_o  ( command_read_data   ),
        .rd_empty_o ( command_empty       )
    );

    // Synchronize the event toggle, then detect a change between adjacent
    // samples to reconstruct exactly one system-clock pulse.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            frame_error_sync_reg <= #UDLY '0;
        end else begin
            frame_error_sync_reg <= #UDLY {frame_error_sync_reg[1:0], frame_error_toggle};
        end
    end

    assign frame_error_pulse     = frame_error_sync_reg[2] ^ frame_error_sync_reg[1];
    assign qualified_frame_error = frame_error_pulse && !timeout_abort_pending_reg  ;

    // Hold a timeout until the decoder consumes it or a frame-error toggle arrives.
    // A new timeout takes priority over a simultaneous clear.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            timeout_abort_pending_reg <= #UDLY 1'b0;
        end else if (timeout_error_set) begin
            timeout_abort_pending_reg <= #UDLY 1'b1;
        end else if (timeout_abort_consumed || frame_error_pulse) begin
            timeout_abort_pending_reg <= #UDLY 1'b0;
        end
    end

    spi_sync #(
        .UDLY ( UDLY )
    ) u_spi_sync (
        .clk_i                    ( clk_i                     ),
        .rst_n_i                  ( rst_n_i                   ),
        .cmd_data_i               ( command_read_data         ),
        .cmd_empty_i              ( command_empty             ),
        .cmd_rd_en_o              ( command_read_enable       ),
        .page_sel_i               ( page_sel_i                ),
        .device_status_i          ( device_status_i           ),
        .timeout_abort_i          ( timeout_abort_pending_reg ),
        .reg_bus                  ( reg_bus                   ),
        .response_mailbox_o       ( response_mailbox          ),
        .frame_event_o            ( sync_frame_event          ),
        .frame_valid_o            ( sync_frame_valid          ),
        .protocol_error_o         ( sync_protocol_error       ),
        .err_spi_frame_set_o      ( sync_frame_error_set      ),
        .err_spi_crc_set_o        ( sync_crc_error_set        ),
        .spi_add_invalid_set_o    ( sync_address_error_set    ),
        .rd_0x00_en_o             ( rd_0x00_en_o              ),
        .timeout_abort_consumed_o ( timeout_abort_consumed    )
    );

    spi_slave_miso #(
        .UDLY ( UDLY )
    ) u_spi_slave_miso (
        .spi_sck_clk_i      ( spi_sck_clk_i     ),
        .rst_n_i            ( rst_n_i           ),
        .csn_clk_i          ( spi_csn_clk_i     ),
        .frame_rst_n_i      ( spi_frame_rst_n_i ),
        .csn_idle_i         ( spi_csn_idle_i    ),
        .response_mailbox_i ( response_mailbox  ),
        .miso_o             ( miso_o            )
    );

    spi_timeout #(
        .UDLY           ( UDLY           ),
        .TIMEOUT_CYCLES ( TIMEOUT_CYCLES )
    ) u_spi_timeout (
        .clk_i         ( clk_i             ),
        .rst_n_i       ( rst_n_i           ),
        .csn_i         ( spi_csn_idle_i    ),
        .timeout_set_o ( timeout_error_set )
    );

    // Merge protocol sources into software-visible event pulses; the detailed
    // sticky-status set outputs retain the individual error classification.
    assign frame_event_o         = sync_frame_event || qualified_frame_error || timeout_error_set   ;
    assign frame_valid_o         = sync_frame_valid                                                 ;
    assign protocol_error_o      = sync_protocol_error || qualified_frame_error || timeout_error_set;
    assign err_spi_frame_set_o   = sync_frame_error_set || qualified_frame_error                    ;
    assign err_spi_crc_set_o     = sync_crc_error_set                                               ;
    assign err_spi_to_set_o      = timeout_error_set                                                ;
    assign spi_add_invalid_set_o = sync_address_error_set                                           ;

endmodule
