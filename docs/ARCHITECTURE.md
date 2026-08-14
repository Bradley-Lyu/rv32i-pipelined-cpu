# Architecture Notes and Presentation Guide

## English

### 1. Design scope

This is a single-issue, in-order, five-stage CPU. Rather than implementing a complete RISC-V system, the design uses a compact RTL codebase to demonstrate four central undergraduate computer-architecture problems:

1. overlapping instruction execution across five stages;
2. supplying a dependent instruction before register write-back;
3. stalling when load data cannot be forwarded in time;
4. predicting unresolved control flow and recovering from a wrong prediction.

### 2. Five-stage pipeline

| Stage | Main work | Relevant RTL |
|---|---|---|
| IF | PC selection, BTB lookup, synchronous IM fetch | `PC.v`, `IM.v`, `BranchPredictor.v` |
| ID | Decode, register read, immediate generation, load-use detection | `ControlUnit.v`, `RF.v`, `riscv.v` |
| EX | ALU, forwarding selection, branch comparison and target calculation | `ALU.v`, `ForwardingUnit.v`, `riscv.v` |
| MEM | Synchronous data-memory access | `DM.v` |
| WB | ALU/MEM/PC+4 selection and register-file write-back | `riscv.v`, `RF.v` |

The `IDEX`, `EXMEM`, and `MEMWB` registers in `PipelineRegs.v` carry not only data but also the destination register, write-back source, memory controls, and `valid`. This keeps control aligned with its instruction.

### 3. Data hazards

#### 3.1 ALU forwarding

Example:

```asm
add x3, x1, x2
sub x4, x3, x5
```

When the second instruction reaches EX, `x3` has not yet been written to the register file. `ForwardingUnit.v` compares `idex_rs1/rs2` against `exmem_rd` and `memwb_rd`:

```text
Priority: newest EX/MEM result > MEM/WB write-back result > original ID/EX operand
```

Consequently, ALU-to-ALU, ALU-to-branch, ALU-to-store-address, and ALU-to-store-data dependencies require no NOP.

#### 3.2 Load-use stall

```asm
lw  x3, 0(x1)
add x4, x3, x5
```

The `lw` result becomes available only after MEM, so the immediately following `add` cannot obtain it from EX/MEM in the same cycle. When the controller detects `idex_memread && idex_rd == rs1/rs2`, it:

- freezes the PC;
- freezes IF/ID;
- inserts an invalid bubble into ID/EX;
- forwards the value from MEM/WB in the next cycle.

This is the only normal data-dependency stall in the current design.

### 4. Control hazards and prediction

The predictor is a 16-entry direct-mapped BTB. Each entry contains:

- a valid bit;
- a PC tag;
- a target;
- a two-bit saturating counter.

The counter states are:

```text
00 strongly not taken → 01 weakly not taken → 10 weakly taken → 11 strongly taken
```

IF queries the predictor with the current PC. The predicted direction and target travel with the instruction. EX computes the actual direction and target:

- correct prediction: execution continues without a control bubble;
- wrong direction or target: the PC is redirected and younger wrong-path instructions are invalidated.

Prediction affects performance only. EX verification remains the source of architectural correctness.

### 5. Why IPC is below 1

The steady-state IPC limit of an ideal single-issue pipeline is 1. Current losses come from:

- initial pipeline fill and final drain;
- a one-cycle stall for an immediate `lw` consumer;
- BTB cold start;
- loop exits and BTB conflicts;
- invalidating in-flight wrong-path instructions after a synchronous-IM misprediction.

The three applications achieve a weighted useful IPC of 0.783. Han Xin executes 102 conditional branches and incurs 33 mispredictions, resulting in an individual IPC of 0.677. This indicates that the main remaining bottleneck has shifted from data hazards to control hazards.

### 6. Suggested presentation sequence

1. Introduce the single-issue, in-order, five-stage pipeline and its theoretical IPC limit of 1.
2. Use two dependent ALU instructions to explain forwarding.
3. Use an adjacent `lw` and `add` to explain why forwarding is insufficient and why one stall is required.
4. Use a loop branch to explain the BTB and two-bit counter.
5. Emphasize that `valid` and EX verification remove wrong-path effects.
6. Compare the measured stages: original 0.295, forwarding 0.531, and prediction 0.783; use Han Xin to discuss the remaining control bottleneck.

### 7. Honest limitations

- Only 16 RV32I instructions are implemented.
- There are no exceptions, interrupts, CSRs, caches, or buses.
- The BTB contains only 16 entries.
- Performance figures come from RTL simulation, not synthesized frequency, area, or power.
- The project evolved from an educational starter datapath; the personal contribution centers on pipeline coherence, hazard handling, prediction, verification, and performance analysis.

---

## 中文

### 1. 设计定位

这是一个单发射、顺序执行的五级流水 CPU。它的目标不是覆盖完整 RISC-V 系统，而是用较小的 RTL 清楚展示本科《计算机组成原理》中的四个核心问题：

1. 指令怎样在五个阶段中重叠执行；
2. 数据尚未写回时，下一条指令怎样获得正确结果；
3. load 数据来不及前递时，流水线怎样暂停；
4. 分支方向未知时，怎样预测并在预测错误后恢复。

### 2. 五级流水

| 阶段 | 主要工作 | 对应 RTL |
|---|---|---|
| IF | PC 选择、BTB 查询、同步 IM 取指 | `PC.v`, `IM.v`, `BranchPredictor.v` |
| ID | 译码、寄存器读取、立即数生成、load-use 检测 | `ControlUnit.v`, `RF.v`, `riscv.v` |
| EX | ALU、前递选择、分支比较与目标计算 | `ALU.v`, `ForwardingUnit.v`, `riscv.v` |
| MEM | 同步数据存储器读写 | `DM.v` |
| WB | ALU/MEM/PC+4 选择并写回 RF | `riscv.v`, `RF.v` |

`PipelineRegs.v` 中的 `IDEX`、`EXMEM`、`MEMWB` 不只保存数据，也保存目的寄存器、写回来源、访存控制和 `valid`。这样控制信号不会与指令错位。

### 3. 数据冒险

#### 3.1 ALU 前递

例子：

```asm
add x3, x1, x2
sub x4, x3, x5
```

第二条指令进入 EX 时，`x3` 还没有写回 RF。`ForwardingUnit.v` 比较 `idex_rs1/rs2` 与 `exmem_rd`、`memwb_rd`：

```text
优先级：EX/MEM 最新结果 > MEM/WB 写回结果 > ID/EX 原操作数
```

因此 ALU→ALU、ALU→branch、ALU→store address 和 ALU→store data 都不需要 NOP。

#### 3.2 load-use 暂停

```asm
lw  x3, 0(x1)
add x4, x3, x5
```

`lw` 的数据到 MEM 结束后才产生，紧邻的 `add` 无法在同一周期从 EX/MEM 得到它。控制器检测到 `idex_memread && idex_rd == rs1/rs2` 后：

- 冻结 PC；
- 冻结 IF/ID；
- 向 ID/EX 写入一个无效 bubble；
- 下一周期从 MEM/WB 前递。

这是当前唯一正常的数据相关停顿。

### 4. 控制冒险与预测

预测器是 16 项直接映射 BTB。每项包含：

- valid；
- PC tag；
- target；
- 两位饱和计数器。

两位计数器状态为：

```text
00 强不跳 → 01 弱不跳 → 10 弱跳转 → 11 强跳转
```

IF 根据 PC 查询预测器，预测方向与目标和指令一起打拍。EX 计算真实方向与目标：

- 预测正确：流水不中断；
- 方向错误或目标错误：PC 重定向，并将更年轻的错误路径指令标记为无效。

预测只影响性能。体系结构正确性的最终依据仍然是 EX 级校验。

### 5. 为什么 IPC 不是 1

理想单发射五级流水的稳态 IPC 上限为 1。当前损失来自：

- 初始流水填充与最终排空；
- `lw` 紧邻消费者的一拍暂停；
- BTB 冷启动；
- 循环退出和 BTB 冲突；
- 同步 IM 下误预测恢复需要清除在途错误指令。

三个应用的加权 useful IPC 为 0.783。韩信点兵执行 102 条条件分支并发生 33 次误预测，因此单项 IPC 为 0.677；这说明优化后的主要瓶颈已经从数据冒险转移到控制冒险。

### 6. 建议的讲解顺序

1. 先说明这是单发射顺序五级流水，理论 IPC 上限是 1。
2. 用两条相关的 ALU 指令解释 forwarding。
3. 用 `lw` 紧邻 `add` 解释为什么 forwarding 仍然来不及，以及为什么只停一拍。
4. 用循环分支解释 BTB 和两位计数器。
5. 强调预测错误不会产生错误结果，因为 `valid` 和 EX verification 会清除错误路径。
6. 最后展示三个版本：原始 0.295、前递版 0.531、预测版 0.783，并说明韩信点兵暴露了剩余控制瓶颈。

### 7. 可以诚实说明的局限

- 只实现 16 条 RV32I 指令；
- 没有异常、中断、CSR、cache 和总线；
- BTB 只有 16 项；
- 当前性能来自 RTL 仿真，不代表综合后的频率、面积或功耗；
- 项目从教学起始数据通路演化而来，个人工作重点是流水一致性、冒险处理、预测、验证和性能分析。
