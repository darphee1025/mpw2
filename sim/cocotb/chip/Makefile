include ../common/defaults.mk
ROOT := $(abspath ../../..)
WAVES ?= 0
SIM_BUILD ?= sim_build_$(SIM)
TOPLEVEL_LANG := verilog
COCOTB_TOPLEVEL := tb_chip
CASE_FILES := $(sort $(wildcard cases/test_*.py))
CASE_NAMES := $(basename $(notdir $(CASE_FILES)))
empty :=
space := $(empty) $(empty)
comma := ,
COCOTB_TEST_MODULES ?= $(subst $(space),$(comma),$(addprefix cases.,$(CASE_NAMES)))
VERILOG_SOURCES := $(addprefix $(ROOT)/,$(shell sed -n '/^hdl\//p' $(ROOT)/filelist/dig_top.f)) $(ROOT)/model/lbist/lbist_model.sv $(ROOT)/model/otp/otp_model256x8.sv $(CURDIR)/tb/tb_chip.sv
OTP_IMAGE ?= $(ROOT)/model/otp/otp_init.txt
PROJECT_COMPILE_ARGS := +define+OTP_SIM_MODEL +define+LBIST_SIM_MODEL '+define+OTP_INIT_FILE=""'
PROJECT_SIM_ARGS := +otp_image=$(OTP_IMAGE)
LINT_COMPILE_ARGS := $(PROJECT_COMPILE_ARGS)
VERDI_HOME ?= $(NOVAS_HOME)
FSDB_PLI_DIR ?= $(VERDI_HOME)/share/PLI/VCS/LINUX64
VERDI ?= verdi
WAVE_ROOT := $(ROOT)/sim/results/chip/waves

ifeq ($(SIM),verilator)
PROJECT_COMPILE_ARGS += --timing -Wno-fatal
EXTRA_ARGS := --no-public-flat-rw --public-depth 1
ifeq ($(WAVES),1)
VERILATOR_TRACE := 1
endif
else ifeq ($(SIM),vcs)
ifeq ($(WAVES),1)
PROJECT_COMPILE_ARGS += +define+FSDB_DUMP +define+FSDB_TOP=tb_chip -P $(FSDB_PLI_DIR)/novas.tab $(FSDB_PLI_DIR)/pli.a
VERILOG_SOURCES += $(CURDIR)/tb/fsdb_dump.sv
endif
endif

export SIM WAVES SIM_BUILD OTP_IMAGE TOPLEVEL_LANG COCOTB_TOPLEVEL COCOTB_TEST_MODULES COCOTB_HDL_TIMEUNIT COCOTB_HDL_TIMEPRECISION VERILOG_SOURCES PROJECT_COMPILE_ARGS PROJECT_SIM_ARGS EXTRA_ARGS VERILATOR_TRACE
.PHONY: help list-cases test test-otp test-case sim lint cov wave wave-case verdi clean
help:
	@printf 'Usage: make <target> [SIM=verilator|vcs] [CASE=<case>] [CONDA_ENV=jw] [OTP_IMAGE=<path>]\n'
	@printf 'Default: Verilator; run in conda jw. VCS/FSDB requires VCS, Verdi PLI and licenses.\n'
	@printf '  %-62s %s\n' 'make help' 'Show usage and output paths.'
	@printf '  %-62s %s\n' 'make list-cases' 'List and statically validate independent cases.'
	@printf '  %-62s %s\n' 'make test' 'Run all cases with live output; results.xml and results/simulation.log.'
	@printf '  %-62s %s\n' 'make test SIM=vcs' 'Run all cases using VCS.'
	@printf '  %-62s %s\n' 'make test-otp' 'Run all test_otp_* chip cases using Verilator.'
	@printf '  %-62s %s\n' 'make test-otp SIM=vcs' 'Run all test_otp_* chip cases using VCS.'
	@printf '  %-62s %s\n' 'make test-case CASE=test_startup_por' 'Run one case with Verilator.'
	@printf '  %-62s %s\n' 'make test-case CASE=test_startup_por SIM=vcs' 'Run one case with VCS.'
	@printf '  %-62s %s\n' 'make test-case CASE=test_otp_fire_bit' 'Run factory SPI FIRE_BIT and readback.'
	@printf '  %-62s %s\n' 'make cov' 'Run all cases; results/coverage.json and coverage.md (scenario coverage).'
	@printf '  %-62s %s\n' 'make lint' 'Verilator lint; results/lint.log (warnings nonfatal).'
	@printf '  %-62s %s\n' 'make wave' 'Run each case with live output; archive VCD and matching results.'
	@printf '  %-62s %s\n' 'make wave SIM=vcs' 'Run each case and archive FSDB and matching results.'
	@printf '  %-62s %s\n' 'make wave-case CASE=test_startup_por' 'Archive one case VCD, XML, log, run.json.'
	@printf '  %-62s %s\n' 'make wave-case CASE=test_startup_por SIM=vcs' 'Archive one case FSDB, XML, log, run.json.'
	@printf '  %-62s %s\n' 'make verdi' 'Open latest VCS archive; check run.json for PASS/FAIL.'
	@printf '  %-62s %s\n' 'make verdi CASE=test_startup_por' 'Open latest VCS FSDB for the selected case.'
	@printf '  %-62s %s\n' 'make clean' 'Remove chip builds, results and wave archives.'
	@printf 'Waves: sim/results/chip/waves/<case>/<sim>/<timestamp>/; latest links may point to failures.\n'
	@printf 'FSDB: set VERDI_HOME or NOVAS_HOME, or set FSDB_PLI_DIR; logical OTP supplies are simulated.\n'
list-cases:
	@$(CONDA_RUN) python tools/discover_cases.py
test:
	$(CONDA_RUN) python run_tests.py
test-otp:
	$(CONDA_RUN) python run_tests.py --otp
test-case:
	@test -n "$(CASE)" || (printf 'CASE required; use make list-cases\n' && exit 2)
	$(CONDA_RUN) python run_tests.py "$(CASE)"
sim:
	@case "$(SIM)" in verilator|vcs) ;; *) printf 'Unsupported SIM=%s\n' "$(SIM)"; exit 2;; esac
ifeq ($(SIM),vcs)
	@command -v vcs >/dev/null || (printf 'VCS not found in PATH\n' && exit 1)
ifeq ($(WAVES),1)
	@test -f "$(FSDB_PLI_DIR)/novas.tab" -a -f "$(FSDB_PLI_DIR)/pli.a" || (printf 'FSDB PLI not found in %s; set VERDI_HOME, NOVAS_HOME or FSDB_PLI_DIR\n' "$(FSDB_PLI_DIR)" && exit 1)
endif
endif
	$(MAKE) -f ../common/cocotb_runner.mk COCOTB_MAKEFILE=$$(cocotb-config --makefiles)/Makefile.sim
cov: test
lint:
	@mkdir -p results
	@$(CONDA_RUN) verilator --lint-only --timing --Wall -Wno-fatal --top-module $(COCOTB_TOPLEVEL) $(LINT_COMPILE_ARGS) $(filter-out %/fsdb_dump.sv,$(VERILOG_SOURCES)) > results/lint.log 2>&1 || (tail -40 results/lint.log; exit 1)
	@printf 'Lint completed with nonfatal warnings; see results/lint.log\n'
wave:
	$(CONDA_RUN) python run_wave_cases.py
wave-case:
	@test -n "$(CASE)" || (printf 'CASE required; use make list-cases\n' && exit 2)
	$(CONDA_RUN) python run_wave_cases.py "$(CASE)"
verdi:
	@if [ -n "$(CASE)" ]; then \
		case " $(CASE_NAMES) " in *" $(CASE) "*) ;; *) printf 'Invalid CASE\n'; exit 2;; esac; \
		fsdb="$(WAVE_ROOT)/$(CASE)/latest-vcs/wave.fsdb"; \
	else fsdb="$(CURDIR)/latest-vcs/wave.fsdb"; fi; \
	command -v "$(VERDI)" >/dev/null || { printf 'Verdi not found: %s\n' "$(VERDI)"; exit 1; }; \
	test -f "$$fsdb" || { printf 'FSDB not found: %s\n' "$$fsdb"; exit 1; }; \
	cd "$(ROOT)" && "$(VERDI)" -sv -f "$(ROOT)/filelist/dig_top.f" "$(ROOT)/model/lbist/lbist_model.sv" "$(ROOT)/model/otp/otp_model256x8.sv" "$(CURDIR)/tb/tb_chip.sv" +define+OTP_SIM_MODEL +define+LBIST_SIM_MODEL '+define+OTP_INIT_FILE=""' -top tb_chip -ssf "$$fsdb"
clean:
	rm -rf sim_build sim_build_top sim_build_public sim_build_verilator sim_build_vcs sim_build_wave sim_build_wave_verilator sim_build_wave_vcs __pycache__ cases/__pycache__ cases/scenarios/__pycache__ tb/__pycache__ tools/__pycache__ results results.xml results_wave.xml dump.vcd dump.fsdb latest latest-verilator latest-vcs "$(WAVE_ROOT)"
