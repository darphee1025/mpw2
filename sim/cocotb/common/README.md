# Shared cocotb infrastructure

`defaults.mk` holds the common conda, simulator and timescale defaults. Each
suite retains its own Makefile, source list, test selection and simulator flags.

`run_output.py` mirrors a simulator's combined output to the terminal and its
log. `wave_archive.py` provides artifact moves, atomic relative links and Git
provenance. `module_wave_cases.py` runs individually selectable module cases;
the module-local scripts retain their own case lists. `cocotb_runner.mk` appends
project flags after the cocotb simulator Makefile for the chip flow.
`spi_module_bfm.py` holds the SPI frame codec and pin driver shared by the
`spi_slave` and `spi_reg_bus` module suites.

Chip and module wave runners share these utilities but retain their existing
result paths and simulator support. This project currently has no FPGA or pyuvm
suite; this directory does not by itself provide either flow.
