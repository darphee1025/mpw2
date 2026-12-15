# 文档与生成流程指引

本指引适用于 `doc/`：明确项目资料、生成物的来源与默认位置，以及从文档到 RTL 和验证的衔接。工程根目录 `AGENTS.md` 规定项目通用流程；RTL 编码和模块职责见 `hdl/AGENTS.md`，验证与仿真见 `sim/AGENTS.md`。

## 路径使用原则

- 下列路径按 JWQ79803 MPW 的已有目录组织；用户明确指定的路径和项目既有文件优先，不擅自迁移、覆盖或重复生成已有资料。
- `doc/` 下已有目录按照职责使用；缺失的文档目录在需要时建立。`hdl/` 中的功能目录仅在项目需要相应模块时建立，目录存在不代表功能已实现。
- 项目内容以已确认的需求和资料为依据；demo 提供格式与工具接口，不把示例名称、地址、配置或数值当作项目需求。保留输入原件，并记录来源、版本和待确认项。

## 输入资料

| 路径 | 用途 |
| --- | --- |
| `doc/inputs/demo/interface_demo.xlsx` | 数模接口表的格式模板。 |
| `doc/inputs/demo/registers_demo.xlsx` | 各类寄存器表的格式模板。 |
| `doc/inputs/demo/` 中其他示例及 `signoff/` | 按项目需要参考配置表、测试表、时钟复位表和签核清单。 |
| `doc/inputs/reference/specification/` | 竞品 datasheet 和其他规格原件；新转换的 Markdown 默认与对应 PDF 同目录保存；已存在的 `markdown/` 资料保留原位置，关键结论回看原件。 |
| `doc/inputs/reference/fpga_board/` | FPGA 板卡手册、原理图及引脚分布；新转换的 Markdown 默认与 PDF 同目录保存，已有 `markdown/` 资料保留原位置。 |
| `doc/inputs/reference/ip/` | 项目所需其他 IP 的规格、集成资料和模型等；新转换的 Markdown 默认与 PDF 同目录保存，已有 `markdown/` 资料保留原位置。 |

## 生成物及默认位置

| 生成物 | 依据与处理方式 | 默认位置 |
| --- | --- | --- |
| 项目数模接口表 | 复制或参考 `interface_demo.xlsx` 的结构和格式；按项目接口需求、设计方案及确认过的 RTL/接口资料填写，回读核对端口、方向和位宽等。 | `doc/outputs/<project>_analog_digital_interface.xlsx` |
| 项目寄存器表 | 复制或参考 `registers_demo.xlsx` 的结构和格式；根据竞品资料、项目需求和已确认设计填写地址、位域、访问属性、复位及描述，回读检查。 | `doc/outputs/<project>_registers_<category>.xlsx` |
| 项目配置表、DFT/测试表 | 按需参考 `otp_config_demo.xlsm`、`dft_test_demo.xlsx` 等示例及已确认的项目资料；保留所需格式，未经要求不运行 VBA。 | `doc/outputs/`，文件名按项目约定确定。 |
| 设计报告 | 结合接口表、寄存器表、规格、设计决策、当前 RTL 和实际验证结果，使用 `design-report-md-typora` 等适用 skill 生成或更新；写清来源、差异、假设及待确认项。 | `doc/outputs/design_report/<project>_design_report.md` |
| 设计报告引用的图表 | 根据已确认设计、RTL、表格或时序资料使用适用的绘图 skill 生成；核对图文与依据，报告使用相对路径引用。 | `doc/outputs/design_report/svgs/` |
| 寄存器及总线 RTL | 依据已确认的寄存器表、总线规格和地址映射，使用 `digital-reg-generator`、`digital-designer-skill` 与项目可用工具生成或实现；项目使用 ILB 时按架构处理寄存器 bank、译码、互连及接口。 | 使用项目现有 `hdl/reg_bus/`；OTP 专属寄存器和总线逻辑按现有架构位于 `hdl/otp_subsystem/`，项目或用户指定位置优先。 |
| 顶层、时钟复位及功能 RTL | 根据接口表、项目规格和已确认的模块划分设计或更新；核对端口、实例及模块连接。 | 使用现有 `hdl/top/`、`hdl/cru/`、`hdl/common/` 和相应功能目录，不为适配模板重建或迁移。 |
| filelist 与模块验证 | RTL 变更后同步更新实际使用的 filelist；依据规格和确认的设计意图建立或更新仿真用例与模块验证资料。 | `filelist/`；模块验证通常位于 `sim/cocotb/module/<module>/`，遵循 `sim/AGENTS.md` 和项目实际布局。 |

`<project>` 是项目名；`<category>` 表示实际寄存器类别或组，例如 `spec`、`user`、`otp`、`efuse`。只生成项目需要的类别。设计规格和设计报告统一放在 `design_report/`，不另建 `design_spec/`。

项目目前没有模板中的 `doc/Makefile` 文档工具入口。报告引用的图表按需保存到 `doc/outputs/design_report/svgs/`，并核对相对引用；目录不存在时按任务需要建立。

## 执行与检查

1. 查阅工程根目录、相关目录的 `AGENTS.md`，确认任务范围、输入版本、目标位置和项目约束；对照竞品时记录适用条件、一致点、差异及待确认项。
2. 使用对应 demo 生成表格，保留适用工作表、表头及列顺序、公式、样式和说明；记录来源和变更，回读检查，冲突或缺项标为待确认。
3. 生成 RTL 前检查实际脚本的适用范围、依赖、输入输出和副作用；若存在 `doc/scripts/README.md` 也应先阅读。`doc/scripts/gen_rtl_ilb_matrix/` 是空占位，不能声称已有可运行的 matrix 生成器；缺少工具时如实说明，按已确认规格实现和验证。
4. 核对 RTL 与表格的地址、位段、访问属性、复位及接口。互连的 master/slave 拓扑、地址范围、握手、错误和复位语义必须来自已确认规格，不能仅凭表格或目录名推断。
5. 同步相关实例、filelist、验证及设计报告；区分设计意图、已实现内容、实际检查结果、未覆盖范围和待确认项。脚本放在 `doc/scripts/`，生成的设计 RTL 不放在脚本目录。

## 项目规则与数据边界

- 项目竞品 PDF、ILB 总线、CRU、数模边界和 OTP EHV 等约束，以及接口与寄存器 demo 的项目填写规则，以根目录 `AGENTS.md` 为准。OTP 寄存器表中的本地偏移和系统基址按该文件的项目规则处理，不推广到其他寄存器类别。
- 原有 PDF、转换文本、专项文档和脚本保持原位；新生成内容前核对已有文件和引用。不要因为统一目录而删除、移动或覆盖资料。
