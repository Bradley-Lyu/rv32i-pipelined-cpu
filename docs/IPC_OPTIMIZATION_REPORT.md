# Five-Stage Pipeline IPC Optimization Report

## English

## Scope and measurement

The portfolio CPU remains an in-order, single-issue, five-stage design using sequential IM and DM. Performance is measured from reset release through result commit and a fixed six-cycle drain. `MEM/WB.valid` is counted only before the completion marker becomes visible, so bubbles, software NOPs, and the terminal infinite-loop `jal` are excluded.

The corrected useful dynamic counts are 70, 325, and 225. Earlier reports counted two terminal-loop instructions per program; this report corrects that measurement-window error and uses the corrected counts for every baseline comparison.

## Optimization stages

### Stage 1: data-hazard pipeline

1. `IDEX`, `EXMEM`, and `MEMWB` carry data, destination, PC, control, and `valid` as coherent payloads.
2. EX/MEM and MEM/WB forwarding covers ALU operands, branch comparison, store base, and store data.
3. Only an immediate `lw` consumer receives a one-cycle interlock.
4. EX-stage control resolution flushes invalid wrong-path work.
5. All 51 static software-scheduling NOPs were removed.

### Stage 2: dynamic control-hazard prediction

`BranchPredictor.v` implements a textbook 16-entry direct-mapped branch target buffer (BTB). Each entry contains a valid bit, PC tag, target, and two-bit saturating direction counter.

- IF consults the BTB using the fetch PC.
- Prediction metadata travels through IM, IF/ID, and ID/EX beside its instruction.
- EX computes the actual direction and target.
- A correct prediction continues without a bubble.
- A direction or target mismatch redirects PC and flushes younger wrong-path instructions.
- `jal`/`jalr` entries are trained strongly taken; conditional branches update the two-bit counter.

This is speculation only for performance: EX verification remains the source of architectural correctness.

## Final measured results

| Program | Original cycles | Forwarding-only cycles | BTB cycles | Useful instructions | Original IPC | Forwarding IPC | Final IPC |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chicken and rabbits | 222 | 121 | 88 | 70 | 0.315 | 0.579 | 0.795 |
| Cows eating grass | 1100 | 579 | 372 | 325 | 0.295 | 0.561 | 0.873 |
| Han Xin counts soldiers | 779 | 467 | 332 | 225 | 0.289 | 0.482 | 0.677 |
| Weighted total | 2101 | 1167 | 792 | 620 | 0.295 | 0.531 | **0.783** |

Relative results:

- Original to final: cycles reduced **62.3%**; useful IPC increased **165.4%**.
- Forwarding-only to final: cycles reduced **32.1%**; useful IPC increased **47.5%**.
- The requested approximate 0.75 target was exceeded with a measured weighted useful IPC of **0.783**.

## Instruction-class impact

| Instruction class | Mechanism | Measured conclusion |
|---|---|---|
| R-type / immediate ALU | EX/MEM and MEM/WB forwarding | Dependency chains run without inserted NOPs or stalls; largest Stage-1 gain |
| `sw` | Address and store-data forwarding | A result can be stored immediately without waiting for RF write-back |
| `lw` | One-cycle load-use interlock plus MEM/WB forwarding | Two loads in chicken-and-rabbits caused only one load-use stall |
| Loop `jal` | BTB target prediction, strongly taken | Largest Stage-2 gain in cows-eating-grass, which retired 75 loop jumps |
| `beq` / `bne` | Two-bit dynamic direction prediction and BTB target | Repeated loop branches become nearly free after training; loop exits mispredict |
| `jalr` | BTB prediction with EX target verification | Repeated targets are predicted; changing targets recover precisely |

Final dynamic mix and misprediction counts:

| Program | ALU | Load | Store | Branch | Jump | Load stalls | Mispredictions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chicken and rabbits | 38 | 2 | 5 | 13 | 12 | 1 | 3 |
| Cows eating grass | 165 | 0 | 4 | 81 | 75 | 0 | 13 |
| Han Xin counts soldiers | 118 | 0 | 5 | 102 | 0 | 0 | 33 |

Han Xin remains below 0.75 individually because 102 of 225 useful instructions are conditional branches and 33 are mispredicted. This is expected for several short, interacting modulo-counter branches in a small direct-mapped predictor. The other two programs reach 0.795 and 0.873.

## Verification evidence

- Directed functional tests: 4/4 PASS at 74, 46, 93, and 51 cycles after reset timing was standardized.
- Deterministic random stress: 6/6 PASS with full RF and DM state comparison.
- Dedicated `jal`/`jalr` safety case: PASS.
- NOP-free math applications: 3/3 PASS with exact DM result checks.
- No expected state, mask, or functional check was weakened.

The values are deterministic RTL simulation measurements, not FPGA frequency, CoreMark, Dhrystone, or complete RV32I performance claims.

---

## 中文

### 范围与测量方法

作品集 CPU 保持为顺序执行、单发射五级流水，并使用同步 IM 和 DM。性能窗口从复位释放开始，到结果提交并固定排空六个周期为止。只有完成标志可见之前的 `MEM/WB.valid` 被计数，因此气泡、软件 NOP 和终止用的无限循环 `jal` 均被排除。

修正后的有用动态指令数分别为 70、325 和 225。早期报告为每个程序多统计了两条终止循环指令；本报告修正了测量窗口，并在所有基线比较中统一采用修正后的计数。

### 优化阶段

#### 阶段 1：数据冒险流水线

1. `IDEX`、`EXMEM` 和 `MEMWB` 将数据、目的寄存器、PC、控制信号及 `valid` 作为一致的载荷传递。
2. EX/MEM 和 MEM/WB 前递覆盖 ALU 操作数、分支比较、store 基址及 store 数据。
3. 只有紧邻 `lw` 的消费者需要一周期互锁。
4. EX 级控制流解析会冲刷无效的错误路径工作。
5. 51 条静态软件调度 NOP 被全部移除。

#### 阶段 2：动态控制冒险预测

`BranchPredictor.v` 实现了一个 16 项直接映射分支目标缓冲器（BTB）。每项包含有效位、PC tag、目标地址和两位饱和方向计数器。

- IF 使用取指 PC 查询 BTB。
- 预测元数据与指令一起经过 IM、IF/ID 和 ID/EX。
- EX 计算真实方向和目标。
- 预测正确时无需插入控制气泡。
- 方向或目标不匹配时重定向 PC，并冲刷更年轻的错误路径指令。
- `jal`/`jalr` 项被训练为强跳转；条件分支更新两位计数器。

预测只用于提高性能；EX 校验始终是体系结构正确性的最终依据。

### 最终测量结果

| 程序 | 原始周期 | 仅前递周期 | BTB 周期 | 有用指令 | 原始 IPC | 前递 IPC | 最终 IPC |
|---|---:|---:|---:|---:|---:|---:|---:|
| 鸡兔同笼 | 222 | 121 | 88 | 70 | 0.315 | 0.579 | 0.795 |
| 牛吃草 | 1100 | 579 | 372 | 325 | 0.295 | 0.561 | 0.873 |
| 韩信点兵 | 779 | 467 | 332 | 225 | 0.289 | 0.482 | 0.677 |
| 加权汇总 | 2101 | 1167 | 792 | 620 | 0.295 | 0.531 | **0.783** |

相对结果：

- 从原始版到最终版：周期减少 **62.3%**，useful IPC 提高 **165.4%**。
- 从仅前递版到最终版：周期减少 **32.1%**，useful IPC 提高 **47.5%**。
- 测得的加权 useful IPC 为 **0.783**，超过约 0.75 的目标。

### 对不同指令类型的影响

| 指令类型 | 机制 | 测量结论 |
|---|---|---|
| R 型/立即数 ALU | EX/MEM 与 MEM/WB 前递 | 相关指令链无需 NOP 或停顿，是阶段 1 的最大收益来源 |
| `sw` | 地址与 store 数据前递 | 计算结果可立即存储，无需等待 RF 写回 |
| `lw` | 一周期 load-use 互锁及 MEM/WB 前递 | 鸡兔同笼的两次 load 只造成一次 load-use 停顿 |
| 循环 `jal` | BTB 目标预测，强跳转训练 | 牛吃草退休了 75 条循环跳转，是阶段 2 收益最大的类型 |
| `beq`/`bne` | 两位动态方向预测与 BTB 目标 | 重复循环分支在训练后代价很低，循环退出仍会误预测 |
| `jalr` | BTB 预测与 EX 目标校验 | 重复目标可以预测，目标变化时可精确恢复 |

最终动态指令构成和误预测次数：

| 程序 | ALU | Load | Store | Branch | Jump | Load 停顿 | 误预测 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 鸡兔同笼 | 38 | 2 | 5 | 13 | 12 | 1 | 3 |
| 牛吃草 | 165 | 0 | 4 | 81 | 75 | 0 | 13 |
| 韩信点兵 | 118 | 0 | 5 | 102 | 0 | 0 | 33 |

韩信点兵的单项 IPC 低于 0.75，是因为 225 条有用指令中有 102 条条件分支，并发生 33 次误预测。对于小型直接映射预测器中的多个短循环取模计数分支，这是可解释的结果。另外两个程序分别达到 0.795 和 0.873。

### 验证证据

- 定向功能测试：4/4 PASS，复位时序统一后分别为 74、46、93 和 51 周期。
- 确定性随机压力测试：6/6 PASS，并完整比较 RF 与 DM 状态。
- 独立 `jal`/`jalr` 安全用例：PASS。
- 无 NOP 数学应用：3/3 PASS，并精确检查 DM 结果。
- 没有削弱任何期望状态、掩码或功能检查。

以上数值均为确定性 RTL 仿真测量结果，不代表 FPGA 频率、CoreMark、Dhrystone 或完整 RV32I 性能。
