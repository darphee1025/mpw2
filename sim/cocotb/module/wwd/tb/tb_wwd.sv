`timescale 1ns/10ps

module tb_wwd (
    input  logic       clk_i,
    input  logic       rst_n_i,
    input  logic       service_i,
    input  logic       enable_i,
    input  logic       always_open_i,
    input  logic [2:0] count_i,
    input  logic [2:0] ratio_i,
    input  logic [1:0] period_i,
    output logic [4:0] loop_o,
    output logic       error_o,
    output logic       error_pulse_o,
    output logic       ok_pulse_o,
    output logic       timeout_pulse_o,
    output logic       fault_pulse_o,
    output logic       fault_o,
    output logic [7:0] cc_low_o,
    output logic [7:0] cc_mid_o,
    output logic [7:0] cc_high_o,
    output logic [4:0] prod_loop_o,
    output logic       prod_error_o,
    output logic       prod_timeout_o,
    output logic       prod_ok_o,
    output logic [7:0] prod_cc_low_o,
    output logic [7:0] prod_cc_mid_o,
    output logic [7:0] prod_cc_high_o
);
    // Accelerate the configurable period while preserving each timing ratio.
    wwd_core #(
        .UDLY           ( 1   ),
        .CLK_CYCLES_1MS ( 100 )
    ) u_wwd_fast (
        .clk_i                     ( clk_i           ),
        .rst_n_i                   ( rst_n_i         ),
        .rd_0x00_en_i              ( service_i       ),
        .wwd_en_i                  ( enable_i        ),
        .wwd_always_open_i         ( always_open_i   ),
        .wwd_count_i               ( count_i         ),
        .wwd_ratio_i               ( ratio_i         ),
        .wwd_period_i              ( period_i        ),
        .wwlc_o                    ( loop_o          ),
        .wwd_service_error_o       ( error_o         ),
        .wwd_service_error_pulse_o ( error_pulse_o   ),
        .wwd_service_ok_pulse_o    ( ok_pulse_o      ),
        .wwd_timeout_pulse_o      ( timeout_pulse_o ),
        .wwd_fault_set_pulse_o    ( fault_pulse_o   ),
        .wwd_fault_o              ( fault_o         ),
        .cc_lowb_o                ( cc_low_o        ),
        .cc_medb_o                ( cc_mid_o        ),
        .cc_highb_o               ( cc_high_o       )
    );

    // Unscaled 28 MHz count validates production parameters and long periods.
    wwd_core #(
        .UDLY           ( 1      ),
        .CLK_CYCLES_1MS ( 28_000 )
    ) u_wwd_prod (
        .clk_i                     ( clk_i            ),
        .rst_n_i                   ( rst_n_i          ),
        .rd_0x00_en_i              ( service_i        ),
        .wwd_en_i                  ( enable_i         ),
        .wwd_always_open_i         ( always_open_i    ),
        .wwd_count_i               ( count_i          ),
        .wwd_ratio_i               ( ratio_i          ),
        .wwd_period_i              ( period_i         ),
        .wwlc_o                    ( prod_loop_o      ),
        .wwd_service_error_o       ( prod_error_o     ),
        .wwd_service_error_pulse_o (                  ),
        .wwd_service_ok_pulse_o    ( prod_ok_o        ),
        .wwd_timeout_pulse_o      ( prod_timeout_o   ),
        .wwd_fault_set_pulse_o    (                  ),
        .wwd_fault_o              (                  ),
        .cc_lowb_o                ( prod_cc_low_o    ),
        .cc_medb_o                ( prod_cc_mid_o    ),
        .cc_highb_o               ( prod_cc_high_o   )
    );
endmodule
