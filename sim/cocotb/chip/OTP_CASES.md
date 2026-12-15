# OTP 芯片级 case 对照

依据当前 `/Users/xiaodafei/project/IPS/ILB_OTP/sim/tests/test_otp_requirements.py` 的 41 个需求 case。以下映射表示场景设计，不自动表示已通过；实际状态查看当次 `results.xml` 和 coverage。测试从 chip SPI/ATE 引脚访问 OTP，通过 testbench 预装模拟 fuse 和只读观测；不改 OTP model 源码。

| 原 OTP case | 芯片 case | 范围 / 限制 |
|---|---|---|
| `por_vrruv_and_during_load` | `test_otp_por_vrruv_hold`, `test_otp_por_vrruv_interrupt` | 部分：芯片引脚和发布状态；没有逐周期核对所有内部索引 |
| `por_uv_qualification` | `test_otp_por_vrruv_qualification_restart` | 芯片实配置 |
| `por_uv_bypass` | — | 不可覆盖：芯片 wait_en 固定为 1 |
| `buffer_page1` | `test_otp_buffer_walk`, `test_otp_buffer_write_reload` | 单页：127 个可写位置、5 个模式、重载 |
| `buffer_page2` | `test_otp_buffer_page2` | 单页选 Page2：127 个可写位置、5 个模式、重载 |
| `buffer_page_all` | — | 不可覆盖：芯片 PAGE_ALL=0 |
| `load_byte_command` | `test_otp_load_byte` | 芯片 SPI，覆盖代表地址 |
| `load_byte_ate` | `test_otp_load_byte_ate` | 芯片 ATE 引脚及 SPI 捕获 |
| `fire_byte_auto` | `test_otp_fire_byte_patterns` | 00/01/5A/A5/FF，检查脉冲和读回 |
| `fire_bit_auto` | `test_otp_fire_bit_positions` | 0/1/3/5/7，检查脉冲和读回 |
| `fire_bit_ate` | `test_otp_fire_bit_ate` | 部分：单 bit 和权限；原项目测试三个位置 |
| `ecc_crc_nominal` | `test_otp_ecc_page1_nominal`, `test_otp_ecc_page2_nominal` | 分别选择单页；不覆盖同时双页 |
| `ecc_crc_page1_correct` | `test_otp_ecc_page1_correct` | 单页选 Page1 |
| `ecc_crc_page2_correct` | `test_otp_ecc_page2_correct` | 单页选 Page2 |
| `ecc_crc_page1_crc_error` | `test_otp_ecc_page1_crc_error` | 单页选 Page1 |
| `ecc_crc_page2_crc_error` | `test_otp_ecc_page2_crc_error` | 单页选 Page2 |
| `ecc_crc_ecc_disabled` | `test_otp_ecc_page1_ecc_disabled`, `test_otp_ecc_page2_ecc_disabled` | 分别选择单页 |
| `ecc_crc_ecc_disabled_page1_error` | `test_otp_ecc_page1_ecc_disabled_error` | 单页选 Page1 |
| `ecc_crc_ecc_disabled_page2_error` | `test_otp_ecc_page2_ecc_disabled_error` | 单页选 Page2 |
| `register_defaults` | `test_otp_por_register_readback` | 部分：chip SPI 在 OTP 完成、core 复位释放前不可访问 |
| `register_access` | `test_otp_register_access`, `test_otp_factory_access` | 厂测权限、RW/RO/W1C 和非法命令；逐项范围见源码 |
| `dual_page_crc_interrupt_and_retry` | — | 不可覆盖：芯片 PAGE_ALL=0 |
| `software_load_uv_retry` | `test_otp_software_load_uv_retry` | 部分：引脚中断、重新资格等待和 buffer 恢复 |
| `single_cycle_uv_during_read_high` | `test_otp_single_cycle_uv_during_read` | 只读内部观察配合芯片 VRRUV 引脚 |
| `ecc_multibit_crc_reject` | `test_otp_ecc_page1_multibit_reject` | CRC 拒绝多位数据；SEC 不保证双位检测 |
| `fire_bit_soak_max_failure` | `test_otp_fire_bit_soak_max_failure` | testbench 在模型上注入 programmability；非模拟 margin |
| `fire_bit_soak_retry_success` | `test_otp_fire_bit_soak_retry_success` | testbench 在模型上注入 programmability；非模拟 margin |
| `fire_byte_soak_max_failure` | `test_otp_fire_byte_soak_max_failure` | testbench 在模型上注入 programmability；非模拟 margin |
| `fire_byte_soak_retry_success` | `test_otp_fire_byte_soak_retry_success` | testbench 在模型上注入 programmability；非模拟 margin |
| `por_clock_plus_10` | `test_otp_por_clock_plus_10` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_minus_10` | `test_otp_por_clock_minus_10` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_plus_20` | `test_otp_por_clock_plus_20` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_minus_20` | `test_otp_por_clock_minus_20` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_plus_30` | `test_otp_por_clock_plus_30` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_minus_30` | `test_otp_por_clock_minus_30` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_plus_40` | `test_otp_por_clock_plus_40` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_minus_40` | `test_otp_por_clock_minus_40` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_plus_50` | `test_otp_por_clock_plus_50` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_minus_50` | `test_otp_por_clock_minus_50` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_plus_60` | `test_otp_por_clock_plus_60` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |
| `por_clock_minus_60` | `test_otp_por_clock_minus_60` | 固定时钟偏差；芯片 SPI 使用较慢测试时钟 |

其他来源：

- `test_ate_timing.py` 的 10 个 case 对应 `test_otp_ate_*`；芯片测试实际测量宏 CK 脉宽并判断 FF 模型边界，不等同于原测试的完整 setup/hold timing checker，也不证明真实宏容差。
- `test_otp_clock_drift.py` 的 `por_clock_plus_100`、`fire_clock_plus_100` 对应同名 `test_otp_...`，属于超范围观察；亚 100 µs 的烧写或资格等待不是规格通过。
- `test_otp_ecc_crc.py` 的三块数据及校验位纠错覆盖到 `test_otp_ecc_page1_correct`、`test_otp_ecc_page1_block2_correct`、`test_otp_ecc_page1_block3_correct`、`test_otp_ecc_page1_parity_correct`；原组件测试还检查更多内部数据位。
- `test_otp_buffer.py` 的 bus/LOAD 仲裁由 `test_otp_buffer_busy_arbitration`、两页单页 buffer case 部分覆盖；芯片没有 PAGE_ALL 双页 buffer。
- `test_otp_top.py` 的 register、FIRE retry、手动访问和 UV 重试由对应上述场景覆盖；芯片级不声称逐断言等同。
- `test_otp_vrruv.py` 的资格等待和重新开始由三个 POR VRRUV case 覆盖；无 wait_en=0 的芯片入口。
- `test_otp_stream.py` 的四个 stream case 未移植：`otp_stream_start_o` 在 `lbist_top` 固定为 0，芯片没有请求/数据接口；不可把内部强制驱动冒充真实芯片访问。

工厂授权：SPI OTP 写入只在同步后的 factory 使能时发起；已接受的多周期事务允许完成。ATE 的手动 WE 和 VPP 请求在 factory 无效时被阻断。factory 信号必须按接口约束保持稳定，特别是完整手动 CK 烧写脉冲期间。

物理限制：仿真中的 VPP/VRR/EHV 是逻辑值，实际 5 V EHV 必须直接进入 OTP 宏，尚需宏集成、综合网表、器件耐压和物理版图核对；不能用仿真证明电压、PVT、硅行为或原厂 specify timing。

## 启动 LBIST 通过后配置 Page 1 buffer

在 `sim/cocotb/chip` 运行 `make wave-case CASE=test_otp_buffer_after_lbist`。
默认镜像 `model/otp/otp_init.txt` 的物理地址 `0x01[0]` 暂作 LBIST 使能。
用例检查启动、镜像有效和核心复位释放，要求 `done=1`、`result=0`、`status=2'b10` 才进入工厂模式。
通过 SPI 的索引和数据寄存器（当前芯片地址 `0x74` 和 `0x75`）依次写入
`[0x02]=0x5A`、`[0x20]=0xA5`、`[0x40]=0x3C`，随后重新选址读回，并检查镜像有效位清零。未执行烧写或重载。

2026-12-15 在 jw 环境用 Verilator 5.052、35.72 ns 输入时钟、seed 1797313786 运行该用例，1/1 PASS。
[归档波形](../../results/chip/waves/test_otp_buffer_after_lbist/verilator/20261215T054918739638Z/wave.vcd) 显示 LBIST 于约 195.25 µs 启动，2695.68 µs 置 done，2695.72 µs 状态变为通过，2697.61 µs 核心复位释放，2699.41 µs 进入工厂模式，2700.41 µs 首次拉低 CSN。
本次使用固定延时 LBIST 行为模型，未覆盖故障注入、实际扫描链和物理 OTP。

TLE9180D-32QK Rev. 1.21 第 106 页 §13.5、§13.9 同样描述 SPI 配置与自检。其配置针对运行参数，自检通过 SPI 序列进入。本用例验证项目的上电 LBIST 与工厂 OTP 缓冲区访问，这两节未规定二者的先后关系。
