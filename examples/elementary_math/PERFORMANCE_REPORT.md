# IPC Performance Report

## English

Test environment: current `rtl/`, Icarus Verilog, and the self-checking `math_examples_tb.v`. None of the three programs contains manually inserted NOPs. IPC counts only valid instructions retired before the completion marker and excludes bubbles and the terminal self-loop.

| Case | Static instructions | Completion cycles | Useful retired instructions | Useful IPC | Result |
|---|---:|---:|---:|---:|---|
| Chicken and rabbits | 26 | 88 | 70 | 0.795 | PASS |
| Cows eating grass | 44 | 372 | 325 | 0.873 | PASS |
| Han Xin counts soldiers | 31 | 332 | 225 | 0.677 | PASS |
| Weighted total | — | 792 | 620 | **0.783** | PASS |

### Three architecture generations

| Version | Cycles | Useful IPC | IPC improvement over original |
|---|---:|---:|---:|
| Original control + software NOPs | 2101 | 0.295 | — |
| Full forwarding + load-use stall | 1167 | 0.531 | 79.8% |
| Forwarding + 16-entry BTB + two-bit predictor | 792 | **0.783** | **165.4%** |

Forwarding primarily improves dependent ALU operations, stores, and load-use behavior. Dynamic prediction primarily benefits loop `jal` instructions and repeatedly executed `beq`/`bne` branches. Han Xin still incurs 33 mispredictions, so its individual IPC is lower than the other two cases.

These figures are deterministic RTL simulation results, not FPGA frequency measurements or standardized processor benchmarks.

---

## 中文

测试环境：当前 `rtl/`、Icarus Verilog、自检 `math_examples_tb.v`。三份程序均没有人工插入的 NOP。IPC 只统计完成标志提交前退休的有效指令，不统计气泡和终止自循环。

| 案例 | 静态指令 | 完成周期 | 有用退休指令 | Useful IPC | 结果 |
|---|---:|---:|---:|---:|---|
| 鸡兔同笼 | 26 | 88 | 70 | 0.795 | PASS |
| 牛吃草 | 44 | 372 | 325 | 0.873 | PASS |
| 韩信点兵 | 31 | 332 | 225 | 0.677 | PASS |
| 加权汇总 | — | 792 | 620 | **0.783** | PASS |

### 三代结构对比

| 版本 | 周期 | Useful IPC | 相对原版 IPC 提升 |
|---|---:|---:|---:|
| 原始控制 + 软件 NOP | 2101 | 0.295 | — |
| 完整前递 + load-use stall | 1167 | 0.531 | 79.8% |
| 前递 + 16 项 BTB + 两位预测器 | 792 | **0.783** | **165.4%** |

前递主要提升连续 ALU、store 和 load-use；动态预测主要提升循环 `jal` 以及重复执行的 `beq`/`bne`。韩信点兵仍有 33 次误预测，因此单项 IPC 低于另外两题。

这些数字是确定性 RTL 仿真结果，不代表 FPGA 实测频率或标准处理器 benchmark。
