# FPGA adapter verification scope

The temporary `jwq79803_fpga_wrapper` passes the current `dig_top` interface through, with `FPGA_VER` enabled. There is no confirmed board clock, pin map, FPGA part or OTP replacement; this is an RTL simulation boundary, not a completed board design. `BUFG` is an ideal simulation model, and the OTP and LBIST are behavioral models. EHV is a direct passthrough; no 5 V signal may be connected to an FPGA I/O without a separately approved physical design.

- Register case: SPI read/write of 0x2d, CRC error rejection and reset restore, using the existing chip case and BFM. This does not cover the complete register map.
- Gate case: all IH/IL combinations on all three phases must remain off with the current top-level mode inputs tied low. This checks safe-off only; it cannot test active dead time or shutdown behavior.
- OTP case: with factory authorization, modify shadow-buffer locations 01/20/7f, check image invalidation, INFO write protection, invalid page error and LOAD_ALL restore from the simulated OTP image. This is not fuse programming.

Reference: TLE9180D-32QK datasheet Rev 1.21 sections 8.3 and 14.2 describes gate dead time/shoot-through and SPI, respectively. This test checks current safe-off and register transport only; no claim of active-gate equivalence or timing compliance can be made. OTP shadow-buffer protocol is project-specific and cannot be inferred from the competitor. Board reset/clock source, mode-control integration, physical OTP design, FPGA resource limits, I/O voltage and timing constraints remain to be specified.
