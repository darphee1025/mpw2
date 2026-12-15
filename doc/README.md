# 文档目录

本目录参考 JWQ79612 工程的文档结构，保存本项目的输入资料、表格、设计报告和相关脚本。目录不存在表示尚未建立；需要时再建立，不代表相应设计或验证已经完成。

```text
doc/
├── inputs/
│   ├── demo/                     # 接口、寄存器及其他配置表格示例
│   │   ├── interface_demo.xlsx
│   │   ├── registers_demo.xlsx
│   │   ├── otp_config_demo.xlsm
│   │   └── dft_test_demo.xlsx
│   └── reference/
│       ├── specification/        # 竞品 PDF 和提取/重绘资料
│       │   ├── markdown/         # 竞品 PDF 提取结果
│       │   └── draw.io/          # 可编辑重绘图及其资料
│       ├── fpga_board/           # 板卡手册、原理图和引脚分配
│       └── ip/                   # 当前项目实际使用的其他 IP 资料
│           └── otp/              # 本项目的 OTP 宏参考资料与模型
├── outputs/
│   ├── <project>_analog_digital_interface.xlsx # 项目数模接口表
│   ├── <project>_registers_<category>.xlsx     # 项目寄存器表
│   ├── design_report/                  # 项目设计报告和相关图表
│   │   └── <project>_design_report.md   # 约定路径，按需生成
│   └── spi_ilb/                        # 现有 SPI/ILB 集成记录
└── scripts/                      # 表格、RTL、图表及文档辅助脚本
```

`inputs/demo/` 的示例与 JWQ79612 工程对应文件一致，只作为格式和工具接口参考；项目字段、地址及默认值必须依据本项目资料核对。`inputs/reference/specification/` 保存竞品原始资料，转换后的 Markdown 不替代 PDF，关键图表及时序应回看原件。

竞品 PDF、`draw.io/` 和转换后的 `markdown/` 位于 `inputs/reference/specification/`。其他 IP 资料按项目放在 `inputs/reference/ip/` 的相应子目录，本项目现有 OTP 资料位于 `ip/otp/`；FPGA 板卡资料仍在原目录。现有输出表格、图表和 `spi_ilb/` 记录保持原位置。

## 输出表格的来源

`<project>` 表示项目名称，`<category>` 表示实际寄存器类别或寄存器组，例如 `spec`、`user`、`otp`、`efuse`；现有项目也可保留已使用的组名。

| 输出 | 格式依据 | 项目内容依据 |
| --- | --- | --- |
| `<project>_analog_digital_interface.xlsx` | `inputs/demo/interface_demo.xlsx` | 项目数模接口需求、设计方案及相关 RTL / 接口资料 |
| `<project>_registers_<category>.xlsx` | `inputs/demo/registers_demo.xlsx` | 项目寄存器设计、竞品规格及已确认的字段语义 |
| OTP/eFuse 配置表（按需） | `inputs/demo/otp_config_demo.xlsm` | 当前项目配置及 IP 资料 |
| DFT/测试表（按需） | `inputs/demo/dft_test_demo.xlsx` | 当前项目 DFT、测试模式和接口定义 |

新建或更新表格时沿用对应 demo 的适用工作表、表头、公式和格式，以项目实际资料填充内容，回读核对，并在已有说明或变更记录中标明模板和输入来源。示例中的字段、地址和数值不自动成为项目需求。`otp_config_demo.xlsm` 含 VBA；按需处理时须保留所需宏文件格式，未经明确要求不运行宏。

设计规格和设计报告统一在 `outputs/design_report/` 管理，不另建 `design_spec/`。报告文件和 `svgs/` 图表按需生成；已有专项分析、验证记录和其他输出不自动等同于设计报告，也不因整理目录而合并或覆盖。当前目录建立不代表已有设计报告或已完成验证。
