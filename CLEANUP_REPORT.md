# Repository Refactoring Report

## English

## Current identity

This repository is maintained as a personal undergraduate CPU-design portfolio. It is no longer organized as a competition submission. The implementation evolved from an educational starter datapath; the current personal work is the coherent five-stage pipeline, hazard handling, dynamic predictor, verification environment, application examples, and quantitative performance analysis.

## RTL retained

The public RTL now contains one implementation and 13 focused files:

- `riscv.v`: datapath integration, forwarding, control resolution, retirement signals
- `ControlUnit.v`: decode, fetch control, load-use interlock
- `PipelineRegs.v`: ID/EX, EX/MEM, MEM/WB payload registers
- `ForwardingUnit.v`: textbook EX/MEM and MEM/WB hazard comparisons
- `BranchPredictor.v`: 16-entry BTB and two-bit counters
- `PC.v`, `IM.v`, `IR.v`: fetch path
- `RF.v`, `ALU.v`, `DM.v`: execution and architectural state
- `instruction_def.v`, `ctrl_signal_def.v`: compact encodings

## Removed during the portfolio refactor

- `EXT.v`: immediate generation is clearer beside instruction-field extraction in the top-level decode path.
- `Flopr.v`: generic one-word delay was replaced by named pipeline payload registers.
- `MUX_2to1_A.v`, `MUX_3to1.v`, `MUX_3to1_B.v`, `MUX_3to1_LMD.v`: these belonged to the older distributed-delay datapath and were unused after coherent forwarding was introduced.
- `NPC.v`: next-PC selection is now one explicit expression beside prediction and recovery logic.
- `global_def.v`: it only enabled verbose register dumps; self-checking tests provide cleaner diagnostics.
- Competition requirement documents and the obsolete pre-refactor hazard plan: they described restrictions or wiring that no longer matches this independent portfolio architecture.

No functional RTL path was removed without first confirming it had no active instance. The refactor preserved the measured application results and complete architectural-state regression.

## Verification retained

- Four directed functional/hazard tests
- Six deterministic randomized stress programs with RF and DM expectations
- Dedicated `jal`/`jalr` safety reproduction
- Three assembly applications with source, machine code, listing, exact DM checks, instruction mix, stalls, mispredictions, and useful IPC

All tests compile from the single `rtl/` directory through `scripts/run_tests.ps1` and `examples/elementary_math/run_examples.ps1`.

## Security and repository hygiene

- No API keys, passwords, tokens, or private keys were detected.
- No active personal absolute path is stored in the repository.
- No generated `.vvp`, waveform, large log, cache, or Vivado build directory is retained.
- No file is larger than 1 MB.
- The repository still has no explicit license. Public viewing should not be presented as permission for third-party reuse.

## CV suitability

The strongest accurate CV points are:

1. Designed a single-issue five-stage RV32I-subset pipeline with coherent valid-bit stage registers.
2. Implemented EX/MEM and MEM/WB forwarding plus a one-cycle load-use interlock, removing 51 software scheduling NOPs from three applications.
3. Built a 16-entry BTB with two-bit dynamic prediction and precise EX-stage recovery.
4. Improved weighted useful IPC from 0.295 to 0.783 on deterministic application workloads.
5. Developed directed and randomized self-checking verification with exact register-file and data-memory comparison.

Do not describe this as a complete RV32I core, production SoC, tape-out, or synthesized 200 MHz design. No synthesis, physical design, area, power, or frequency result is claimed.

---

## 中文

### 当前定位

本仓库作为个人本科 CPU 设计作品集维护，不再按竞赛提交组织。实现由教学用起始数据通路演化而来；当前个人工作的核心是完整一致的五级流水、冒险处理、动态预测器、验证环境、应用示例和定量性能分析。

### 保留的 RTL

公开 RTL 只保留一套实现，共 13 个聚焦明确的文件：

- `riscv.v`：数据通路集成、前递、控制流解析和退休信号
- `ControlUnit.v`：译码、取指控制和 load-use 互锁
- `PipelineRegs.v`：ID/EX、EX/MEM、MEM/WB 载荷寄存器
- `ForwardingUnit.v`：教科书式 EX/MEM 与 MEM/WB 冒险比较
- `BranchPredictor.v`：16 项 BTB 和两位计数器
- `PC.v`、`IM.v`、`IR.v`：取指路径
- `RF.v`、`ALU.v`、`DM.v`：执行与体系结构状态
- `instruction_def.v`、`ctrl_signal_def.v`：紧凑编码定义

### 作品集重构中移除的内容

- `EXT.v`：立即数生成放在顶层译码字段提取附近更清晰。
- `Flopr.v`：通用单字延时被具名的流水载荷寄存器取代。
- `MUX_2to1_A.v`、`MUX_3to1.v`、`MUX_3to1_B.v`、`MUX_3to1_LMD.v`：属于旧的分布式延时数据通路，在一致前递引入后不再使用。
- `NPC.v`：next-PC 选择改为预测与恢复逻辑旁的一条显式表达式。
- `global_def.v`：只用于冗长寄存器输出，自检测试提供了更清晰的诊断。
- 竞赛要求文档和重构前的旧冒险计划：这些内容描述的限制或连线已不再匹配当前独立作品集架构。

所有功能 RTL 路径只有在确认不存在活动实例后才被移除。重构保持了应用结果和完整体系结构状态回归。

### 保留的验证

- 4 个定向功能/冒险测试
- 6 个确定性随机压力程序，包含 RF 与 DM 期望值
- 独立 `jal`/`jalr` 安全复现
- 3 个汇编应用，包含源代码、机器码、清单、精确 DM 检查、指令构成、停顿、误预测和 useful IPC

所有测试都从唯一的 `rtl/` 目录编译，并通过 `scripts/run_tests.ps1` 和 `examples/elementary_math/run_examples.ps1` 运行。

### 安全与仓库卫生

- 未发现 API key、密码、token 或私钥。
- 仓库中没有有效的个人电脑绝对路径。
- 未保留 `.vvp`、波形、大型日志、缓存或 Vivado 构建目录。
- 没有超过 1 MB 的文件。
- 仓库尚无明确许可证；公开可见不应被表述为允许第三方复用。

### CV 适用性

最有力且准确的 CV 技术点是：

1. 设计单发射五级 RV32I 子集流水线，并使用有效位维护流水寄存器一致性。
2. 实现 EX/MEM 与 MEM/WB 前递以及一周期 load-use 互锁，从三个应用中移除 51 条软件调度 NOP。
3. 构建 16 项 BTB、两位动态预测器和精确 EX 级恢复。
4. 在确定性应用负载中，将加权 useful IPC 从 0.295 提高到 0.783。
5. 开发定向和随机自检验证，并精确比较寄存器文件与数据存储器。

不要将本项目描述为完整 RV32I 核、生产级 SoC、流片项目或综合达到 200 MHz 的设计。当前不宣称综合、物理设计、面积、功耗或频率结果。
