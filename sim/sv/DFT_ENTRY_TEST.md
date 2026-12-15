# DFT 模式进入测试

在项目根目录、`conda activate jw` 后运行：

```sh
python sim/sv/run_dft_entry.py
python sim/sv/run_dft_entry.py scan_mode
```

脚本编译真实 `lbist_top`、SPI、页选择及寄存器 RTL，每个 case 独立复位并使用 page 1，结果、编译日志和逐 case 日志保存在 `sim/results/dft_entry/<UTC时间>/`；任一 case 失败时返回非零。仿真固定模拟反馈为 0，不使用 force。

| Case | 系统地址 | user bank 本地地址 | 入口口令 | 检查的数字请求 |
|---|---:|---:|---:|---|
| scan_mode | 0xA2 | 0x22 | 0x33 | `o_scan_mode_out` |
| scan_fast | 0xA0 | 0x20 | 0x11 | `o_scan_fast_out` |
| iddq_en | 0xA3 | 0x23 | 0x44 | `o_en_iddq` |
| pll_bypass | 0xA1 | 0x21 | 0x22 | `o_pll_bypass` |

每项先写一个错误口令，检查请求为低；再写正确口令、经 SPI 读回，检查对应请求拉高且其他请求保持低。口令取自 `ilb_reg_bank_user.sv` 的字段说明。每项还检查非口令值退出、重新进入及复位清除。scan_mode 和 iddq_en 另外检查 factory 低电平时正确口令被拒绝、factory 拉低后已接受请求保持、factory 低时清除写入也被拒绝。

实现约定：受保护寄存器所有写入都要 factory 授权；无授权写入被忽略但总线仍返回成功。factory 高电平经过两级同步后允许写入；原始 factory 低电平同时直接撤销写权限，防止同步延迟期间再次写入。输入必须在写入采样沿附近稳定，实际 CDC、输入约束和门级实现需签核。factory 仅影响写权限，不门控已存储的口令或请求。scan_fast 和 pll_bypass 无 factory 写限制；写入非口令值或寄存器复位会清除请求。

当前请求状态使用 `lbist_top` 的 `i_rst_n`，在 `dig_core` 中连接 CRU `core_rst_n`；模拟 scan 反馈可切换 CRU 的时钟和复位。若进入 scan 后 `scan_rst_n` 被拉低，口令和请求也会复位；本测试不模拟这一反馈交接，需要明确系统级 scan 复位与保持方案。测试到的是 `lbist_top` 的数字请求，不是完整芯片的 scan 移位、PLL/OCC、IDDQ 电流测量或模拟端实际锁存。模式之间的先后依赖及模拟反馈握手也未定义。

2026-12-09 修复后四项通过，日志及 `summary.json` 位于 `sim/results/dft_entry/20261209T150146122280Z/`。原 SPI 集成基线单独运行通过。

## 与 TLE9180D-32QK 对照

- 竞品 Rev. 1.21 第 13.9 节规定自检模式通过多帧 SPI 序列进入，序列中断须重来；第 15.1.3.3 节给出自检模式使能/禁用位。本项目这里测试的是内部 DFT/生产测试口令和请求，不能直接等同其客户自检模式或认定协议兼容。
- 竞品公开资料第 15 章将 Global Test Mode 标为非客户使用；目前查阅的公开章节未提供这四个具体 DFT 入口口令或 scan/IDDQ/OCC 进入流程，无法据此证明相同或不同的内部实现。
