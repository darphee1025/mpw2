######################################################################
# JWQ79803 MPW scan insertion / shift constraints (Synopsys DFT Compiler)
# Top: dig_top; units: ns. Use a clean DFT session.
######################################################################

# Scan target 10 MHz; use nominal 100 ns with no period margin.
# Tester target only: not a characterized product scan-frequency limit.
set SCAN_CLK            100.0
set test_default_period $SCAN_CLK
set SCAN_RISE           [expr {$SCAN_CLK * 0.45}]
set SCAN_FALL           [expr {$SCAN_CLK * 0.55}]

create_clock -name clk_scan -period $SCAN_CLK \
    -waveform [list $SCAN_RISE $SCAN_FALL] \
    [get_ports A2D_SCAN_CLK_VDD1P8V]

set_case_analysis 1 [get_ports A2D_SCAN_MODE_VDD1P8V]
set_clock_uncertainty 3.0 [get_clocks clk_scan]
# Keep scan_en/scan_fast controllable: DFT protocol owns shift/capture selection.
# All CRU scan muxes select this same scan clock, including SCK/CSN/ADC paths.
# No functional divider case analysis, generated divider clocks or asynchronous
# clock_groups are needed in this single-clock scan-shift scenario.

set_scan_configuration \
    -style multiplexed_flip_flop \
    -clock_mixing mix_clocks \
    -internal_clocks single \
    -add_lockup true \
    -lockup_type latch

set_dft_signal -view existing_dft -type ScanClock \
    -port A2D_SCAN_CLK_VDD1P8V -timing [list $SCAN_RISE $SCAN_FALL]
set_dft_signal -view existing_dft -type Reset \
    -port A2D_SCAN_RST_N_VDD1P8V -active_state 0
set_dft_signal -view existing_dft -type TestMode \
    -port A2D_SCAN_MODE_VDD1P8V -active_state 1
set_dft_signal -view spec -type ScanEnable \
    -port A2D_SCAN_EN_VDD1P8V -active_state 1

# Both ports already exist. Replace the RTL constant on DO0 during insertion.
set_dft_signal -view spec -type ScanDataIn -port A2D_SCAN_DI0_VDD1P8V
set_dft_signal -view spec -type ScanDataOut -port D2A_SCAN_DO0_VDD1P8V
set_scan_path -view spec c0 -scan_data_in A2D_SCAN_DI0_VDD1P8V -scan_data_out D2A_SCAN_DO0_VDD1P8V

# JWQ79803 compression target. Confirm the chain plan with DFT integration.
set_scan_compression_configuration -chain_count 4 -synchronize_chains all
set_dft_configuration -scan_compress enable
set_dft_signal -view spec -type TestMode \
    -port A2D_SCAN_FAST_VDD1P8V -active_state 1
