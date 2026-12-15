# Append project flags after cocotb supplies its simulator-specific VPI flags.
include $(COCOTB_MAKEFILE)
override COMPILE_ARGS += $(PROJECT_COMPILE_ARGS)
override SIM_ARGS += $(PROJECT_SIM_ARGS)
