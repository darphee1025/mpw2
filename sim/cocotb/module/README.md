# Module cocotb suites

The existing suites are `gate_path`, `reg_banks`, `spi_reg_bus`, `spi_slave`,
`startup`, and `wwd`. Each suite's Makefile remains its execution entry point;
its existing tests are grouped in `cases/test_<suite>.py`. A suite with an SV
harness keeps it under `tb/`. `gate_path` tests the DUT directly and needs no
SV wrapper. Shared SPI pin-level helpers and simulation utilities live in
`../common/`.

Test names, supported Make targets, simulator support and result locations are
unchanged. Some test files retain local helpers and several separately named
tests; moving a file is not evidence of functional equivalence. Waveform
launchers retain their explicit case lists, which do not include coverage
summary tests. Standalone SV tests in `sim/sv/`, including the `startup`
`make integration` target, are separate flows. There are currently no FPGA or
pyuvm suites in this project.
