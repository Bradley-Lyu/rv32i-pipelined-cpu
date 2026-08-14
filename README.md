# RV32I Five-Stage Pipeline CPU

## English

A compact Verilog-2001 implementation of an in-order, single-issue, five-stage RISC-V processor. The project focuses on undergraduate computer-architecture concepts: pipeline registers, RAW hazards, forwarding, load-use stalls, branch prediction, precise recovery, and self-checking RTL verification.

The design evolved from an educational starter datapath and was substantially refactored into the current architecture. Unused compatibility modules and historical variants are intentionally excluded so the repository presents one clear implementation.

### Highlights

- Five stages: IF, ID, EX, MEM, and WB
- 16-instruction RV32I subset
- EX/MEM and MEM/WB forwarding
- One-cycle interlock for an immediate `lw` consumer
- Forwarding for branch operands, store addresses, and store data
- 16-entry direct-mapped branch target buffer (BTB)
- Two-bit saturating direction counters
- EX-stage prediction verification and valid-bit recovery
- Separate positive-edge instruction and data memories
- Directed, randomized, and application-level self-checking tests
- Measured weighted useful IPC: **0.783** on the three included applications

### Supported instructions

| Class | Instructions |
|---|---|
| Register ALU | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra` |
| Immediate ALU | `addi`, `ori` |
| Memory | `lw`, `sw` |
| Control flow | `beq`, `bne`, `jal`, `jalr` |

This is deliberately a small teaching core, not a complete RV32I implementation. It does not contain CSRs, exceptions, interrupts, caches, privilege modes, or a bus interface.

### Architecture

```text
        prediction metadata
              │
PC → IM → IF/ID → decode/RF → ID/EX → ALU/branch → EX/MEM → DM → MEM/WB → RF
      ▲                              │       │                    │
      └──────── BTB prediction ──────┘       └── EX/MEM forward ─┤
                                             MEM/WB forward ─────┘
```

Pipeline data and control travel together through `IDEX`, `EXMEM`, and `MEMWB`. A `valid` bit prevents bubbles or flushed instructions from changing architectural state.

See [Architecture Notes](docs/ARCHITECTURE.md) for a stage-by-stage explanation and [IPC Optimization Report](docs/IPC_OPTIMIZATION_REPORT.md) for measured results.

### Running the project

Requirements:

- Python 3
- Icarus Verilog (`iverilog`, `vvp`)
- PowerShell

Run the complete RTL regression:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_tests.ps1
```

Run the three assembly applications and IPC measurement:

```powershell
powershell -ExecutionPolicy Bypass -File examples/elementary_math/run_examples.ps1
```

Generated simulation binaries are placed in `build/` and ignored by Git.

### Measured applications

| Program | Useful instructions | Cycles | Useful IPC |
|---|---:|---:|---:|
| Chicken and rabbits | 70 | 88 | 0.795 |
| Cows eating grass | 325 | 372 | 0.873 |
| Han Xin counts soldiers | 225 | 332 | 0.677 |
| Weighted total | 620 | 792 | **0.783** |

IPC counts valid instructions retired before the completion marker. Pipeline bubbles, removed scheduling NOPs, and the terminal infinite loop are not counted as useful work.

### Repository layout

```text
rtl/                              Processor RTL
tb/                               Directed and randomized self-checking tests
examples/elementary_math/         Assembly programs, machine code, and IPC results
scripts/                          Reproducible Icarus Verilog runner
docs/ARCHITECTURE.md              Design rationale and explanation guide
docs/IPC_OPTIMIZATION_REPORT.md   Baseline-to-final performance analysis
results/VALIDATION.md             Regression record
```

### Limitations and next steps

- The top level is simulation-oriented and exposes only `clk` and `rst`.
- IM and DM are behavioral 1024-word arrays rather than a bus or cache hierarchy.
- The 16-entry predictor is intentionally small; branch-heavy Han Xin remains limited by BTB conflicts and short-loop exits.
- No synthesis, timing, area, or power result is claimed.
- No repository license has been selected; public viewing does not imply permission for third-party reuse.

---

## 中文

这是一个采用 Verilog-2001 实现的紧凑型 RISC-V 处理器，具有单发射、顺序执行和五级流水结构。项目聚焦本科《计算机组成原理》中的核心概念：流水寄存器、RAW 数据冒险、数据前递、load-use 停顿、分支预测、精确恢复，以及自检式 RTL 验证。

该设计由教学用起始数据通路演化而来，并被大幅重构为当前架构。仓库有意排除了未使用的兼容模块和历史版本，只呈现一套清晰、可解释的实现。

### 项目亮点

- IF、ID、EX、MEM、WB 五级流水
- 实现 16 条 RV32I 子集指令
- EX/MEM 与 MEM/WB 两级前递
- 紧邻 `lw` 消费者的一周期互锁
- 分支操作数、store 地址和 store 数据均支持前递
- 16 项直接映射分支目标缓冲器（BTB）
- 两位饱和方向计数器
- EX 级预测校验和基于有效位的恢复
- 独立的上升沿指令存储器与数据存储器
- 定向、随机压力和应用级自检测试
- 三个应用测得的加权 useful IPC 为 **0.783**

### 支持的指令

| 类别 | 指令 |
|---|---|
| 寄存器 ALU | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra` |
| 立即数 ALU | `addi`, `ori` |
| 访存 | `lw`, `sw` |
| 控制流 | `beq`, `bne`, `jal`, `jalr` |

这是一个刻意保持精简的教学处理器核，并非完整 RV32I 实现。当前不包含 CSR、异常、中断、缓存、特权模式或总线接口。

### 架构

```text
              预测元数据
                  │
PC → IM → IF/ID → 译码/RF → ID/EX → ALU/分支 → EX/MEM → DM → MEM/WB → RF
      ▲                              │       │                    │
      └────────── BTB 预测 ──────────┘       └── EX/MEM 前递 ─────┤
                                                MEM/WB 前递 ──────┘
```

流水数据和控制信号通过 `IDEX`、`EXMEM` 和 `MEMWB` 共同传递。`valid` 有效位保证气泡或被冲刷的指令不会改变体系结构状态。

逐级说明见[架构说明](docs/ARCHITECTURE.md)，性能测量与分析见 [IPC 优化报告](docs/IPC_OPTIMIZATION_REPORT.md)。

### 运行方法

环境要求：

- Python 3
- Icarus Verilog（`iverilog`、`vvp`）
- PowerShell

运行完整 RTL 回归：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_tests.ps1
```

运行三个汇编应用并测量 IPC：

```powershell
powershell -ExecutionPolicy Bypass -File examples/elementary_math/run_examples.ps1
```

生成的仿真二进制文件存放在 `build/`，并由 Git 忽略。

### 应用测量结果

| 程序 | 有用指令数 | 周期 | Useful IPC |
|---|---:|---:|---:|
| 鸡兔同笼 | 70 | 88 | 0.795 |
| 牛吃草 | 325 | 372 | 0.873 |
| 韩信点兵 | 225 | 332 | 0.677 |
| 加权汇总 | 620 | 792 | **0.783** |

IPC 只统计完成标志提交之前退休的有效指令；流水气泡、已移除的调度 NOP，以及终止自循环均不计入有用工作。

### 仓库结构

```text
rtl/                              处理器 RTL
tb/                               定向与随机自检测试
examples/elementary_math/         汇编程序、机器码与 IPC 结果
scripts/                          可复现的 Icarus Verilog 运行脚本
docs/ARCHITECTURE.md              设计原理与讲解提纲
docs/IPC_OPTIMIZATION_REPORT.md   从基线到最终版本的性能分析
results/VALIDATION.md             回归验证记录
```

### 局限与后续方向

- 顶层面向仿真，只暴露 `clk` 和 `rst`。
- IM 和 DM 是 1024 字的行为级数组，而不是总线或缓存层次。
- 16 项预测器规模较小；分支密集的韩信点兵仍受 BTB 冲突和短循环退出限制。
- 当前不宣称任何综合、时序、面积或功耗结果。
- 仓库尚未选择许可证；公开可见不代表允许第三方复用。
