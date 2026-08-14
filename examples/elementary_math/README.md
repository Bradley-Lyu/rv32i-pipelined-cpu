# 小学数学题：RISC-V CPU 应用与性能演示

本目录用三个完整算法验证五级流水 RV32I 子集 CPU。程序只使用已实现的加减、逻辑、分支、跳转和访存指令，不依赖乘法、除法、取模或系统调用。

| 案例 | CPU 计算答案 | 周期 | useful IPC |
|---|---|---:|---:|
| 鸡兔同笼 | 兔 12 只、鸡 23 只 | 88 | 0.795 |
| 牛吃草 | 25 头牛 | 372 | 0.873 |
| 韩信点兵 | 23 人 | 332 | 0.677 |

每个案例包含：

- `program.s`：无人工 NOP 的汇编源程序；
- `program.hex`：由本目录汇编器生成的 32 位机器码；
- `program.lst`：地址、机器码、源汇编逐行对应清单；
- `REPORT.md`：题干、算法、CPU 输出和分类性能数据。

`assemble.py` 是仅覆盖本 CPU 指令子集的两遍汇编器。`math_examples_tb.v` 自检数据存储器结果，以 MEM/WB 有效位统计退休指令，并分别统计 ALU、load、store、branch、jump、load-use stall 和 redirect。

从仓库根目录运行：

```powershell
powershell -ExecutionPolicy Bypass -File examples/elementary_math/run_examples.ps1
```

本报告定义：

```text
useful IPC = 退休的有效非气泡指令数 / 从复位释放到结果提交并排空的周期数
```

三题加权 useful IPC 为 0.783；原版按同一组有用动态指令公平重算为 0.295。当前测试窗口会排除结果提交后的终止自循环。这些数字是 RTL 仿真观测值，不是 FPGA 实测频率或标准 benchmark 分数。
