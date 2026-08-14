# Han Xin Counts Soldiers

## English

### Problem

There are fewer than 100 soldiers. Dividing the number by 3 leaves remainder 2, dividing by 5 leaves remainder 3, and dividing by 7 leaves remainder 2. Determine the number of soldiers.

The program enumerates candidates from 1 while maintaining cyclic counters modulo 3, 5, and 7. It uses neither division nor remainder instructions and obtains the answer 23.

```text
MATH_PASS case=3 cycles=332 retired=225 IPC_x1000=677
MATH_MIX case=3 alu=118 load=0 store=5 branch=102 jump=0 load_stall=0 mispredict=33
DM[16]=23  DM[17]=2  DM[18]=3  DM[19]=2
```

Of the 225 useful retired instructions, 102 are conditional branches. The 16-entry direct-mapped BTB still incurs 33 mispredictions, making control dependence the dominant bottleneck.

---

## 中文

### 韩信点兵题干

士兵人数不足 100，除以 3 余 2、除以 5 余 3、除以 7 余 2，求士兵人数。

程序从 1 开始枚举，并维护模 3、模 5、模 7 的循环计数器，不使用除法或取模指令，答案为 23。

```text
MATH_PASS case=3 cycles=332 retired=225 IPC_x1000=677
MATH_MIX case=3 alu=118 load=0 store=5 branch=102 jump=0 load_stall=0 mispredict=33
DM[16]=23  DM[17]=2  DM[18]=3  DM[19]=2
```

本例 225 条有用退休指令中有 102 条条件分支，16 项直接映射 BTB 仍发生 33 次误预测，因此控制相关仍是主要瓶颈。
