include ../../common/defaults.mk
export PYTHONPATH := $(CURDIR):$(CURDIR)/cases:$(abspath ../..):$(PYTHONPATH)
TOPLEVEL_LANG := verilog
TOPLEVEL := tb_reg_banks
COCOTB_TEST_MODULES := test_reg_banks
COMPILE_ARGS := --timing -Wno-fatal
ROOT := ../../../..
HDL := $(ROOT)/hdl
VERILOG_SOURCES := $(abspath $(HDL)/reg_bus/reg_bus_pkg.sv $(HDL)/reg_bus/reg_bus_if.sv $(HDL)/reg_bus/ilb_reg_bank_79803.sv $(HDL)/reg_bus/ilb_reg_bank_user.sv $(HDL)/otp_subsystem/reg_bus_buffer_master.sv $(HDL)/otp_subsystem/reg_bus_otp_buffer.sv $(HDL)/otp_subsystem/reg_bus_reg_ctrl.sv tb/tb_reg_banks.sv)
export SIM TOPLEVEL_LANG TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES COMPILE_ARGS
.PHONY: help test test-case sim lint cov wave wave-case clean
help:
	@printf 'Usage: make <target> [CONDA_ENV=jw] [SIM=verilator]\n'
	@printf '  %-64s %s\n' 'make help' 'Show supported commands and artifacts.'
	@printf '  %-64s %s\n' 'make test' 'Run ILB register/buffer cases; write results.xml and results/coverage.*.'
	@printf '  %-64s %s\n' 'make test-case CASE=test_otp_buffer_indirect' 'Run one case; archive its XML and log under results/single/<case>/.'
	@printf '  %-64s %s\n' 'make cov' 'Run tests and report functional coverage in results/coverage.json and coverage.md.'
	@printf '  %-64s %s\n' 'make lint' 'Run Verilator lint on register RTL and test wrapper.'
	@printf '  %-64s %s\n' 'make wave' 'Archive each case under results/module/waves/<case>/verilator/<timestamp>/.'
	@printf '  %-64s %s\n' 'make wave-case CASE=test_otp_buffer_direct' 'Archive a single named case and its log, XML, VCD and manifest.'
	@printf '  %-64s %s\n' 'make clean' 'Remove generated simulation files and results under this directory.'
test:
	$(CONDA_RUN) $(MAKE) sim
test-case:
	@test -n "$(CASE)" || (printf 'CASE is required; for example CASE=test_otp_buffer_indirect\n' && exit 2)
	$(CONDA_RUN) python run_one_case.py "$(CASE)"
sim:
	$(MAKE) -f $$(cocotb-config --makefiles)/Makefile.sim
cov: test
wave:
	$(CONDA_RUN) python run_wave_cases.py
wave-case:
	@test -n "$(CASE)" || (printf 'CASE is required; for example CASE=test_otp_buffer_direct\n' && exit 2)
	$(CONDA_RUN) python run_wave_cases.py $(CASE)
lint:
	$(CONDA_RUN) verilator --lint-only --timing --Wall -Wno-fatal --top-module $(TOPLEVEL) $(VERILOG_SOURCES)
clean:
	rm -rf sim_build sim_build_wave __pycache__ cases/__pycache__ tb/__pycache__ results.xml results dump.vcd
