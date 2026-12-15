# 数字 IC 项目工程目录

本说明参考 `project-setups` 的通用工程结构，介绍各目录的用途。工程指引见 [AGENTS.md](AGENTS.md)，仿真目录和工作流程分别见 [sim/README.md](sim/README.md) 和 [sim/AGENTS.md](sim/AGENTS.md)。

- **目录已经存在**：按其实际职责组织资料；已有项目的结构和入口可能不同，调整前先了解现有实现。
- **目录尚不存在**：表示当前工程还未建立该部分，不代表对应功能或验证已经完成。开展相关工作时按需创建和填充，不必为了凑齐结构建立空目录。
- **生成结果**：日志、报告和波形等可能由工具按运行配置生成；具体位置和结果以对应流程的实际输出为准。

## 通用目录结构

```text
<project>/
├── AGENTS.md              # 工程约束、skill 选择与工作指引
├── README.md              # 项目目录和入口说明
├── Makefile               # 模板工程的顶层入口
├── project.mk             # 模板工程的项目配置
├── setup.sh               # 模板工程的环境入口
├── hdl/                   # 可综合数字 RTL 与公共模块
├── filelist/              # 编译源文件清单
├── doc/
│   ├── inputs/            # demo、竞品规格和 FPGA 板卡资料
│   ├── outputs/           # 接口表、寄存器表和设计报告
│   ├── reference/         # 模板工程的参考资料位置
│   └── scripts/           # 文档和表格生成辅助脚本
├── env/                   # 环境配置和依赖说明
├── model/                 # 宏行为模型、协议模型及验证参考模型
├── sim/                   # 仿真、验证环境和结果
│   ├── AGENTS.md
│   ├── README.md
│   ├── cocotb/
│   └── results/           # 仿真时按需生成
├── fpga/                  # FPGA wrapper 和板级适配，按项目配置
└── syn/                   # 综合、形式等价、DFT 和 FPGA 实现配置
```

`project-setups` 的模板还可能提供特定模型预留目录；是否使用应由实际项目决定。模板中的示例 RTL、模型目录和测试用例不等于已完成产品设计或验证。`syn/` 和 `fpga/` 中的预留结构也不代表流程已配置或通过签核。

当前工程文档的实际目录、兼容路径和文件用途见 [doc/README.md](doc/README.md)。设计规格统一写入 `doc/outputs/design_report/<project>_design_report.md`；报告按需生成。

## 当前项目

当前 JWQ79803 MPW 工程已包含 `hdl/`、`filelist/`、`doc/`、`env/`、`model/` 和 `sim/`。数字顶层及核心相关文件位于 `hdl/top/`；接口、寄存器及竞品资料位于 `doc/inputs/` 和 `doc/outputs/`。模块级和芯片级验证入口请查看 [sim/README.md](sim/README.md) 及对应 suite 的说明。

当前根目录没有模板中的 `Makefile`、`project.mk`、`setup.sh` 和 `syn/`。`fpga/rtl` 提供通用顶层透传适配，`sim/cocotb/fpga` 提供 FPGA_VER 仿真；板卡引脚、时钟约束和 OTP 硬件适配尚未确定。

## FPGA wrapper 命名

FPGA 顶层 wrapper 放在 `fpga/rtl/`，文件和模块统一命名为 `<项目名>_fpga_wrapper.sv` 和 `<项目名>_fpga_wrapper`；本项目使用 `jwq79803_fpga_wrapper.sv`。板级适配、引脚和电压接口按实际规格配置。

## 环境与运行

本项目按 [AGENTS.md](AGENTS.md) 要求使用 `jw` 环境。执行前先查看对应 suite 的 `make help`、文件清单和工具依赖。示例：

```sh
conda activate jw
make -C sim/cocotb/chip help
```

不同 suite 的运行命令和输出位置可能不同；仿真结果只覆盖实际执行的设计、模型及场景。

## 公开快照说明

本仓库是独立的项目快照，不包含旧仓库提交历史。授权来源待确认的 OTP 宏仿真模型 `model/otp/otp_model256x8.sv`、授权 OTP IP、竞品和其他参考资料未包含；部分设计资料及验证流程依赖这些外部文件，使用前需自行取得授权并检查路径。signoff 示例及本机生成的绝对路径文件未纳入。项目文档中部分原始本地路径仅供溯源，需按实际环境调整。
