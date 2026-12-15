# dig_top chip integration verification

Run from this directory using `conda activate jw`. The Makefile also launches its Python entry points with `conda run -n jw`. `make help` lists all supported commands and `make list-cases` validates and lists cases without running a simulator.

```sh
make test                                    # all cases, Verilator
make test-otp                                # all test_otp_* chip cases
make test-case CASE=test_startup_por          # one case, Verilator
make test-case CASE=test_otp_fire_bit          # factory SPI FIRE_BIT and readback
make test-case CASE=test_otp_buffer_write_reload # buffer modification and LOAD_ALL
make test SIM=vcs                            # all cases, VCS
make test-case CASE=test_startup_por SIM=vcs  # one case, VCS
make cov                                     # directed scenario coverage (reruns tests)
make lint                                    # Verilator lint; warnings are nonfatal
make wave                                    # VCD per case
make wave SIM=vcs                            # FSDB per case
make wave-case CASE=test_startup_por          # one VCD
make wave-case CASE=test_startup_por SIM=vcs  # one FSDB
make verdi                                   # open latest VCS archive
make verdi CASE=test_startup_por             # open that case's latest VCS archive
```

VCS and FSDB require a working VCS installation/license and Verdi FSDB PLI. Set `VERDI_HOME` or `NOVAS_HOME`; the default PLI location is `$VERDI_HOME/share/PLI/VCS/LINUX64`. Override `FSDB_PLI_DIR` when the local installation differs. `make verdi` also requires `verdi` in PATH (or set `VERDI=/path/to/verdi`). VCS and Verdi are not provided by this project. Their compatibility with the current source and licensed environment must be established by running there.

Each `cases/test_*.py` file contains one independent Cocotb test. Shared OTP scenario implementations are under `cases/scenarios/`; these existing parameterized scenarios retain their checks and behavior. Common initialization, SPI pin-level transport, and the ATE pulse driver are under `tb/`, with the `tb_chip.sv` wrapper. Shared simulation defaults, logging and archiving utilities are under `../common/`. The DUT is the actual `dig_top`; OTP commands use SPI and ATE cases use the chip's manual pins. Testbench-only backdoor initialization seeds the behavioral macro's physical `otp` array while POR is asserted; ECC/CRC cases supply altered images, and retry tests temporarily change the behavioral model's `programmability`. These are digital test stimuli, not physical measurements. The OTP model source is not modified. Initializing its ROM override would mask later physical-program writes, so this testbench sets `romContentFile` empty and loads the OTP array instead. The default image is `model/otp/otp_init.txt`; `OTP_IMAGE=<absolute path>` selects a different baseline. Each case starts from a fresh 256-byte image.

The shared ILB package and interface come exclusively from `hdl/reg_bus`. Verilator uses `--no-public-flat-rw --public-depth 1` because exposing all internals generates invalid C++ for this version of the vendor model. See [OTP_CASES.md](OTP_CASES.md) for mapping to the IPS/ILB_OTP scenarios and chip-level gaps.

`make test`, `make test-otp`, `make test-case`, `make wave` and `make wave-case` show simulator and case logs live on the terminal while saving the same output to `simulation.log`. SPI frame RX is the response to the previous frame; decoded OTP transactions and normal SPI reads are also logged. `make test` writes `results.xml`, `results/simulation.log`, and `results/coverage.json` / `results/coverage.md`. The coverage describes passed **directed scenarios**, not code coverage. `make test-case` writes the same files for the selected case and replaces the previous report. `make wave` runs cases separately and stores each run in `sim/results/chip/waves/<case>/<sim>/<UTC timestamp>/` with `wave.vcd` or `wave.fsdb`, `results.xml`, `simulation.log`, and `run.json`. Missing artifacts and failure status are recorded; the command fails if a test fails or its waveform is missing. The `latest` and `latest-<sim>` links in this directory and each case's wave directory identify the last completed archive, including failed runs. Inspect `run.json` for the actual result. Wave runs share temporary simulator filenames and must not run concurrently in this directory.

The cases exercise repeated POR and sampled completion of the OTP load attempt, SPI frame/CRC/register path, user-page ADC threshold register readback, inactive threshold outputs, comparator-mode and bypass output pins, and all phase inputs under the current fixed-disabled gate configuration. Startup reset ordering is sampled every 1 µs; it is not a glitch-level reset proof. ADC threshold output is state-dependent, so register readback is checked separately from the expected zero output while ADC initialization is low.

## Limits and TLE9180D-32QK comparison

Reference: `doc/inputs/reference/specification/Infineon-TLE9180d-32qk-datasheet-en.pdf`, sections 5 and 8.3. Comparison is limited to features exercised here.

- Both use 24-bit MSB-first SPI frames and CRC3 (polynomial x³+x+1, initial register 100); tests exercise representative transfers and bad input CRC, not exhaustive timing or the full register map.
- The reference specifies operational gate outputs, shoot-through protection and programmable dead time. Here `lbist_top.sv` ties output enable, normal mode and related gate inputs inactive; the chip test confirms only the present off state. Module tests of gate_path do not establish chip-level gate operation.
- The reference has an integrated window watchdog. This suite does not establish chip watchdog operation; configuration inputs are not yet fully integrated in the current design.
- The test drives logical OTP supplies and initializes the behavioral model's physical array; FIRE tests also hold logical VPP high. These digital values do not establish real macro supply behavior or the physical 5 V EHV connection.
- The initial image enables LBIST via provisional Page 1 physical `0x01[0]`; startup observes the model run before core release. Failure injection and physical scan-chain coverage are not covered. Analog ADC behavior, physical pads, CDC/signoff and silicon timing remain outside this RTL test.
- Verilator lint is nonfatal and can emit many pre-existing warnings. In particular `adc_subsystem.sv` leaves `hv_adc_top` inputs `sd_uv_cb`, `inh_n` and `trim_adc_offset` unconnected; the latter module has implicit signals and width warnings. These require design review before treating ADC function as verified.
