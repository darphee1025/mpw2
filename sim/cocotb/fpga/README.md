# FPGA adapter cocotb simulation

`make help`, `make list-cases`, `make lint`, `make test`, or `make test-case CASE=test_otp_buffer_write_reload`. `make wave-case CASE=test_gate_safe_off` archives a single waveform. The default is Verilator and conda `jw`. Results live in `sim/results/fpga/`.

The executable hierarchy is `tb_fpga → jwq79803_fpga_wrapper → dig_top`, compiled with `FPGA_VER`. It uses an ideal BUFG and the local OTP/LBIST simulation models. `tb_fpga` injects the pre-existing OTP image and exports internal debug signals; shared chip BFMs are reused. The adapter is a generic interface pass-through and is not a verified FPGA board wrapper: no FPGA part, pin assignments, physical OTP replacement, clock constraints or board-specific voltage interfacing have been defined. EHV is direct only; no 5 V connection to an FPGA is implied. See `spec/verification.md` for case expectations and limits.
