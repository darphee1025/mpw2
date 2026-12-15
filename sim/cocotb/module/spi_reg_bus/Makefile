include ../../common/defaults.mk
export PYTHONPATH := $(CURDIR):$(CURDIR)/cases:$(abspath ../..):$(PYTHONPATH)
TOPLEVEL_LANG := verilog
TOPLEVEL := tb_spi_reg_bus
COCOTB_TEST_MODULES := test_spi_reg_bus
COMPILE_ARGS := --timing -Wno-fatal
ROOT := ../../../..
HDL := $(ROOT)/hdl
VERILOG_SOURCES := $(abspath $(HDL)/reg_bus/reg_bus_pkg.sv $(HDL)/reg_bus/reg_bus_if.sv $(HDL)/common/async_fifo.sv $(wildcard $(HDL)/spi_slave_top/*.sv) $(HDL)/reg_bus/reg_bus_matrix.sv tb/tb_spi_reg_bus.sv)
export SIM TOPLEVEL_LANG TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES COMPILE_ARGS
.PHONY: help test sim lint cov wave clean
help:
	@printf 'Usage: make <target> [CONDA_ENV=jw] [SIM=verilator]\n'
	@printf '  %-22s %s\n' 'make help' 'Show commands and artifact paths'
	@printf '  %-22s %s\n' 'make test' 'Run SPI and three-bank cocotb; results.xml and results/coverage.*'
	@printf '  %-22s %s\n' 'make cov' 'Run tests and generate results/coverage.json and coverage.md'
	@printf '  %-22s %s\n' 'make wave' 'Archive VCD, log, XML and run.json in results/module/waves/<scope>/verilator/'
	@printf '  %-22s %s\n' 'make lint' 'Run Verilator lint on SPI, matrix RTL and testbench'
	@printf '  %-22s %s\n' 'make clean' 'Remove generated simulation artifacts'
test:
	$(CONDA_RUN) $(MAKE) sim
sim:
	$(MAKE) -f $$(cocotb-config --makefiles)/Makefile.sim
cov: test
wave:
	$(CONDA_RUN) python ../run_wave.py
lint:
	$(CONDA_RUN) verilator --lint-only --timing --Wall -Wno-fatal --top-module $(TOPLEVEL) $(VERILOG_SOURCES)
clean:
	rm -rf sim_build sim_build_wave __pycache__ cases/__pycache__ tb/__pycache__ results.xml results dump.vcd
