# POR, OTP and LBIST startup verification

Use `make help`, `make cov`, `make wave`, and `make integration` under conda
environment `jw`. The directed module test instantiates the production CRU,
startup control, and LBIST controller. A simulated engine drives completion
and failure, while the controller's real watchdog is used for the timeout.
The OTP completion and LBIST enable inputs are driven by the testbench.

`make integration` elaborates `dig_core` with the supplied behavioral OTP
view and injects `crc_pass` at the OTP controller boundary to exercise success
and failure status. Both runs check that core reset is held until OTP load
finishes and that LBIST is skipped with the testbench's unpowered OTP. The model
reports invalid VRR and internal power off because the testbench does not
model its analog supplies; this test checks digital sequencing and injected
status only, not real OTP readout or CRC calculation.

`dig_core` now uses checked OTP payload byte 0 bit 0 for LBIST permission;
this allocation is provisional. The simulation model is connected, while
actual inserted LBIST logic is still absent. CRC failure invalidates the
payload, skips LBIST, and does not block startup under the current policy;
this behavior requires system-level confirmation.

The TLE9180D-32QK datasheet section 10.5.19 describes protection for its
power-up state machine, but the compared material does not establish an
equivalent OTP-to-LBIST boot sequence. This fixed startup scheme and its
non-blocking CRC/LBIST failure policy are project choices, not verified
competitor-equivalent behavior.
