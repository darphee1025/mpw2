include ../../common/defaults.mk
export PYTHONPATH := $(CURDIR):$(CURDIR)/cases:$(abspath ../..):$(PYTHONPATH)
TOPLEVEL_LANG := verilog
TOPLEVEL := tb_startup
COCOTB_TEST_MODULES := test_startup
COMPILE_ARGS := --timing -Wno-fatal
HDL := ../../../../hdl
ROOT := $(abspath ../../../..)
VERILOG_SOURCES := $(abspath $(HDL)/common/clk_buf.sv $(HDL)/common/clk_mux.sv $(HDL)/common/clk_gate.sv $(HDL)/common/clk_inv.sv $(HDL)/common/clk_div_even.sv $(HDL)/common/areset_srelease.sv $(HDL)/common/bit_sync.sv $(HDL)/common/cdc_pulse.sv $(HDL)/common/bin_to_gray.sv $(HDL)/common/gray_to_bin.sv $(HDL)/common/edge_detect.sv $(HDL)/cru/rst_gen.sv $(HDL)/cru/clock_check.sv $(HDL)/cru/cru.sv $(HDL)/top/lbist_ctrl.sv $(HDL)/top/startup_ctrl.sv tb/tb_startup.sv)
export SIM TOPLEVEL_LANG TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES COMPILE_ARGS
.PHONY: help test sim lint cov wave wave-case integration clean
help:
	@printf 'Usage: make <target> [CONDA_ENV=jw] [SIM=verilator]\n'
	@printf '  %-32s %s\n' 'make help' 'Show available targets.'
	@printf '  %-32s %s\n' 'make test' 'Run startup/CRU/LBIST controller cases; results.xml.'
	@printf '  %-32s %s\n' 'make cov' 'Run cases; results/coverage.json and coverage.md.'
	@printf '  %-32s %s\n' 'make lint' 'Run Verilator lint on the test harness and DUT.'
	@printf '  %-32s %s\n' 'make wave' 'Archive each case VCD, log, XML, and run.json in results/module/waves/<case>/.'
	@printf '  %-32s %s\n' 'make wave-case CASE=test_lbist_fail' 'Archive one case; valid cases are in cases/test_startup.py.'
	@printf '  %-32s %s\n' 'make integration' 'Run dig_core CRC injection; logs in results/integration/.'
	@printf '  %-32s %s\n' 'make clean' 'Remove this suite’s generated artifacts.'
test:
	mkdir -p results
	rm -rf results/cases
	rm -f results/coverage.json results/coverage.md
	$(CONDA_RUN) $(MAKE) sim
	$(CONDA_RUN) python coverage_report.py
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
integration:
	mkdir -p results/integration
	cd $(ROOT) && $(CONDA_RUN) verilator --binary --timing -Wno-fatal --top-module tb_startup_integration --Mdir $(CURDIR)/results/integration/build -f filelist/dig_top_otp_sim.f sim/sv/tb_startup_integration.sv > $(CURDIR)/results/integration/build.log 2>&1
	cd $(ROOT) && $(CONDA_RUN) $(CURDIR)/results/integration/build/Vtb_startup_integration +CRC_FAIL=0 > $(CURDIR)/results/integration/crc_pass.log 2>&1
	cd $(ROOT) && $(CONDA_RUN) $(CURDIR)/results/integration/build/Vtb_startup_integration +CRC_FAIL=1 > $(CURDIR)/results/integration/crc_fail.log 2>&1
	@rg 'PASS OTP' results/integration/crc_pass.log results/integration/crc_fail.log
clean:
	rm -rf sim_build sim_build_wave __pycache__ cases/__pycache__ tb/__pycache__ results results.xml dump.vcd
