# JWQ79803 MPW 综合约束

沿用 project-setups 的 syn 目录。config/sdc 已配置，其他目录和 Makefile 保留模板占位。参考工程为 ../jwq79803/syn/config/sdc。未确认标准单元库，因此没有移植指定 LAGCESM2HM 和禁用 AOI21 的库策略。

## 加载

从项目根目录启动 Synopsys DC，在 ASIC 版 dig_top 完成 link、保留 CRU 层级时加载，时间单位为 ns。每个场景从干净设计开始。功能模式示例为

```tcl
set MPW_DADC_DIV 1
source syn/config/sdc/jwq79803_mpw_func.sdc
report_clock
check_timing
```

- MPW_DADC_DIV 可取 1、2、4、8，默认 1，对应 user bank 本地 0x35[1:0] 的 00、01、10、11。逐场景核对分频相位及正反沿路径。保持配置静态，切换和启停另查。
- DFT Compiler 插链时单独加载 jwq79803_mpw_dft.sdc。沿用参考工程的 10 MHz、3 ns 不确定度、单通道及 4 条压缩内部链目标，待 DFT 确认。核查插链后 DO0 已替换常零驱动。jwq79803_mpw_dft_occ.sdc 仅转入同一移位场景，两者选一。当前没有 OCC capture 通路。
- 检查综合后 clk_buf 是否被优化，重新核对生成时钟源、门控检查、无时钟寄存器、未约束端点及例外路径。lbist_ctrl_clk 有控制器负载，lbist_clk 待引擎插入后补查。SADC 使能固定为 0，需区分停用逻辑和意外缺钟。

## 时序依据与边界

- 沿用参考工程的周期乘 0.90 策略。28 MHz 主钟按 32.143 ns，10 MHz SPI 按 90 ns。CSN 按 24 位帧建立事件时钟。SCK 和 CSN 保留双向时序检查。系统与 SPI 异步分组切断跨组分析，需另查 FIFO、握手、复位释放及跨域总线偏斜。
- 对照 doc/inputs/reference/specification/Infineon-TLE9180d-32qk-datasheet-en.pdf Rev. 1.21 表 7 第 34–35 页。采用 MOSI 建立/保持各 20 ns、MISO 有效 30 ns、首位访问 50 ns、片选提前/滞后 35/25 ns。MISO 指标条件为负载不超过 25 pF。当前用完整引脚预算，仍需扣除 PAD 和板级开销。
- 50% 占空比模型未覆盖 37 ns 最小高低电平角落。330 ns 帧间隔和配置转正常的 1.2 µs 由主机保证。RTL 在 CSN 高时将 MISO 拉低，竞品的 100 ns 关断指标需另核 PAD 输出使能。
- DADC 转发时钟已定义。数模返回数据和控制、门驱动、REG、OTP 宏自动脉冲及手动编程等接口仍需实际 IO 预算和宏时序视图。未对这些接口统一切假路径。工艺角、抖动、驱动负载、扫描协议和物理时序尚待集成签核。
