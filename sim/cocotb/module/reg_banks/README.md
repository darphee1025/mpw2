# 寄存器和 OTP buffer 验证

在项目根目录执行：

```sh
conda activate jw
cd sim/cocotb/module/reg_banks
make help
make lint
make test
make test-case CASE=test_otp_buffer_indirect
make cov
make wave
make wave-case CASE=test_otp_buffer_direct
```

`make test` / `make cov` 使用真实寄存器 RTL 和 ILB 接口，参考项目输出的三个 Excel 表；结果写入 `results.xml`、`results/coverage.json` 和 `results/coverage.md`。每次执行使用独立的 case 覆盖记录目录，不会把前一次运行的命中计入本次。

| Case | 内容 |
|---|---|
| `test_79803_defaults` | 对照 Excel 检查 86 个 79803 寄存器的复位值。 |
| `test_user_defaults` | 对照 Excel 检查 45 个用户寄存器的复位值，包括本地地址 0x50–0x5F。 |
| `test_79803_write_patterns` | 在配置模式下，对 40 个普通 RW/RMW 寄存器执行 00/55/AA/FF，并核对保留位。 |
| `test_79803_read_write_and_access` | 配置模式限制、RC 读清、RWC 硬件清除、非法地址。 |
| `test_user_read_write_and_access` | 对 20 个普通 RW/RMW 用户寄存器执行四种数据，检查部分只读与非法地址。 |
| `test_live_read_only_status` | 驱动非零硬件状态，核对 26 个规格、16 个用户及 7 个 OTP 状态寄存器的回读。 |
| `test_page_control_register_permissions` | 规格页配置位和帧地址模式的写入权限，以及 user 页寄存器。 |
| `test_bus_select_and_bank_isolation` | `reg_sel=0` 不产生访问；不同 bank 相同本地地址的数据独立。 |
| `test_reset_restores_defaults` | 写入后复位，检查三组寄存器和 buffer 的恢复。 |
| `test_otp_defaults_and_register_rw` | 对照 Excel 检查 20 个 OTP 控制寄存器；检查写掩码、非法值、只读、命令 W1P、硬件数据捕获和 W1C。 |
| `test_otp_buffer_direct` | 在 `PAGE_ALL=1` 配置下，对 0x01–0x7F 和 0x81–0xFF 共 254 字节写入并读回；检查保留地址、关闭第二页和 LOAD 冲突。 |
| `test_otp_buffer_indirect` | 通过 OTP 索引/数据寄存器测试跨页边界、保留地址和 LOAD 冲突。 |

波形按每个 case 分别保存在 `results/module/waves/<case>/verilator/<timestamp>/`，包含 `dump.vcd`、`results.xml`、`simulation.log` 和 `run.json`；`latest` 与 `latest-verilator` 链接指向该 case 的最后一次运行。测试失败仍保留该次波形和日志，命令返回失败。

## 范围与当前已知问题

- OTP 默认值对照中，控制器外部的 `busy_i=1`、`image_status_i=0x20` 是为匹配 Excel 所施加的输入假设；这不是 OTP 顶层 POR 时序或实际宏验证。
- 双页 buffer 用例实例化 `PAGE_ALL=1`，因此不代表当前 `dig_core` 中默认 `PAGE_ALL=0` 的容量；buffer 是数字 shadow RAM，不是对 OTP 熔丝的实际烧写。
- SPI 顶层目前拒绝 OTP 写请求；此处 OTP 寄存器和 buffer 写入从独立 ILB 验证环境施加，不能证明芯片 SPI 可以烧写。现有顶层 SPI 集成用例位于 `sim/sv/tb_lbist_spi_integration.sv`，其 OTP slave 是测试模型。
- `fm_6`（0x13）[7:6] 在 Excel 中为保留、默认 0、要求不要更改；现有 RTL 在配置模式下允许写入并读回。这使 `test_79803_write_patterns` 持续失败。TLE9180D 手册同样标记该位为保留并要求默认 0，但没有直接规定写 1 后硬件读回的行为。
- 软件可见状态的实时来源、OTP 物理宏、CDC 物理约束、综合和芯片签核不在本模块级测试范围内。
