# Excel demos

Files in this directory are examples for document and generation-tool
integration. They are not authoritative product definitions and must not be
used by a product CMake target without explicit content review and renaming.

The project generator copies these demos into a new project. They remain
examples only. Codex-extracted, reviewed project workbooks belong in
`doc/outputs/`; external specifications belong in `doc/inputs/reference/`.

Current examples retain legacy source content:

- `interface_demo.xlsx`: digital-top interface example.
- `otp_config_demo.xlsm`: OTP configuration example.
- `dft_test_demo.xlsx`: legacy factory/DFT command example.
- `registers_demo.xlsx`: register list and field-map example.
- `cru_clock_table.csv`, `cru_reset_table.csv`: clock/reset table examples.

These files require product-specific review before reuse.
