/*=====================================================================
Project    : JWQ79803
File       : scd_monitor.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Six-channel short-circuit monitor integration
Description: Decodes SCD blank/filter timing, disables only threshold 0x7f
             channels, and instantiates structurally identical monitoring for
             six FETs in software-visible Err_scd order.
=======================================================================*/
`timescale 1ns/10ps

module scd_monitor #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk_i          ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i        ,// from rst_gen: active-low reset
    input  logic                                 enable_i       ,// from monitor_top: normal/self-test SCD enable
    input  logic [5:0]                           fet_on_i       ,// from monitor_top: {HS1,HS2,HS3,LS1,LS2,LS3}
    input  logic [5:0]                           compare_i      ,// from adc_subsystem: same Err_scd order
    input  logic [5:0]                           compare_valid_i,// from adc_subsystem: per-channel valid samples
    input  logic [2:0]                           blank_cfg_i    ,// planned from registers 0x11[4:2] f_bl_scd
    input  logic [1:0]                           filter_cfg_i   ,// planned from registers 0x11[1:0] f_fi_scd
    input  logic [47:0]                          threshold_i    ,// planned from registers: byte per Err_scd channel order
    output logic [5:0]                           fault_live_o   ,// to monitor_top: {HS1,HS2,HS3,LS1,LS2,LS3}
    output logic [5:0]                           fault_event_o   // to monitor_top: one-clock events in same order
);

    logic [15:0] blank_cycles  ;
    logic [15:0] filter_cycles ;
    logic [ 5:0] channel_enable;
    integer      channel       ;

    // Values are ceil(time * 28 MHz), so programmed protection is never shorter.
    always @(*) begin
        case (blank_cfg_i)
            3'b000:  blank_cycles = 16'd20;
            3'b001:  blank_cycles = 16'd28;
            3'b010:  blank_cycles = 16'd42;
            3'b011:  blank_cycles = 16'd56;
            3'b100:  blank_cycles = 16'd98;
            3'b101:  blank_cycles = 16'd140;
            3'b110:  blank_cycles = 16'd280;
            3'b111:  blank_cycles = 16'd420;
            default: blank_cycles = 16'd420;
        endcase
    end

    // Reserved/unknown timing is decoded to the longest safe filter.
    always @(*) begin
        case (filter_cfg_i)
            2'b00:   filter_cycles = 16'd35;
            2'b01:   filter_cycles = 16'd56;
            2'b10:   filter_cycles = 16'd107;
            2'b11:   filter_cycles = 16'd163;
            default: filter_cycles = 16'd163;
        endcase
    end

    // Threshold 0x7f disables only its matching FET channel.
    always @(*) begin
        channel_enable = '0;
        for (channel = 0; channel < 6; channel = channel + 1) begin
            channel_enable[channel] = enable_i & (threshold_i[(channel*8)+:8] != 8'h7f);
        end
    end

    genvar fet;
    generate
        for (fet = 0; fet < 6; fet = fet + 1) begin : g_scd_channel
            scd_channel #(
                .UDLY ( UDLY )
            ) u_scd_channel (
                .clk_i           ( clk_i                   ),
                .rst_n_i         ( rst_n_i                 ),
                .enable_i        ( channel_enable    [fet] ),
                .fet_on_i        ( fet_on_i          [fet] ),
                .compare_i       ( compare_i         [fet] ),
                .compare_valid_i ( compare_valid_i   [fet] ),
                .blank_cycles_i  ( blank_cycles            ),
                .filter_cycles_i ( filter_cycles           ),
                .fault_live_o    ( fault_live_o      [fet] ),
                .fault_event_o   ( fault_event_o     [fet] )
            );
        end
    endgenerate

endmodule
