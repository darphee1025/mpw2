# SPI 与三路 ILB 集成记录

## 2026-12-09 MPW 集成更新

本节为当前实现；下方 2026-11-28 记录保留作历史，不再作为当前地址分配。

| 系统地址 | bank | bank 本地地址 |
|---|---|---|
| 0x00–0x69 | 规格寄存器 | 原地址 |
| 0x6A–0x7F | OTP | 系统地址减 0x6A |
| 0x80–0xFF | 用户寄存器 | 系统地址减 0x80 |

- 地址窗口包含的空洞由各 slave 返回错误；不能将窗口内每个地址都当作有效寄存器。OTP 工作簿中原有 9 个寄存器对应系统地址 0x6A–0x72；当前 OTP RTL 还实现了其他本地偏移，需与工作簿统一。
- 用户寄存器中原写作 0xD0–0xDF 的 16 个状态项现改用本地偏移 0x50–0x5F，系统地址仍为 0xD0–0xDF。
- 软件页切换由 `spi_page_ctrl` 按寄存器表的 1、2、3 序列实现；CRC 错误和无效总线事务不能推进序列。直接帧地址位及 CRC 模式的 OTP 配置尚未接入。
- `lbist_top` 当前拒绝所有 OTP 寄存器写入，直到 OTP 编程授权方案接入；OTP 读请求可经过 ILB。
- 模式状态机和实际模拟保护反馈尚未接入，gate 仍保持关闭。WWD 已接到 SPI 服务脉冲和配置/状态寄存器，但配置模式尚未接入，正常软件配置尚未完成。monitor 未连接的模拟反馈为占位值，不代表保护已生效。
- 模拟 OTP 宏只用于仿真；数模接口电气连接、实际宏和 ASIC 签核不属于本次验证。
- `sim/sv/tb_lbist_spi_integration.sv` 可在 `conda activate jw` 后运行：

  ```sh
  verilator --binary --timing -Wno-fatal --top-module tb_lbist_spi_integration \
    --Mdir /private/tmp/mpw_lbist_spi_test -f filelist/dig_top.f \
    sim/sv/tb_lbist_spi_integration.sv
  /private/tmp/mpw_lbist_spi_test/Vtb_lbist_spi_integration
  ```

  该测试覆盖真实 SPI、规格及用户 bank、页切换、OTP 写拦截和 gate 禁用；WWD 服务连接使用仿真强制配置，因此不证明软件配置模式已经可用。

## 历史记录：2026-11-28 实现及地址

依据用户于 2026-11-28 指定的暂定分配，`spi_reg_bus_top` 将 SPI 主设备经 `reg_bus_matrix` 接至三个 `reg_bus_if.master` 接口。该顶层不包含实际寄存器 bank，也不提供 OTP 宏或现场写入授权。

| SPI 系统地址 | bank | 下游地址 | 说明 |
|---|---|---|---|
| 0x00–0x67 | spec | 原系统地址 0x00–0x67 | 窗口内未实现地址由 spec slave 返回错误 |
| 0x68–0x7F | OTP | 系统地址 − 0x68，即 0x00–0x17 | 现有 OTP 表只定义局部 0x00–0x08，对应系统 0x68–0x70；其余地址由 OTP slave 报错 |
| 0x80–0xFF | user | 原系统地址 0x80–0xFF | 窗口内未实现地址由 user slave 返回错误 |

每个 slave 必须遵守 `IPS/ILB_spec/doc/reg_bus_spec.md` v1.3：只有 `reg_req && reg_sel` 才构成有效访问，写操作只在无错误的完成沿提交，成功读在完成沿更新寄存读数据并保持。SPI 固定驱动上游 `reg_sel=1`，完成沿采样错误，下一拍采样读数据；matrix 对三个 slave 的 `reg_sel` one-hot 译码，保留最近一次成功读的来源。地址在等待期间保持不变。SPI 的页选择或帧地址位 7 决定系统地址位 7；例如要访问 user 的 0x80–0xFF 必须通过现有机制产生地址高位。

编译顺序：`hdl/reg_bus/reg_bus_pkg.sv`，`hdl/reg_bus/reg_bus_if.sv`，`hdl/common/async_fifo.sv`，`hdl/spi_slave_top/` 下 SPI 源码，`hdl/reg_bus/reg_bus_matrix.sv`，以及 `hdl/spi_slave_top/spi_reg_bus_top.sv`。每个模块只编译一次。

## 与现有寄存器表的差异

- 原项目规则和 OTP 工作簿中，OTP 局部 0x00–0x08 原映射为系统地址 0x26–0x2E。本次用户指定的映射改为 0x68–0x70；工作簿未改写，后续应统一系统地址说明。
- spec 表的 `user_reg` 0x6F 落入 OTP 窗口，不再由 spec bank 访问。此处对应 OTP 局部 0x07。表中其余 spec 地址落在 spec 窗口。
- user 表中 0x68–0x6E 的 7 个寄存器和 0x70–0x7F 的 16 个寄存器落入 OTP 窗口，不再由 user bank 访问，包括 `page1_en` 0x7F。它们的新地址及页切换实现尚未指定；不要假定现有软件页切换仍可通过 0x7F 操作。
- OTP 窗口总长度为 24 字节，而现有表只定义前 9 字节。其他 15 个地址的错误响应依赖未来实际 OTP slave 的实现；matrix 不检查字段地址或寄存器属性。

## 与 DRV8244-Q1 Rev C 的差异

依据项目机器内的 `IPS/ILB_reg/doc/inputs/reference/DRV8244-Q1_datasheet_RevC.pdf` 第 49 页，第 8.5.1–8.5.2 节；本项目 AGENTS.md 给定的本地 PDF 路径不存在。

- DRV8244 标准 SPI 帧为 16 位：8 位命令、8 位数据，命令含 6 位地址；此 SPI 实现使用 24 位帧、CRC3/CRC4、7 位帧地址加地址高位机制，不能直接兼容 DRV8244 标准帧。
- DRV8244 的写方向位为 0、读为 1；本 SPI 实现使用 1 写、0 读。
- DRV8244 在 SCLK 下降沿捕获 SDI、上升沿推出 SDO；本 RTL 使用上升沿捕获 MOSI、下降沿推进 MISO，采样边沿不同。
- DRV8244 在片选无效时 SDO 为高阻；本模块 `miso_o` 在空闲时钳为 0，是否由外部 PAD/scan 控制高阻尚未集成，不能据此认定符合竞品的引脚要求。
- DRV8244 标准帧输出首字节故障汇总、次字节是当前访问读数据（写为零）；本实现使用跨帧响应邮箱，写响应回送写数据。

ILB 是片内总线，以上 SPI 协议差异不因替换总线而自动改变。竞品支持性和系统取舍需独立确认。

## 验证范围

在 `conda jw` 使用 Verilator 和 cocotb：

- `cd sim/cocotb/module/spi_slave && make help && make lint && make cov && make wave`：SPI 与单个模拟 ILB slave。
- `cd sim/cocotb/module/spi_reg_bus && make help && make lint && make cov && make wave`：SPI 引脚到 matrix 与三个模拟 ILB slave，包括 256 个地址、边界、OTP 局部转换、等待态、读数据更新及错误隔离。

测试从设备是仿真模型，不是项目寄存器 RTL。测试不能证明真实寄存器读写属性、OTP 编程安全、实际宏、CDC 物理约束或 ASIC 签核。lint 命令保留 testbench 和常量比较警告，详见执行日志。
