/*=====================================================================
Project    : JWQ79803
File       : wwd_core.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : SPI window watchdog core
Description: Implements window-boundary service checking, two-stage error and
             fault handling, atomic configuration updates at service boundaries,
             and a 24-bit successful-service interval snapshot.
=======================================================================*/
`timescale 1ns/10ps

module wwd_core #(
    parameter integer UDLY           = 1     ,
    parameter integer CLK_CYCLES_1MS = 28_000
) (
    input  logic                                 clk_i                    ,// from cru: 28 MHz digital clock
    input  logic                                 rst_n_i                  ,// from rst_gen: active-low asynchronous reset
    input  logic                                 rd_0x00_en_i             ,// from SPI decoder: one-clock watchdog service event
    input  logic                                 wwd_en_i                 ,// from register: watchdog enable level
    input  logic                                 wwd_always_open_i        ,// from register: bypass closed-window checking level
    input  logic [2:0]                           wwd_count_i              ,// from register: watchdog loop-count threshold select
    input  logic [2:0]                           wwd_ratio_i              ,// from register: closed-window ratio select
    input  logic [1:0]                           wwd_period_i             ,// from register: watchdog period select
    output logic [4:0]                           wwlc_o                   ,// to register/status: watchdog loop counter level
    output logic                                 wwd_service_error_o      ,// to error status: first-stage service error level
    output logic                                 wwd_service_error_pulse_o,// to diagnostics: one-clock bad-service event
    output logic                                 wwd_service_ok_pulse_o   ,// to diagnostics: one-clock valid-service event
    output logic                                 wwd_timeout_pulse_o      ,// to diagnostics: one-clock timeout event
    output logic                                 wwd_fault_set_pulse_o    ,// to fault control: one-clock fault-set event
    output logic                                 wwd_fault_o              ,// to fault control/status: watchdog fault level
    output logic [7:0]                           cc_lowb_o                ,// to register: service interval counter [7:0]
    output logic [7:0]                           cc_medb_o                ,// to register: service interval counter [15:8]
    output logic [7:0]                           cc_highb_o                // to register: service interval counter [23:16]
);

    localparam integer CNT_WIDTH = $clog2(CLK_CYCLES_1MS * 10);

    logic [          1:0] wwd_period_active_q;
    logic [          2:0] wwd_ratio_active_q ;
    logic [          2:0] wwd_count_active_q ;
    logic                 wwd_en_q           ;
    logic [CNT_WIDTH-1:0] period_cycles      ;
    logic [CNT_WIDTH-1:0] closed_cycles      ;
    logic [CNT_WIDTH-1:0] wwd_cnt            ;
    logic [          4:0] wwlc_max           ;
    logic [          4:0] wwlc_q             ;
    logic [         23:0] spi_cmd_cnt        ;
    logic [         23:0] spi_cmd_result     ;

    logic wwd_enable_pos;
    logic period_done   ;
    logic window_open   ;
    logic refresh_ok    ;
    logic refresh_error ;
    logic service_error ;
    logic fault_reached ;
    logic config_commit ;

    assign wwd_enable_pos = wwd_en_i && !wwd_en_q                                                 ;
    assign period_done    = wwd_cnt == period_cycles - 1'b1                                       ;
    assign window_open    = wwd_always_open_i || (wwd_en_i && (wwd_cnt >= closed_cycles))         ;
    assign refresh_ok     = wwd_en_i && rd_0x00_en_i && window_open                               ;
    assign refresh_error  = wwd_en_i && rd_0x00_en_i && !window_open                              ;
    assign service_error  = refresh_error || wwd_timeout_pulse_o                                  ;
    assign fault_reached  = (wwlc_q >= wwlc_max) || (service_error && (wwlc_q >= wwlc_max - 5'd2));
    assign config_commit  = !wwd_en_i || wwd_enable_pos || rd_0x00_en_i                           ;

    assign wwd_timeout_pulse_o       = wwd_en_i && period_done && !rd_0x00_en_i      ;
    assign wwd_service_error_pulse_o = service_error                                 ;
    assign wwd_service_ok_pulse_o    = refresh_ok                                    ;
    assign wwd_fault_set_pulse_o     = service_error && !wwd_fault_o && fault_reached;
    assign wwlc_o                    = wwlc_q                                        ;
    assign wwd_fault_o               = wwd_en_i && (wwlc_q >= wwlc_max)              ;
    assign cc_lowb_o                 = spi_cmd_result[7:0]                           ;
    assign cc_medb_o                 = spi_cmd_result[15:8]                          ;
    assign cc_highb_o                = spi_cmd_result[23:16]                         ;

    // The first-stage error is sticky across bad services and timeouts, but a
    // correct service clears it without waiting for the loop counter to recover.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) wwd_service_error_o <= #UDLY 1'b0;
        else if (!wwd_en_i || refresh_ok) wwd_service_error_o <= #UDLY 1'b0;
        else if (service_error) wwd_service_error_o <= #UDLY 1'b1;
    end

    // Configuration is transparent while disabled and is committed atomically on
    // enable or service. Consequently, active window boundaries never move midway
    // through an unserviced watchdog period.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) wwd_period_active_q <= #UDLY 2'b10;
        else if (config_commit) wwd_period_active_q <= #UDLY wwd_period_i;
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) wwd_ratio_active_q <= #UDLY 3'b101;
        else if (config_commit) wwd_ratio_active_q <= #UDLY wwd_ratio_i;
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) wwd_count_active_q <= #UDLY 3'b010;
        else if (config_commit) wwd_count_active_q <= #UDLY wwd_count_i;
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) wwd_en_q <= #UDLY 1'b0;
        else wwd_en_q <= #UDLY wwd_en_i;
    end

    always_comb begin
        case (wwd_period_active_q)
            2'b00:   period_cycles = CNT_WIDTH'(CLK_CYCLES_1MS);
            2'b01:   period_cycles = CNT_WIDTH'(CLK_CYCLES_1MS * 2);
            2'b10:   period_cycles = CNT_WIDTH'(CLK_CYCLES_1MS * 5);
            2'b11:   period_cycles = CNT_WIDTH'(CLK_CYCLES_1MS * 10);
            default: period_cycles = CNT_WIDTH'(CLK_CYCLES_1MS * 5);
        endcase
    end

    // Values represent the closed-window percentage. A service becomes legal from
    // closed_cycles through the final cycle of the selected watchdog period.
    always_comb begin
        case (wwd_ratio_active_q)
            3'b000:  closed_cycles = period_cycles * 50 / 100;
            3'b001:  closed_cycles = period_cycles * 60 / 100;
            3'b010:  closed_cycles = period_cycles * 70 / 100;
            3'b011:  closed_cycles = period_cycles * 75 / 100;
            3'b100:  closed_cycles = period_cycles * 80 / 100;
            3'b101:  closed_cycles = period_cycles * 90 / 100;
            3'b110:  closed_cycles = period_cycles * 92 / 100;
            3'b111:  closed_cycles = period_cycles * 95 / 100;
            default: closed_cycles = period_cycles * 90 / 100;
        endcase
    end

    always_comb begin
        case (wwd_count_active_q)
            3'b000:  wwlc_max = 5'd2;
            3'b001:  wwlc_max = 5'd4;
            3'b010:  wwlc_max = 5'd6;
            3'b011:  wwlc_max = 5'd8;
            3'b100:  wwlc_max = 5'd10;
            3'b101:  wwlc_max = 5'd12;
            3'b110:  wwlc_max = 5'd14;
            3'b111:  wwlc_max = 5'd16;
            default: wwlc_max = 5'd6;
        endcase
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) wwd_cnt <= #UDLY '0;
        else if (!wwd_en_i || rd_0x00_en_i || period_done) wwd_cnt <= #UDLY '0;
        else wwd_cnt <= #UDLY wwd_cnt + 1'b1;
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            wwlc_q <= #UDLY '0;
        end else if (refresh_ok) begin
            if (wwlc_q != 0) wwlc_q <= #UDLY wwlc_q - 1'b1;
        end else if (service_error) begin
            if (wwlc_q >= wwlc_max - 1'b1) wwlc_q <= #UDLY wwlc_max;
            else wwlc_q <= #UDLY wwlc_q + 5'd2;
        end else if (wwlc_q > wwlc_max) begin
            // A newly committed lower threshold clips the visible loop counter.
            wwlc_q <= #UDLY wwlc_max;
        end
    end

    // Count from WWD start or the previous correct service. Bad services preserve
    // the last valid result; only a correct service snapshots and restarts it.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) spi_cmd_cnt <= #UDLY '0;
        else if (!wwd_en_i || refresh_ok) spi_cmd_cnt <= #UDLY '0;
        else if (!(&spi_cmd_cnt)) spi_cmd_cnt <= #UDLY spi_cmd_cnt + 1'b1;
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) spi_cmd_result <= #UDLY '0;
        else if (refresh_ok) spi_cmd_result <= #UDLY spi_cmd_cnt;
    end

endmodule
