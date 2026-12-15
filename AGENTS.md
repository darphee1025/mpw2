# 项目工程指引

## 规格、竞品和设计决策

- 开始工作前检查项目已有规格、接口、寄存器资料和当前实现；区分已确认需求、设计假设和待确认问题。
- 项目指定竞品资料时，结合本次变更范围核对相关功能、时序和接口，记录来源、适用条件、一致点、差异及未确认项。竞品行为与本项目要求有区别时，不得自行将差异视为错误或已获批准的需求。
- 从系统角度划分数字与模拟职责，优先评估可由数字实现的功能，同时考虑模拟接口、时序、功耗、工艺和安全约束；具体分工依据项目规格确定。

## 开发环境与实现

- 按用户或项目指定的环境运行；项目未另行规定时，优先使用 `conda activate jw`，并说明环境或工具不可用的情况。
- 设计 RTL 必须可综合，遵循 `digital-designer-skill` 和项目编码规则；验证代码与设计 RTL 的要求分别处理。
- 常规功能 RTL 不将复位或时钟信号作为普通数据使用。时钟、复位生成与同步、项目明确允许的分频及 debug 时钟输出，按项目约束处理。
- 优先复用项目已有、功能和接口匹配的公共模块；时钟复位网络使用项目指定的结构、公共单元和约束，不假定其他工程已有同名模块或技术库。
- 数字核心、数模接口、寄存器总线及协议转换按项目既定架构和接口规格实现；不要擅自引入固定模块层级或总线协议。

## Skill 发现与来源

- 执行相关任务前，先从当前环境的可用 skill 列表查找并读取对应的本地 `SKILL.md`；已安装的本地 skill 优先，遵守当前版本和项目规则。
- 需要的 skill 不可用时，向用户说明缺失项；如已知来源则提供对应 GitHub 地址，供用户自行安装。不要擅自安装、覆盖或猜测来源；来源未知时明确标注，并继续不依赖该 skill 的可行工作。
- 以下地址是对应 skill 的上游来源，已安装时仍使用本地版本；本地版本可能含有上游没有的修改，安装或更新前应自行核对。

| Skill | 用途 | GitHub 来源 |
| --- | --- | --- |
| `architecture-diagrams` | 芯片和系统架构图、模块关系及交互式图表 | https://github.com/quangdangle/architecture-diagrams-skill/tree/main/architecture-diagrams |
| `drawio-skill` | 可编辑 draw.io 图、竞品图及截图重绘 | https://github.com/Agents365-ai/drawio-skill/tree/main/skills/drawio-skill |
| `spreadsheets:Spreadsheets` | 接口及寄存器 Excel 表格处理 | 由当前环境提供；来源待提供 |
| `digital-reg-generator` | 根据寄存器表及总线规格生成或更新 RTL | 待提供 |
| `interface-md-typora` / `register-md-typora` | 接口及寄存器 Markdown 文档 | 待提供 |
| `digital-designer-skill` | 可综合 RTL 设计与编码规则 | 待提供 |
| `digital-verify-skill` | Cocotb、pyuvm 和验证流程 | 待提供 |
| `digital-coverage-report-verilator` | Verilator 代码覆盖率报告 | 待提供 |
| `design-report-md-typora` | IC 设计报告的生成和更新 | 待提供 |

## 仿真、验证与文档

- 处理仿真、验证或相关设计报告任务时，先阅读 `sim/AGENTS.md`，按适用范围开展测试与迭代。
- 结果必须与实际运行范围、工具和配置一致；区分静态检查、仿真、覆盖率以及物理实现或硬件验证。
- 根据交付格式和任务需要，使用 `architecture-diagrams` 或 `drawio-skill` 绘制系统、数字模块及流程架构图；图中连接和层级应与已确认规格或当前 RTL 一致，并说明依据。
- 按用户要求绘制或重绘竞品图、截图时，使用 `drawio-skill`；优先利用 PDF 矢量信息，保留器件、引脚、文字、连接和相对布局，关键连线吸附端子，不用整张图片替代可编辑对象。导出后与原图逐项对照并说明差异。

## JWQ79803 MPW 项目约束

### 文档目录

- 文档目录和文件用途见 `doc/README.md`。项目数模接口表和寄存器表保存在 `doc/outputs/`；设计规格和设计报告统一使用 `doc/outputs/design_report/<project>_design_report.md`，不另建 `design_spec/`。已有专项资料保留其内容与位置，未经要求不覆盖或合并。
- `doc/inputs/reference/specification/` 保存竞品 PDF 及其 Markdown、draw.io 资料；`doc/inputs/reference/fpga_board/` 保存 FPGA 板卡和引脚资料；`doc/inputs/reference/ip/` 保存本项目其他 IP 资料；`doc/inputs/demo/` 保存表格示例。

### 文档输出与设计迭代

- `doc/outputs/<project>_analog_digital_interface.xlsx` 的格式依据是 `doc/inputs/demo/interface_demo.xlsx`，内容依据项目数模接口需求、设计方案和相关 RTL / 接口资料；核对名称、方向、位宽、默认值及模式。
- `doc/outputs/<project>_registers_<category>.xlsx` 的格式依据是 `doc/inputs/demo/registers_demo.xlsx`，内容依据项目寄存器设计、竞品资料和已确认语义；`<category>` 按项目实际选择，如 `spec`、`user`、`otp`、`efuse` 或现有寄存器组名。
- 按需使用 `otp_config_demo.xlsm` 和 `dft_test_demo.xlsx` 作为项目配置或测试表的格式依据；项目内容不从示例值推断。含 VBA 的模板须保留所需宏文件格式，未经明确要求不运行宏。
- 在输出表已有的说明或变更记录中写明对应 demo、项目输入资料及生成/更新说明；回读核对工作表、字段、地址、复位值、访问属性、公式与格式，记录冲突和待确认项。
- 使用 `digital-reg-generator`，结合 `digital-designer-skill` 和项目实际生成器，根据已确认的寄存器表、ILB 及协议规格生成或更新 RTL 和必要的文件清单；总线时序或 bank 语义缺失时标明待确认。
- 使用 `design-report-md-typora`，按适用情况结合接口与寄存器文档 skill，根据项目表格、设计资料、当前 RTL 和实际验证结果生成或更新统一设计报告。每轮仿真迭代记录真实结果，并对照竞品 PDF 逐项说明一致、差异和无法判断项；已确认需求、假设与仿真观察须分开。

### 竞品与运行环境

- 所有更改和重新实现均需对照 `doc/inputs/reference/specification/Infineon-TLE9180d-32qk-datasheet-en.pdf` 的相关要求，考虑是否符合竞品需求，并列出一致点、差异及尚无法确认的部分；可用 Markdown 提取文本，但关键图表及时序应核对 PDF 原文。
- 项目命令与仿真在 `conda activate jw` 环境下运行。

### 数字设计与时钟复位

- 从系统角度划分数模功能，以数字能够实现的功能放在数字侧为原则，并核对接口和约束。
- 设计 RTL 必须可综合；可复用的公共功能通过 common module 实例实现。
- CRU 必须独立负责数字系统的时钟与复位；所需 `clk_mux`、`clk_and`、`clk_or`、`clk_inv` 必须例化 common 中对应单元，每个 `create_clock` 和 `create_generated_clock` 所需定义点例化 `clk_buf`。
- 可综合 RTL 中禁止将复位信号用作数据，CRU 除外；禁止将时钟信号用作数据，CRU 分频和 debug 模块输出时钟除外。

### 数模接口与 OTP EHV

- 数字功能在 `dig_core.sv` 实现；数模接口输入和输出在 `scan_ctrl.sv` 处理，输入时钟、复位和以下 OTP EHV 信号除外。
- `A2D_OTP_EHV_VDD5P0V` 是 5 V 信号，只能直接连接 OTP 宏的 EHV 端口，禁止经过或连接任何 1.8 V 器件，包括 scan 控制、缓冲、隔离、复用、电平转换及数字逻辑。RTL 层级只允许无逻辑的导线穿接。
- 最终必须在宏集成、综合网表及物理实现中核对 EHV 的实际连接与器件耐压。当前 OTP 宏尚未例化，不得将 RTL 占位连线视为最终连接验证通过。

### 寄存器总线

- 寄存器 RTL 使用 `/Users/xiaodafei/project/IPS/ILB_spec/reg_bus_spec.md` 定义的 ILB (`reg_bus`) 接口。SPI、I2C 等外部总线先转换为 `reg_bus.master`，再连接寄存器的 `reg_bus.slave`。

## 寄存器的demo填写与生成

- 以 `doc/inputs/demo/registers_demo.xlsx` 为格式模板，生成或更新 `doc/outputs/xxx_registers_xxx.xlsx`。沿用 demo 的工作表名称与顺序、表头与列顺序、公式、单元格样式、行高、列宽和冻结窗格。说明和变更记录分别填写在已有的 `Info` 和 `History` 页。
- `IPREGLIST` 和 `IPREGMAP` 两张表的 `Address` 列都填 **OTP 本地偏移**。源表标题中的 `0x26 + 0xNN`，左项是本项目的 OTP 基地址，右项是写入表中的偏移。当前 9 个寄存器从 `otp_mode = 0x00` 到 `otp_state = 0x08`。系统集成时加一次 `0x26`，对应项目地址 `0x26–0x2E`。
- 保留源表的位定义、访问属性和复位语义。遇到冲突或缺项，在对应字段的 Description 或寄存器的 Comment 中注明原始定义、当前处理和待确认项。例如，源表的 command reserved `[7:3]` 与 `firecheck1byte[3]` 重叠，当前表暂按 reserved `[7:4]` 处理，仍待设计确认。
- 在 `conda activate jw` 环境用 `doc/scripts/gen_rtl_ilb_reg/excel_parser.py` 回读输出。按表头定位列，逐项核对字段地址与所属寄存器一致、位段覆盖和重叠情况，并对照 demo 检查格式。当前基线为 9 个寄存器、31 条字段记录（含保留位）。

## 数模接口表的 demo 填写与生成

- **版式**取自 `doc/inputs/demo/interface_demo.xlsx`。沿用 `Info`、`Usage`、`History`、`interface` 四页以及原有列顺序、表头样式、列宽和冻结窗格。`interface` 第 1 行为分区标题，第 2 行为 23 个列名，第 3 行起填写项目端口，A 列按项目分组合并。
- **方向与位宽**按数字顶层视角核对。当前项目中 `A2D_` 为数字输入，`D2A_` 为数字输出；端口名中的总线范围与 `Size` 一致。脚本沿用 demo 的 Direction 公式，检查顶层名和核心名是否重复，并在写入后逐格比对项目清单。当前清单包含 SPI、IO、ADC-dp、REG 四组，共 36 个端口。
- **调用示例**：在当前项目中对 Codex 说「按数模接口 demo，用当前 MPW 端口清单重新生成项目数模接口表」。也可以在项目根目录直接运行以下命令，输出为 `doc/outputs/JWQ79803_MPW_analog_digital_interface.xlsx`。

```sh
conda activate jw
node doc/scripts/gen_interface_workbook.mjs
```

## 补充：文档、HDL 与 PDF 提取指引

- 处理接口表、寄存器表、报告或相关生成任务时，先阅读 `doc/AGENTS.md`；处理 `hdl/` 下数字 RTL 的设计、修改或评审时，先阅读 `hdl/AGENTS.md`。两者与本文件共同生效；本项目的具体约束及既有路径优先。
- 需要将竞品、板卡或 IP 的 PDF 转换成可检索 Markdown 时，使用本地 `markitdown` skill；本机路径为 `/Users/xiaodafei/.codex/skills/markitdown/SKILL.md`，其他环境先查找本地可用 skill。原 skill 的 GitHub 来源尚待确认，不猜测地址。
- 新转换的 Markdown 默认与对应 PDF 放在同一目录，默认同名并使用 `.md` 扩展名；同名文件已存在时先核对，避免覆盖。已存在的 `markdown/` 资料、PDF 原件和相关引用保留原状，不因本规则迁移或删除。核对转换结果，关键图表、条件和时序回看 PDF，并记录版本、章节或页码。
- 表格、设计报告、图表、寄存器和总线 RTL 的来源、输出路径及检查方法见 `doc/AGENTS.md`。项目已采用 `hdl/reg_bus/`，沿用既有架构；不要为套用模板建立平行目录或移动文件。
