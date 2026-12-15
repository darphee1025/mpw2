include ../../common/defaults.mk
export PYTHONPATH := $(CURDIR):$(CURDIR)/cases:$(abspath ../..):$(PYTHONPATH)
TOPLEVEL_LANG := verilog
TOPLEVEL := tb_wwd
COCOTB_TEST_MODULES := test_wwd
COMPILE_ARGS := --timing -Wno-fatal
HDL := ../../../../hdl
VERILOG_SOURCES := $(abspath $(HDL)/wwd/wwd_core.sv tb/tb_wwd.sv)
export SIM TOPLEVEL_LANG TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES COMPILE_ARGS
.PHONY: help test test-case sim lint cov wave wave-case clean
help:
	@printf 'Usage: make <target> [CONDA_ENV=jw] [SIM=verilator] [CASE=<test_name>]\n'
	@printf '  %-62s %s\n' 'make help' 'Show commands, cases and result locations.'
	@printf '  %-62s %s\n' 'make test' 'Run all WWD cases; results.xml and results/coverage.{json,md}.'
	@printf '  %-62s %s\n' 'make test-case CASE=test_fault_recovery' 'Run one case; archive XML/log under results/single/<case>/.'
	@printf '  %-62s %s\n' 'make cov' 'Run all cases and write functional coverage JSON/Markdown.'
	@printf '  %-62s %s\n' 'make lint' 'Run Verilator lint on WWD and test wrapper.'
	@printf '  %-62s %s\n' 'make wave' 'Run and archive VCD/log/XML/run.json separately under results/module/waves/<case>/.'
	@printf '  %-62s %s\n' 'make wave-case CASE=test_fault_recovery' 'Generate one independently archived waveform.'
	@printf '  %-62s %s\n' 'make clean' 'Remove generated build, results and traces.'
test:
	$(CONDA_RUN) $(MAKE) sim
test-case:
	@test -n "$(CASE)" || (printf 'CASE required\n' && exit 2)
	$(CONDA_RUN) python run_one_case.py "$(CASE)"
sim:
	$(MAKE) -f $$(cocotb-config --makefiles)/Makefile.sim
cov: test
lint:
	$(CONDA_RUN) verilator --lint-only --timing --Wall -Wno-fatal --top-module $(TOPLEVEL) $(VERILOG_SOURCES)
wave:
	$(CONDA_RUN) python run_wave_cases.py
wave-case:
	@test -n "$(CASE)" || (printf 'CASE required\n' && exit 2)
	$(CONDA_RUN) python run_wave_cases.py "$(CASE)"
clean:
	rm -rf sim_build sim_build_wave __pycache__ cases/__pycache__ tb/__pycache__ results.xml results dump.vcd
