/*=====================================================================
Project    : JWQ79803
File       : spi_sync.sv
Author     : dfxiao
Date       : 2026-07-14
Function   : System-domain SPI protocol and register-bus engine
Description: Validates CRC3/CRC4 frames, forms the effective 8-bit address,
             holds one reg_bus request through ready, and atomically freezes
             the pipelined response and frame-result sideband events.
=======================================================================*/
`timescale 1ns/10ps

module spi_sync #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk_i                   ,// from cru: 28 MHz system/register-bus clock
    input  logic                                 rst_n_i                 ,// from cru: active-low system reset
    input  logic [25:0]                          cmd_data_i              ,// from command FIFO: {crc4_mode,direct_addr,frame[23:0]}
    input  logic                                 cmd_empty_i             ,// from command FIFO: empty level
    output logic                                 cmd_rd_en_o             ,// to command FIFO: one-clock dequeue event
    input  logic                                 page_sel_i              ,// from register page control: software address bit7
    input  logic [4:0]                           device_status_i         ,// from fault/status logic: response status[4:0]
    input  logic                                 timeout_abort_i         ,// from spi_slave_top: pending timed-out frame level
    reg_bus_if.master                            reg_bus                 ,// to registers: qualified request held through ready
    output logic [23:0]                          response_mailbox_o      ,// to spi_slave_miso: stable next-frame response
    output logic                                 frame_event_o           ,// to spi_slave_top: one-clock completed-frame event
    output logic                                 frame_valid_o           ,// to spi_slave_top: one-clock accepted-frame event
    output logic                                 protocol_error_o        ,// to spi_slave_top: one-clock protocol-error event
    output logic                                 err_spi_frame_set_o     ,// to spi_slave_top: one-clock frame-error set event
    output logic                                 err_spi_crc_set_o       ,// to spi_slave_top: one-clock CRC-error set event
    output logic                                 spi_add_invalid_set_o   ,// to spi_slave_top: one-clock bus/address-error set event
    output logic                                 rd_0x00_en_o            ,// to WWD: one-clock qualified 0x00 read service event
    output logic                                 timeout_abort_consumed_o // to spi_slave_top: one-clock timeout discard event
);
    typedef enum logic [2:0] {
        STATE_IDLE,
        STATE_CHECK,
        STATE_BUS_ACCESS,
        STATE_SAMPLE,
        STATE_RESPONSE
    } state_t;

    state_t      state_q              ;
    state_t      state_d              ;
    logic [23:0] frame_reg            ;
    logic        crc4_mode_reg        ;
    logic        direct_addr_reg      ;
    logic        bus_write_reg        ;
    logic [ 7:0] bus_addr_reg         ;
    logic [ 7:0] bus_wdata_reg        ;
    logic [ 7:0] response_data_reg    ;
    logic [ 4:0] response_status_reg  ;
    logic        response_crc4_reg    ;
    logic [ 2:0] command_crc3         ;
    logic [ 3:0] command_crc4         ;
    logic [ 2:0] response_crc3        ;
    logic [ 3:0] response_crc4        ;
    logic [20:0] response_payload_crc3;
    logic [19:0] response_payload_crc4;
    logic [ 7:0] effective_addr       ;
    logic        crc_error            ;
    logic        reserved_error       ;
    logic [ 4:0] success_status       ;
    logic [ 4:0] error_status         ;
    logic        bus_error_reg        ;

    // CRC logic stays combinational so checking and response assembly do not
    // add protocol-visible cycles.
    spi_crc3 #(
        .UDLY ( UDLY )
    ) u_spi_crc3_command (
        .data_i ( frame_reg      [23:3] ),
        .crc_o  ( command_crc3          )
    );
    spi_crc3 #(
        .UDLY ( UDLY )
    ) u_spi_crc3_response (
        .data_i ( response_payload_crc3 ),
        .crc_o  ( response_crc3         )
    );

    spi_crc4 #(
        .UDLY ( UDLY )
    ) u_spi_crc4_command (
        .data_i ( frame_reg      [23:4] ),
        .crc_o  ( command_crc4          )
    );
    spi_crc4 #(
        .UDLY ( UDLY )
    ) u_spi_crc4_response (
        .data_i ( response_payload_crc4 ),
        .crc_o  ( response_crc4         )
    );

    assign effective_addr = {direct_addr_reg ? frame_reg[7] : page_sel_i, frame_reg[22:16]};

    assign crc_error      = crc4_mode_reg ? (frame_reg[3:0] != command_crc4) : (frame_reg[2:0] != command_crc3);
    assign reserved_error = crc4_mode_reg ? (frame_reg[6:4] != 3'b000) : (frame_reg[6:3] != 4'b0000)           ;

    // The error response sets bit 3 of the five-bit status field.
    assign success_status = device_status_i           ;
    assign error_status   = device_status_i | 5'b01000;

    // State-derived request stays asserted with frozen payload until ready.
    assign reg_bus.reg_req   = state_q == STATE_BUS_ACCESS;
    assign reg_bus.reg_sel   = 1'b1                       ;
    assign reg_bus.reg_write = bus_write_reg              ;
    assign reg_bus.reg_addr  = bus_addr_reg               ;
    assign reg_bus.reg_wdata = bus_wdata_reg              ;

    assign response_payload_crc3 = {response_status_reg, bus_addr_reg[6:0], response_data_reg, bus_addr_reg[7]};
    assign response_payload_crc4 = {response_status_reg, bus_addr_reg[6:0], response_data_reg}                 ;

    // Reset to idle so the first FIFO entry starts a new transaction.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) state_q <= #UDLY STATE_IDLE;
        else state_q <= #UDLY state_d;
    end

    // An empty FIFO or a stalled bus holds the state. Illegal encodings recover to idle.
    always_comb begin
        state_d = state_q;
        case (state_q)
            STATE_IDLE: begin
                if (!cmd_empty_i) state_d = STATE_CHECK;
                else state_d = state_q;
            end
            STATE_CHECK: begin
                if (timeout_abort_i || crc_error || reserved_error) state_d = STATE_RESPONSE;
                else state_d = STATE_BUS_ACCESS;
            end
            STATE_BUS_ACCESS: begin
                if (reg_bus.reg_ready) state_d = STATE_SAMPLE;
                else state_d = state_q;
            end
            STATE_SAMPLE:   state_d = STATE_RESPONSE;
            STATE_RESPONSE: state_d = STATE_IDLE;
            default:        state_d = STATE_IDLE;
        endcase
    end

    logic [23:0] frame_reg_d               ;
    logic        crc4_mode_reg_d           ;
    logic        direct_addr_reg_d         ;
    logic        bus_write_reg_d           ;
    logic [ 7:0] bus_addr_reg_d            ;
    logic [ 7:0] bus_wdata_reg_d           ;
    logic [ 7:0] response_data_reg_d       ;
    logic [ 4:0] response_status_reg_d     ;
    logic        response_crc4_reg_d       ;
    logic        bus_error_reg_d           ;
    logic [23:0] response_mailbox_o_d      ;
    logic        cmd_rd_en_o_d             ;
    logic        frame_event_o_d           ;
    logic        frame_valid_o_d           ;
    logic        protocol_error_o_d        ;
    logic        err_spi_frame_set_o_d     ;
    logic        err_spi_crc_set_o_d       ;
    logic        spi_add_invalid_set_o_d   ;
    logic        rd_0x00_en_o_d            ;
    logic        timeout_abort_consumed_o_d;

    // Hold the transaction data and default every event low between qualifying cycles.
    always_comb begin
        frame_reg_d           = frame_reg;
        crc4_mode_reg_d       = crc4_mode_reg;
        direct_addr_reg_d     = direct_addr_reg;
        bus_write_reg_d       = bus_write_reg;
        bus_addr_reg_d        = bus_addr_reg;
        bus_wdata_reg_d       = bus_wdata_reg;
        response_data_reg_d   = response_data_reg;
        response_status_reg_d = response_status_reg;
        response_crc4_reg_d   = response_crc4_reg;
        bus_error_reg_d       = bus_error_reg;
        response_mailbox_o_d  = response_mailbox_o;

        cmd_rd_en_o_d              = 1'b0;
        frame_event_o_d            = 1'b0;
        frame_valid_o_d            = 1'b0;
        protocol_error_o_d         = 1'b0;
        err_spi_frame_set_o_d      = 1'b0;
        err_spi_crc_set_o_d        = 1'b0;
        spi_add_invalid_set_o_d    = 1'b0;
        rd_0x00_en_o_d             = 1'b0;
        timeout_abort_consumed_o_d = 1'b0;

        case (state_q)
            STATE_IDLE: begin
                if (!cmd_empty_i) begin
                    crc4_mode_reg_d   = cmd_data_i[25];
                    direct_addr_reg_d = cmd_data_i[24];
                    frame_reg_d       = cmd_data_i[23:0];
                    cmd_rd_en_o_d     = 1'b1;
                end else begin
                    // Hold data defaults while the FIFO is empty.
                end
            end

            STATE_CHECK: begin
                bus_write_reg_d     = frame_reg[23];
                bus_addr_reg_d      = effective_addr;
                bus_wdata_reg_d     = frame_reg[15:8];
                response_crc4_reg_d = crc4_mode_reg;
                if (timeout_abort_i) begin
                    response_data_reg_d        = '0;
                    response_status_reg_d      = error_status;
                    timeout_abort_consumed_o_d = 1'b1;
                end else if (crc_error || reserved_error) begin
                    response_data_reg_d   = '0;
                    response_status_reg_d = error_status;
                    frame_event_o_d       = 1'b1;
                    protocol_error_o_d    = 1'b1;
                    err_spi_crc_set_o_d   = crc_error;
                    err_spi_frame_set_o_d = reserved_error;
                end else begin
                    // Valid commands proceed to the bus.
                end
            end

            STATE_BUS_ACCESS: begin
                if (reg_bus.reg_ready) begin
                    bus_error_reg_d = reg_bus.reg_error;
                    frame_event_o_d = 1'b1;
                    if (reg_bus.reg_error) begin
                        response_data_reg_d     = '0;
                        response_status_reg_d   = error_status;
                        protocol_error_o_d      = 1'b1;
                        spi_add_invalid_set_o_d = 1'b1;
                    end else begin
                        response_data_reg_d   = bus_write_reg ? bus_wdata_reg : 8'h00;
                        response_status_reg_d = success_status;
                        frame_valid_o_d       = 1'b1;
                        rd_0x00_en_o_d        = !bus_write_reg && (bus_addr_reg == 8'h00);
                    end
                end else begin
                    // Hold the request and response state during waits.
                end
            end

            STATE_SAMPLE: begin
                if (!bus_write_reg && !bus_error_reg) begin
                    response_data_reg_d = reg_bus.reg_rdata;
                end else begin
                    // Writes and failed reads keep their response data.
                end
            end

            STATE_RESPONSE: begin
                response_mailbox_o_d = response_crc4_reg ? {response_payload_crc4, response_crc4} : {response_payload_crc3, response_crc3};
            end

            default: begin
                // Data registers hold while the state block recovers.
            end
        endcase
    end

    // Capture the FIFO head in IDLE for validation in CHECK.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) frame_reg <= #UDLY '0;
        else frame_reg <= #UDLY frame_reg_d;
    end

    // Keep the CRC mode captured with the dequeued frame.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) crc4_mode_reg <= #UDLY 1'b0;
        else crc4_mode_reg <= #UDLY crc4_mode_reg_d;
    end

    // Keep the address mode captured with the dequeued frame.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) direct_addr_reg <= #UDLY 1'b0;
        else direct_addr_reg <= #UDLY direct_addr_reg_d;
    end

    // Hold the decoded direction through the bus handshake and read-data sample.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) bus_write_reg <= #UDLY 1'b0;
        else bus_write_reg <= #UDLY bus_write_reg_d;
    end

    // Hold the effective address through bus access and response assembly.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) bus_addr_reg <= #UDLY '0;
        else bus_addr_reg <= #UDLY bus_addr_reg_d;
    end

    // Hold the command payload through bus waits for the write and its echo.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) bus_wdata_reg <= #UDLY '0;
        else bus_wdata_reg <= #UDLY bus_wdata_reg_d;
    end

    // Stage the write echo, sampled read data, or zero on error for the response.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) response_data_reg <= #UDLY '0;
        else response_data_reg <= #UDLY response_data_reg_d;
    end

    // Capture status on command rejection or bus completion for the response.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) response_status_reg <= #UDLY '0;
        else response_status_reg <= #UDLY response_status_reg_d;
    end

    // Keep the command's CRC format until its response is packed.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) response_crc4_reg <= #UDLY 1'b0;
        else response_crc4_reg <= #UDLY response_crc4_reg_d;
    end

    // Capture reg_error on the ready edge for the following read-data sample.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) bus_error_reg <= #UDLY 1'b0;
        else bus_error_reg <= #UDLY bus_error_reg_d;
    end

    // Publish the packed response in RESPONSE and hold it until the next update.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) response_mailbox_o <= #UDLY '0;
        else response_mailbox_o <= #UDLY response_mailbox_o_d;
    end

    // Pulse once when IDLE captures the FIFO head.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) cmd_rd_en_o <= #UDLY 1'b0;
        else cmd_rd_en_o <= #UDLY cmd_rd_en_o_d;
    end

    // Pulse on a CRC or reserved-bit rejection, or when the bus completes an access.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) frame_event_o <= #UDLY 1'b0;
        else frame_event_o <= #UDLY frame_event_o_d;
    end

    // Pulse on a bus completion with reg_error clear.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) frame_valid_o <= #UDLY 1'b0;
        else frame_valid_o <= #UDLY frame_valid_o_d;
    end

    // Pulse on a CRC, reserved-bit, or completed bus access error.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) protocol_error_o <= #UDLY 1'b0;
        else protocol_error_o <= #UDLY protocol_error_o_d;
    end

    // Pulse when the command check rejects nonzero reserved bits.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) err_spi_frame_set_o <= #UDLY 1'b0;
        else err_spi_frame_set_o <= #UDLY err_spi_frame_set_o_d;
    end

    // Pulse when the command check detects a CRC mismatch.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) err_spi_crc_set_o <= #UDLY 1'b0;
        else err_spi_crc_set_o <= #UDLY err_spi_crc_set_o_d;
    end

    // Pulse when a completed bus access reports reg_error.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) spi_add_invalid_set_o <= #UDLY 1'b0;
        else spi_add_invalid_set_o <= #UDLY spi_add_invalid_set_o_d;
    end

    // Pulse when a read of address 0x00 completes without error.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) rd_0x00_en_o <= #UDLY 1'b0;
        else rd_0x00_en_o <= #UDLY rd_0x00_en_o_d;
    end

    // Pulse when CHECK discards its command on a pending timeout.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) timeout_abort_consumed_o <= #UDLY 1'b0;
        else timeout_abort_consumed_o <= #UDLY timeout_abort_consumed_o_d;
    end

endmodule
