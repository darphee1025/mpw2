# LBIST behavioral model integration

`filelist/dig_top_lbist_sim.f` enables `LBIST_SIM_MODEL` and includes the
behavioral model. `filelist/dig_top_otp_sim.f` also enables it, as does the
chip cocotb Makefile. Other simulation flows must add the define and model
source explicitly. The ordinary `filelist/dig_top.f` is the design file list;
the model is excluded when `SYNTHESIS` is defined even if the simulation
define is accidentally present.

The model is instantiated inside `lbist_top`, runs on the CRU LBIST clock and
uses system reset, independently of the core reset held during startup. Its
status outputs drive `lbist_top` only in model simulation. It reports success
after 70,000 enabled start cycles and cannot
detect faults. This is a stand-in for inserted LBIST logic, not a scan-chain,
signature, timing, or fault-coverage model. The real post-synthesis insertion
and status connection still need to be implemented and checked.

The three checked Page 1 fields are allocated from the highest payload
addresses downwards, with least-significant bytes at lower addresses:

| Physical addresses | Field | Width | Initial value |
|---|---|---:|---:|
| `0x76`–`0x79[5:0]` | `user_misr_signature` | 30 | `0x1ef09c55` |
| `0x72`–`0x75[6:0]` | `user_prpg_seed` | 31 | `0x12d4f169` |
| `0x70`–`0x71` | `user_pattern_count_data` | 16 | `0x1a88` |

`0x79[7:6]` and `0x75[7]` are reserved and zero. These initial values are
random test data, not calibrated LBIST signatures or proven engine settings.
The fixed-delay behavioral model accepts these ports but does not use them;
its 70,000-cycle duration does not depend on the pattern-count field.

The provisional enable allocation is physical Page 1 address `0x01[0]`,
which is bit 0 of checked payload byte 0. `model/otp/otp_init.txt` sets the
bit and contains Page 1 ECC and CRC; its other payload bits are zero. This
allocation needs confirmation before the OTP image is frozen. An invalid image
publishes zero, so the current startup policy skips LBIST on CRC failure.
The test drives the macro's logical read supplies, loads the file and checks
image validity without forcing OTP permission. Only the second, software-like
request is forced because its register connection is not implemented.
Logical supply stimulus does not validate the physical OTP interface.

The default filename is relative to the simulator working directory, which
must be the project root. The chip Makefile supplies an absolute path using
`OTP_INIT_FILE` because that simulation runs from its own directory. For
two-state Verilator, the local model tracks ROM/error overlay validity rather
than using X as a sentinel; initialization files must contain all 256 concrete
hex bytes. Four-state simulations retain the vendor overlay behavior.

Run from the project root:

```sh
conda activate jw
verilator --binary --timing -Wno-fatal --top-module tb_lbist_model_integration \
  --Mdir /private/tmp/jwq_lbist_model_build -f filelist/dig_top_otp_sim.f \
  sim/sv/tb_lbist_model_integration.sv
/private/tmp/jwq_lbist_model_build/Vtb_lbist_model_integration
/private/tmp/jwq_lbist_model_build/Vtb_lbist_model_integration +CORRUPT_OTP
```

The test checks startup reset hold, running and pass status, controller result,
the three values at the model interface, recovery and core reset release,
followed by a second run without a POR reset.
The `CORRUPT_OTP` run flips a CRC bit and checks image rejection, skipped LBIST
and core release under the present startup policy.

The TLE9180D-32QK datasheet section 10.3 and Table 30 describe diagnostic
self-tests entered through dedicated SPI commands and advise activating one
self-test at a time. They do not specify a comparable digital LBIST model or
the 70,000-cycle behavior; this integration cannot establish equivalence to
those diagnostic self-tests.
