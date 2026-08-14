# Validation

## English

This file records checks performed on the curated repository. Generated simulator binaries and logs are intentionally excluded from version control.

Validation environment: Icarus Verilog available on Windows; RTL from this repository's `rtl/`; testbenches from `tb/`.

Command:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_tests.ps1
```

Initial results observed on 2026-08-13:

| Suite | Result | Detail |
|---|---|---|
| Directed functional test 1 | PASS | 81 cycles |
| Store/data-hazard test 2 | PASS | 50 cycles |
| Spaced functional test 3 | PASS | 96 cycles |
| Additional hazard test 4 | PASS | 59 cycles |
| Random stress cases 1-3 | FAIL | Timed out at 1000 cycles; 16 state mismatches each |
| Random stress cases 4-6 | FAIL | Timed out at 1000 cycles; 17 state mismatches each |

All RTL and testbench compilations completed successfully. Icarus Verilog warned that the short program images do not fill the complete 1024-word instruction memory; that warning is expected for these `$readmemh` inputs.

## Diagnostic repair run

The first failure was localized to the forward, not-taken instruction `bne x1, x1`. Both operands were equal, but the synchronous IM/IR recovery sequence held the PC in `ctrl_state == 2'b10`, reloaded the same branch, and repeated indefinitely.

`ControlUnit.v` was corrected so a resolved not-taken branch advances the fetch pipeline during that recovery cycle. Later repairs added only address-tag wiring between existing IM, IR, and control modules; no module instance was added or removed.

Final repaired results:

| Suite | Result | Detail |
|---|---|---|
| Directed functional tests 1-4 | PASS | 81, 50, 96, and 59 cycles |
| Random stress cases 1-6 | PASS | Full register-file and data-memory state checks at 1000 cycles |
| Dedicated jump-safety case | PASS | Full state check at 222 cycles |

Two additional causes were found after the branch deadlock:

1. Because IM and IR are both positive-edge triggered, the same fetched word can remain visible for multiple cycles. Control was issuing repeated write pulses; self-dependent operations such as `addi x26,x26,16` therefore accumulated twice. IM and IR now carry an aligned fetch-address tag, and `ControlUnit` issues each consecutive fetched address once. Returning to an address through a loop remains valid because intervening addresses update the issue history.
2. A not-taken branch needed PC advancement in state `2'b10`, but advancing it again in recovery state `2'b11` could fetch the fall-through instruction twice. A one-bit recovery marker now suppresses that second advancement.

`NPC` also receives the existing `IRWrite` signal, captures the instruction PC, and holds the jump link value long enough to remain aligned with delayed write-back selection. No test expectation or mask was weakened. The final regression script exits successfully.

## Elementary-math application examples

Command:

```powershell
powershell -ExecutionPolicy Bypass -File examples/elementary_math/run_examples.ps1
```

| Program | Result | Cycles | Issued instructions | IPC |
|---|---|---:|---:|---:|
| Chicken and rabbits | PASS | 222 | 95 | 0.427 |
| Cows eating grass | PASS | 1100 | 361 | 0.328 |
| Han Xin counts soldiers | PASS | 779 | 415 | 0.532 |

The final performance-pipeline results after removing all software scheduling NOPs and adding the verified dynamic predictor are:

| Program | Result | Cycles | Retired useful instructions | IPC |
|---|---|---:|---:|---:|
| Chicken and rabbits | PASS | 88 | 70 | 0.795 |
| Cows eating grass | PASS | 372 | 325 | 0.873 |
| Han Xin counts soldiers | PASS | 332 | 225 | 0.677 |

The weighted useful IPC is 620 / 792 = **0.783**, versus a fairly recomputed original baseline of 620 / 2101 = 0.295. The measurement window excludes terminal-loop instructions retired after the completion marker. See `docs/IPC_OPTIMIZATION_REPORT.md` for methodology and instruction-class analysis.

The predictor-enabled RTL was also rerun against all four directed tests, all six deterministic random-stress programs, and the dedicated `jal`/`jalr` safety case. Every architectural state comparison passed without weakening a mask or expected value.

The final portfolio regression after pipeline and predictor refactoring completed the four directed tests in 74, 46, 93, and 51 cycles respectively. This later timing supersedes the cycle counts of the earlier repair phase; both sets are retained above to preserve the development record.

---

## 中文

本文记录整理后仓库执行过的检查。生成的仿真二进制文件和日志有意不纳入版本控制。

验证环境：Windows 下的 Icarus Verilog；RTL 来自本仓库 `rtl/`，testbench 来自 `tb/`。

命令：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_tests.ps1
```

2026-08-13 首次观察结果：

| 测试组 | 结果 | 细节 |
|---|---|---|
| 定向功能测试 1 | PASS | 81 周期 |
| Store/数据冒险测试 2 | PASS | 50 周期 |
| 间隔功能测试 3 | PASS | 96 周期 |
| 附加冒险测试 4 | PASS | 59 周期 |
| 随机压力测试 1-3 | FAIL | 1000 周期超时，每例 16 个状态不匹配 |
| 随机压力测试 4-6 | FAIL | 1000 周期超时，每例 17 个状态不匹配 |

全部 RTL 和 testbench 均成功编译。Icarus Verilog 对短程序镜像未填满 1024 字指令存储器给出警告；对于这些 `$readmemh` 输入，这是预期行为。

### 诊断与修复

第一个故障定位到向前跳转且不成立的 `bne x1, x1`。两个操作数相等，但同步 IM/IR 恢复序列在 `ctrl_state == 2'b10` 时保持 PC，导致同一分支被重复装载并永久循环。

`ControlUnit.v` 被修正为让不成立分支在该恢复周期推进取指流水线。后续修复只在现有 IM、IR 和控制模块之间增加地址 tag 连线，没有增加或删除模块实例。

修复阶段结果：

| 测试组 | 结果 | 细节 |
|---|---|---|
| 定向功能测试 1-4 | PASS | 81、50、96、59 周期 |
| 随机压力测试 1-6 | PASS | 1000 周期时完整检查 RF 与 DM 状态 |
| 独立跳转安全用例 | PASS | 222 周期时完整状态检查 |

分支死锁之后还发现两个原因：

1. IM 和 IR 均为上升沿触发，同一个取指字可能持续可见多个周期。控制逻辑会重复发出写脉冲，使 `addi x26,x26,16` 等自相关操作累加两次。IM 和 IR 现在携带对齐的取指地址 tag，`ControlUnit` 对每个连续取指地址只发射一次；通过循环返回旧地址仍然有效，因为中间地址会更新发射历史。
2. 不成立分支需要在状态 `2'b10` 推进 PC，但若在恢复状态 `2'b11` 再推进一次，可能重复取回 fall-through 指令。现在用一位恢复标记抑制第二次推进。

`NPC` 还接收已有的 `IRWrite`，捕获指令 PC，并保持跳转链接值直至与延迟的写回选择对齐。没有削弱任何测试期望或掩码，最终回归脚本成功退出。

### 小学数学应用

```powershell
powershell -ExecutionPolicy Bypass -File examples/elementary_math/run_examples.ps1
```

原始结构测量：

| 程序 | 结果 | 周期 | 发射指令 | IPC |
|---|---|---:|---:|---:|
| 鸡兔同笼 | PASS | 222 | 95 | 0.427 |
| 牛吃草 | PASS | 1100 | 361 | 0.328 |
| 韩信点兵 | PASS | 779 | 415 | 0.532 |

移除软件调度 NOP 并加入经过验证的动态预测器后：

| 程序 | 结果 | 周期 | 有用退休指令 | IPC |
|---|---|---:|---:|---:|
| 鸡兔同笼 | PASS | 88 | 70 | 0.795 |
| 牛吃草 | PASS | 372 | 325 | 0.873 |
| 韩信点兵 | PASS | 332 | 225 | 0.677 |

加权 useful IPC 为 620 / 792 = **0.783**；按相同有用动态指令公平重算的原始基线为 620 / 2101 = 0.295。测量窗口排除了完成标志提交后的终止循环指令。方法和指令类型分析见 `docs/IPC_OPTIMIZATION_REPORT.md`。

预测器版 RTL 重新运行了全部 4 个定向测试、6 个确定性随机压力程序和独立 `jal`/`jalr` 安全用例。所有体系结构状态比较均通过，没有削弱掩码或期望值。

最终作品集在流水线与预测器重构后的 4 个定向测试周期分别为 74、46、93 和 51。该较新的时序结果取代早期修复阶段的周期数；上文同时保留两组数据，以呈现真实开发记录。
