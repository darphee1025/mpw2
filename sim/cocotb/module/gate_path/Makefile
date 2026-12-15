include ../../common/defaults.mk
export PYTHONPATH := $(CURDIR):$(CURDIR)/cases:$(abspath ../..):$(PYTHONPATH)
TOPLEVEL_LANG := verilog
TOPLEVEL := gate_path
COCOTB_TEST_MODULES := test_gate_path
COMPILE_ARGS := --timing -Wno-fatal
HDL := ../../../../hdl/gate_path
VERILOG_SOURCES := $(abspath $(HDL)/dead_time_ctrl.sv $(HDL)/shoot_through_interlock.sv $(HDL)/half_bridge_path.sv $(HDL)/input_violation_filter.sv $(HDL)/input_pattern_monitor.sv $(HDL)/gate_path.sv)
export SIM TOPLEVEL_LANG TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES COMPILE_ARGS
.PHONY: help test test-case sim lint cov wave wave-case clean
help:
	@printf 'Usage: make <target> [CONDA_ENV=jw] [SIM=verilator] [CASE=<case>]\n'
	@printf 'Cases: test_ih1_n_gh1 test_ih2_n_gh2 test_ih3_n_gh3 test_il1_gl1 test_il2_gl2 test_il3_gl3\n'
	@printf '  %-50s %s\n' 'make help' 'Show commands, cases and result locations.'
	@printf '  %-50s %s\n' 'make test' 'Run six module cases; results.xml and results/coverage.{json,md}.'
	@printf '  %-50s %s\n' 'make test-case CASE=test_ih1_n_gh1' 'Run one case; archive under results/single/<case>/.'
	@printf '  %-50s %s\n' 'make cov' 'Run six cases and write directed functional coverage.'
	@printf '  %-50s %s\n' 'make lint' 'Run Verilator lint on gate_path.'
	@printf '  %-50s %s\n' 'make wave' 'Archive each VCD, XML, log and run.json under results/module/waves/<case>/.'
	@printf '  %-50s %s\n' 'make wave-case CASE=test_ih1_n_gh1' 'Archive one case waveform; requires Verilator.'
	@printf '  %-50s %s\n' 'make clean' 'Remove this suite’s generated builds, results and traces.'
test:
	mkdir -p results
	rm -rf results/coverage_cases
	rm -f results/coverage.json results/coverage.md
	$(CONDA_RUN) $(MAKE) sim
	$(CONDA_RUN) python coverage_report.py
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
