######################################################################
# JWQ79803 MPW functional synthesis constraints (Synopsys DC / SDC)
# Top: dig_top; units: ns.
# SPI targets: TLE9180D-32QK Rev 1.21 Table 7, pp. 34-35. PAD/board budgets need signoff.
######################################################################

# 10% period headroom: T_STA = T_nominal * 0.90 (frequency = f_nominal/0.90).
# This is an STA stress target, not a change to external operating limits.
set PERIOD_MARGIN 0.90
set OSC_PERIOD_NS [expr {1000.0 / 28.0 * $PERIOD_MARGIN}]
set SPI_PERIOD_NS [expr {100.0 * $PERIOD_MARGIN}]
# CSN is an event clock, not SCK/24. For a 24-bit, idle-low SCK frame:
# low time = lead + 23.5*SCK_period + lag = 35 + 2350 + 25 = 2410 ns.
# high gap = 330 ns; nominal period = 2740 ns (about 365 kframes/s).
# Stress both phases by 0.90: period=2466 ns, high=297 ns, low=2169 ns.
# Actual master must still meet lead>=35, lag>=25, gap>=330 ns;
# configuration-to-normal gap is >=1200 ns. CSN waveform is a timing model.
set CSN_PERIOD_NS [expr {(23.5 * 100.0 + 35.0 + 25.0 + 330.0) * $PERIOD_MARGIN}]
set CSN_HIGH_NS   [expr {330.0 * $PERIOD_MARGIN}]
# 50% SCK duty scenario. Min-high/min-low (37 ns each) need separate corners.
set MOSI_MAX_NS   [expr {$SPI_PERIOD_NS / 2.0 - 20.0}]
set MOSI_MIN_NS   [expr {20.0 - $SPI_PERIOD_NS / 2.0}]

# Source on a fresh linked ASIC dig_top, before hierarchy optimization.
# Set MPW_DADC_DIV before source for a separate static divider scenario.
if {![info exists MPW_DADC_DIV]} { set MPW_DADC_DIV 1 }
set mpw_sel [lsearch -exact {1 2 4 8} $MPW_DADC_DIV]
if {$mpw_sel < 0} { error "MPW_DADC_DIV must be 1, 2, 4 or 8" }

set_case_analysis 0 [get_ports {A2D_SCAN_MODE_VDD1P8V A2D_SCAN_EN_VDD1P8V A2D_SCAN_FAST_VDD1P8V}]
create_clock -name osc_clk -period $OSC_PERIOD_NS [get_ports A2D_CLK28M_VV1P8V]
create_clock -name spi_sck -period $SPI_PERIOD_NS [get_ports A2D_SCK_VDD1P8V]
create_clock -name spi_csn -period $CSN_PERIOD_NS -waveform [list 0 $CSN_HIGH_NS] [get_ports A2D_CSN_VDD1P8V]

# CRU buffer output hierarchy. ASIC pin=clk_o; FPGA BUFG pin=O.
create_generated_clock -name sys_clk \
    -source [get_ports A2D_CLK28M_VV1P8V] -divide_by 1 \
            [get_pins  u_dig_core/u_cru/u_sys_clk_buf/clk_o]

create_generated_clock -name spi_sck_clk \
    -source [get_ports A2D_SCK_VDD1P8V] -divide_by 1 \
            [get_pins u_dig_core/u_cru/u_spi_clk_buf/clk_o]

create_generated_clock -name spi_csn_clk \
    -source [get_ports A2D_CSN_VDD1P8V] -divide_by 1 \
            [get_pins u_dig_core/u_cru/u_spi_csn_clk_buf/clk_o]

# dig_core ties OSC2, CSA/SADC enables low and leaves user_reg_clk open.
# lbist_clk has no engine sink under SYNTHESIS. Revisit after insertion.
set mpw_sys [get_pins u_dig_core/u_cru/u_sys_clk_buf/clk_o]
create_generated_clock -name lbist_ctrl_clk -source $mpw_sys -divide_by 1 \
    [get_pins u_dig_core/u_cru/u_lbist_ctrl_clk_buf/clk_o]

# User bank 0x35[1:0], reset 00. Do not force the dynamic gate enable.
set_case_analysis [expr {$mpw_sel & 1}] [get_pins {u_dig_core/u_cru/u_dadc_clk/div_sel_i[0]}]
set_case_analysis [expr {$mpw_sel >> 1}] [get_pins {u_dig_core/u_cru/u_dadc_clk/div_sel_i[1]}]
# Both output muxes descend from div_buf. Neither output drives the other.
set mpw_div [get_pins u_dig_core/u_cru/u_dadc_clk_div_buf/clk_o]
set mpw_dadc [get_pins u_dig_core/u_cru/u_dadc_clk_buf/clk_o]
create_generated_clock -name dadc_div -source $mpw_sys -divide_by $MPW_DADC_DIV $mpw_div
create_generated_clock -name dadc_clk -source $mpw_div -divide_by 1 $mpw_dadc
create_generated_clock -name dadc_clkn -source $mpw_div -divide_by 1 -invert \
    [get_pins u_dig_core/u_cru/u_dadc_clkn_buf/clk_o]
create_generated_clock -name dadc_out -source $mpw_dadc -divide_by 1 [get_ports D2A_DADC_CLK_VDD1P8V]

# MOSI setup/hold target: 20 ns around SCK rising.
set_input_delay -clock spi_sck -clock_fall -max $MOSI_MAX_NS [get_ports A2D_MOSI_VDD1P8V]
set_input_delay -clock spi_sck -clock_fall -min $MOSI_MIN_NS [get_ports A2D_MOSI_VDD1P8V]

# MISO valid: 30 ns after SCK falling; first-bit access: 50 ns after CSN.
set_max_delay 30.0 -from [get_clocks {spi_sck spi_sck_clk}] -to [get_ports D2A_MISO_VDD1P8V]
set_min_delay 0.0  -from [get_clocks {spi_sck spi_sck_clk}] -to [get_ports D2A_MISO_VDD1P8V]
set_max_delay 50.0 -from [get_clocks {spi_csn spi_csn_clk}] -to [get_ports D2A_MISO_VDD1P8V]
set_min_delay 0.0  -from [get_clocks {spi_csn spi_csn_clk}] -to [get_ports D2A_MISO_VDD1P8V]
set_max_delay 50.0 -from [get_ports        A2D_CSN_VDD1P8V] -to [get_ports D2A_MISO_VDD1P8V]
set_min_delay 0.0  -from [get_ports        A2D_CSN_VDD1P8V] -to [get_ports D2A_MISO_VDD1P8V]

# Frame-boundary budgets: lag 25 ns, lead 35 ns. Keep hold checks.
set_max_delay 25.0 -from [get_clocks {spi_sck spi_sck_clk}] -to [get_clocks {spi_csn spi_csn_clk}]
set_min_delay 0.0  -from [get_clocks {spi_sck spi_sck_clk}] -to [get_clocks {spi_csn spi_csn_clk}]
set_max_delay 35.0 -from [get_clocks {spi_csn spi_csn_clk}] -to [get_clocks {spi_sck spi_sck_clk}]
set_min_delay 0.0  -from [get_clocks {spi_csn spi_csn_clk}] -to [get_clocks {spi_sck spi_sck_clk}]

# Independent oscillator/SPI families. Keep SCK and CSN together:
# separating them would override the frame-boundary max/min checks above.
# Async groups cut system<->SPI CDC timing; FIFO/mailbox CDC needs separate review.
set_clock_groups -asynchronous \
    -group [get_clocks {osc_clk sys_clk lbist_ctrl_clk dadc_div dadc_clk dadc_clkn dadc_out}] \
    -group [get_clocks {spi_sck spi_sck_clk spi_csn spi_csn_clk}]

# Technology-independent design rules; final PAD drive/load comes from DC setup.
set_clock_transition 1.0  [all_clocks]
set_max_fanout       40.0 [current_design]
set_max_transition   1.0  [current_design]
