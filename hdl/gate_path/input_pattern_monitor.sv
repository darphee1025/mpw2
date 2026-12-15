/*=====================================================================
Project    : JWQ79803
File       : input_pattern_monitor.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : Six-channel PWM input-pattern monitor integration
Description: Instantiates one simple diagnostic filter for each IH/IL
             violation bit. Generate removes duplicated counter logic while
             keeping filtering completely outside the GH/GL fast path.
=======================================================================*/
`timescale 1ns/10ps

module input_pattern_monitor #(
    parameter integer UDLY = 1,
    // 21 clocks at 28 MHz are approximately 750 ns.
    parameter logic   [7:0] FILTER_CYCLES = 8'd21
) (
    input  logic                                 clk_i            ,// from gate_path/CRU: 28 MHz diagnostic clock
    input  logic                                 rst_n_i          ,// from gate_path/rst_gen: active-low reset

    // Source: registers.in_diag_act, configuration address 0x01 bit 4.
    // Three-wire control should disable this monitor as required by the spec.
    input  logic                                 enable_i         ,// from registers 0x01[4] in_diag_act

    // Source: gate_path diagnostic mapping. Each bit is the OR of the
    // corresponding shoot-through level and early dead-time request level.
    // Order matches Err_indiag[7:2]:
    // [5] IH1, [4] IH2, [3] IH3, [2] IL1, [1] IL2, [0] IL3.
    input  logic [5:0]                           violation_level_i,// from gate_path: shoot-through/dead-time levels

    // Destination: Err_indiag[7:2] set inputs in registers/fault_status.
    // Each bit is a one-clock set event after FILTER_CYCLES bad samples.
    // This output must not be connected directly back into GH/GL fast logic.
    output logic [5:0]                           violation_event_o // planned to Err_indiag[7:2]: one-clock set events
);

    genvar channel;
    generate
        // This module contains no sequential behavior of its own. Each simple
        // child separates its counter always_ff from its event always_ff.
        // Channel index follows the input vector; no bit reorder occurs here.
        for (channel = 0; channel < 6; channel = channel + 1) begin : g_input_filter
            input_violation_filter #(
                .UDLY          ( UDLY          ),
                .FILTER_CYCLES ( FILTER_CYCLES )
            ) u_input_violation_filter (
                .clk_i             ( clk_i                         ),
                .rst_n_i           ( rst_n_i                       ),
                .enable_i          ( enable_i                      ),
                .violation_i       ( violation_level_i   [channel] ),
                .violation_event_o ( violation_event_o   [channel] )
            );
        end
    endgenerate

endmodule
