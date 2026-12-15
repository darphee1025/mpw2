/*=====================================================================
Project    : JWQ79803
File       : direct_fault_monitor.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Direct and ADC-derived fault filter adapter
Description: Synchronizes asynchronous direct comparator levels, accepts
             already synchronous ADC-derived levels, filters persistent
             faults per source, and emits live levels plus first-confirmation
             events for centralized status mapping. Raw fast-off signals
             remain outside this clocked side path.
=======================================================================*/
`timescale 1ns/10ps

module direct_fault_monitor #(
    parameter integer UDLY             = 1 ,
    parameter integer DIRECT_FAULT_NUM = 22,
    parameter integer ADC_FAULT_NUM    = 8
) (
    input  logic                                 clk_i                 ,// from cru: 28 MHz monitor clock
    input  logic                                 rst_n_i               ,// from rst_gen: active-low reset
    input  logic [DIRECT_FAULT_NUM-1:0]          direct_fault_i        ,// from dig_core/input_adapter: asynchronous comparator levels
    input  logic [ADC_FAULT_NUM-1:0]             adc_fault_i           ,// from adc_subsystem: synchronous confirmed levels
    input  logic [(DIRECT_FAULT_NUM*16)-1:0]     direct_filter_cycles_i,// from monitor_top: per-direct-source filter cycles
    input  logic [(ADC_FAULT_NUM*16)-1:0]        adc_filter_cycles_i   ,// from monitor_top: per-ADC-source filter cycles
    output logic [DIRECT_FAULT_NUM-1:0]          direct_live_o         ,// to monitor_top: synchronized direct live levels
    output logic [DIRECT_FAULT_NUM-1:0]          direct_event_o        ,// to monitor_top: direct assertion events
    output logic [ADC_FAULT_NUM-1:0]             adc_live_o            ,// to monitor_top: ADC-derived live levels
    output logic [ADC_FAULT_NUM-1:0]             adc_event_o            // to monitor_top: ADC-derived assertion events
);

    logic [DIRECT_FAULT_NUM-1:0] direct_sync1;
    logic [DIRECT_FAULT_NUM-1:0] direct_sync2;

    genvar direct_index;
    genvar adc_index   ;

    // First synchronizer stage is the only metastability-facing register.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            direct_sync1 <= #UDLY '0;
        end else begin
            direct_sync1 <= #UDLY direct_fault_i;
        end
    end

    // Second synchronizer stage provides stable levels to monitor logic.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            direct_sync2 <= #UDLY '0;
        end else begin
            direct_sync2 <= #UDLY direct_sync1;
        end
    end

    generate
        for (direct_index = 0; direct_index < DIRECT_FAULT_NUM; direct_index = direct_index + 1) begin : g_direct_filter
            monitor_filter #(
                .UDLY          ( UDLY ),
                .COUNTER_WIDTH ( 16   )
            ) u_monitor_filter (
                .clk_i           ( clk_i                                            ),
                .rst_n_i         ( rst_n_i                                          ),
                .enable_i        ( 1'b1                                             ),
                .sample_valid_i  ( 1'b1                                             ),
                .fault_i         ( direct_sync2             [direct_index]          ),
                .filter_cycles_i ( direct_filter_cycles_i   [(direct_index*16)+:16] ),
                .fault_live_o    ( direct_live_o            [direct_index]          ),
                .fault_event_o   ( direct_event_o           [direct_index]          )
            );
        end

        for (adc_index = 0; adc_index < ADC_FAULT_NUM; adc_index = adc_index + 1) begin : g_adc_filter
            monitor_filter #(
                .UDLY          ( UDLY ),
                .COUNTER_WIDTH ( 16   )
            ) u_monitor_filter (
                .clk_i           ( clk_i                                      ),
                .rst_n_i         ( rst_n_i                                    ),
                .enable_i        ( 1'b1                                       ),
                .sample_valid_i  ( 1'b1                                       ),
                .fault_i         ( adc_fault_i           [adc_index]          ),
                .filter_cycles_i ( adc_filter_cycles_i   [(adc_index*16)+:16] ),
                .fault_live_o    ( adc_live_o            [adc_index]          ),
                .fault_event_o   ( adc_event_o           [adc_index]          )
            );
        end
    endgenerate

endmodule
