include ../common/defaults.mk
ROOT := $(abspath ../../..)
WAVES ?= 0
SIM_BUILD ?= sim_build_$(SIM)
TOPLEVEL_LANG := verilog
COCOTB_TOPLEVEL := tb_fpga
CASE_NAMES := $(basename $(notdir $(sort $(wildcard cases/test_*.py))))
empty :=
space := $(empty) $(empty)
comma := ,
COCOTB_TEST_MODULES ?= $(subst $(space),$(comma),$(addprefix cases.,$(CASE_NAMES)))
VERILOG_SOURCES := $(addprefix $(ROOT)/,$(shell sed -n '/^hdl\//p' $(ROOT)/filelist/dig_top.f)) $(ROOT)/model/lbist/lbist_model.sv $(ROOT)/model/otp/otp_model256x8.sv $(ROOT)/fpga/rtl/jwq79803_fpga_wrapper.sv $(CURDIR)/tb/bufg_sim.sv $(CURDIR)/tb/tb_fpga.sv
OTP_IMAGE ?= $(ROOT)/model/otp/otp_init.txt
PROJECT_COMPILE_ARGS := +define+FPGA_VER +define+OTP_SIM_MODEL +define+LBIST_SIM_MODEL '+define+OTP_INIT_FILE=""' --timing -Wno-fatal
PROJECT_SIM_ARGS := +otp_image=$(OTP_IMAGE)
EXTRA_ARGS := --no-public-flat-rw --public-depth 1
FPGA_RESULTS_DIR := $(ROOT)/sim/results/fpga
PYTHONPATH := $(CURDIR):$(ROOT)/sim/cocotb/chip:$(PYTHONPATH)
ifeq ($(WAVES),1)
VERILATOR_TRACE := 1
endif
export SIM WAVES SIM_BUILD OTP_IMAGE TOPLEVEL_LANG COCOTB_TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES PROJECT_COMPILE_ARGS PROJECT_SIM_ARGS EXTRA_ARGS VERILATOR_TRACE FPGA_RESULTS_DIR PYTHONPATH
.PHONY: help list-cases test test-case sim lint cov wave wave-case clean
help:
	@printf 'Usage: make <target> [SIM=verilator] [CASE=<case>] [CONDA_ENV=jw] [OTP_IMAGE=<path>]\n'
	@printf 'FPGA_VER simulation; ideal BUFG, behavioral OTP/LBIST, no board pin mapping.\n'
	@printf '  %-54s %s\n' 'make help' 'Show commands and limitations.'
	@printf '  %-54s %s\n' 'make list-cases' 'List and validate case modules.'
	@printf '  %-54s %s\n' 'make test' 'Run all three cases; sim/results/fpga/coverage.{json,md} and simulation.log.'
	@printf '  %-54s %s\n' 'make test-case CASE=test_spi_rw_crc_reset' 'Run one case; results.xml and FPGA coverage/log.'
	@printf '  %-54s %s\n' 'make cov' 'Run cases; write directed scenario coverage (not code coverage).'
	@printf '  %-54s %s\n' 'make lint' 'Lint FPGA testbench and RTL; sim/results/fpga/lint.log.'
	@printf '  %-54s %s\n' 'make wave' 'Archive each case VCD, log, XML and manifest under sim/results/fpga/waves/.'
	@printf '  %-54s %s\n' 'make wave-case CASE=test_gate_safe_off' 'Archive one case VCD and matching evidence.'
	@printf '  %-54s %s\n' 'make clean' 'Remove FPGA simulation builds, results and wave archives.'
list-cases:
	@$(CONDA_RUN) python tools/discover_cases.py
test:
	$(CONDA_RUN) python run_tests.py
test-case:
	@test -n "$(CASE)" || (printf 'CASE required; use make list-cases\n' && exit 2)
	$(CONDA_RUN) python run_tests.py "$(CASE)"
sim:
	@test "$(SIM)" = verilator || (printf 'Only SIM=verilator is supported\n' && exit 2)
	$(MAKE) -f ../common/cocotb_runner.mk COCOTB_MAKEFILE=$$(cocotb-config --makefiles)/Makefile.sim
cov: test
lint:
	@mkdir -p "$(FPGA_RESULTS_DIR)"
	@$(CONDA_RUN) verilator --lint-only --timing --Wall -Wno-fatal --top-module $(COCOTB_TOPLEVEL) $(PROJECT_COMPILE_ARGS) $(VERILOG_SOURCES) > "$(FPGA_RESULTS_DIR)/lint.log" 2>&1 || (tail -40 "$(FPGA_RESULTS_DIR)/lint.log"; exit 1)
	@printf 'Lint completed with nonfatal warnings; see %s/lint.log\n' "$(FPGA_RESULTS_DIR)"
wave:
	$(CONDA_RUN) python run_wave_cases.py
wave-case:
	@test -n "$(CASE)" || (printf 'CASE required; use make list-cases\n' && exit 2)
	$(CONDA_RUN) python run_wave_cases.py "$(CASE)"
clean:
	rm -rf sim_build* __pycache__ cases/__pycache__ tools/__pycache__ results.xml results_wave.xml dump.vcd latest latest-verilator .fpga_wave.lock "$(FPGA_RESULTS_DIR)"
