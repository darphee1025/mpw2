# Shared defaults; suite-specific files and options remain in each Makefile.
CONDA_ENV ?= jw
CONDA_RUN := conda run --no-capture-output -n $(CONDA_ENV)
SIM ?= verilator
COCOTB_HDL_TIMEUNIT := 1ns
COCOTB_HDL_TIMEPRECISION := 10ps
