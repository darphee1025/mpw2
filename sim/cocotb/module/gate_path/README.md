# Gate-path dead-time verification

Run `make help`, `make test`, or a single case, for example
`make test-case CASE=test_ih2_n_gh2`. The default environment is conda `jw`
and simulator is Verilator. `make wave` archives each of the six tests
separately with its log, result XML and manifest.

The tests drive the `gate_path` module directly. Each of IH1_N/GH1,
IH2_N/GH2, IH3_N/GH3, IL1/GL1, IL2/GL2 and IL3/GL3 has an independent
case. Each applies target-side settings 00, 01, 0E, 52, A5, A6 and FF,
sets the other direction to a varied value, starts with the complementary
output on, and checks every clock edge until the target turns on. The other
two high-side outputs stay on and are checked for interference. Changes occur
on a falling edge of a 35.72 ns clock; this is one input-to-clock phase, not a
full asynchronous timing sweep. The counter output uses the production UDLY.

Coverage counts only these 42 channel/configuration combinations; it is not
code coverage or comprehensive safety, diagnostic or system coverage. The
tests do not access the registers through SPI or verify the external analog
gate drivers. Currently `lbist_top` ties several gate-path operation enables
low, so these module tests cannot establish operation through the top-level
IH/IL and GH/GL pins.

The TLE9180D-32QK datasheet section 8.3 and table 11 specify separate HS and
LS settings shared by the three phases, 3 to 168 clock periods, and register
writes above A5 clipped to A5. The DUT clips the effective delay in
`dead_time_ctrl`, while `ilb_reg_bank_79803` currently stores the unmodified
write data. Thus register readback above A5 differs from the competitor and
is outside this direct module test. Physical dead time, oscillator tolerance,
and actual external FET turn-off behavior are not established here.
