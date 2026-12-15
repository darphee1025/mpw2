# WWD 验证

在项目根目录或以下目录运行，工具使用 conda 的 `jw` 环境：

```sh
cd sim/cocotb/module/wwd
make help
make test                         # 全部 case，含产品时钟计数
make test-case CASE=test_fault_recovery
make cov                          # 功能覆盖统计
make wave                         # 各 case 独立保存波形与日志
make wave-case CASE=test_fault_recovery
make lint
```

`tb/tb_wwd.sv` 同时例化缩短周期和产品参数（每毫秒 28000 周期）的 WWD。缩短周期用于遍历全部窗口组合和边界，产品参数用于核对四种真实计数和 10 ms/95% 首次开放边界。随机参考模型固定种子 `0x79803`。结果位于 `results.xml`、`results/coverage.md`，独立波形位于 `results/module/waves/<case>/`。覆盖统计是测试自行定义的功能项，不是代码覆盖率或形式证明。

真实 SPI 链路另外由 `sim/sv/tb_lbist_spi_integration.sv` 验证。该测试因顶层配置模式尚未连通而强制 WWD 使能及开放窗口，只能证明被测链路，不能证明软件配置及故障反应闭环。详细结果和与 TLE9180D 的差异见项目 `doc/outputs/wwd_verification.md`。
