# Chicken and Rabbits

## English

### Problem

A cage contains 35 chickens and rabbits with 94 legs in total. A chicken has two legs and a rabbit has four. Determine the number of each animal.

The program implements division through repeated subtraction by two. It computes 12 rabbits and 23 chickens, then recomputes the head and leg totals as a self-check.

```text
MATH_PASS case=1 cycles=88 retired=70 IPC_x1000=795
MATH_MIX case=1 alu=38 load=2 store=5 branch=13 jump=12 load_stall=1 mispredict=3
DM[16]=12  DM[17]=23  DM[18]=35  DM[19]=94
```

The assembly contains no manually inserted NOPs. Two loads cause only one adjacent load-use stall. The BTB reduces control-recovery events to three. `program.lst` maps every address and machine word to its source instruction.

---

## 中文

### 鸡兔同笼题干

笼中共有鸡和兔 35 只、94 条腿。鸡有 2 条腿，兔有 4 条腿，求鸡兔各有多少只。

程序用重复减 2 实现除法，计算兔 12 只、鸡 23 只，并重新计算头数与腿数进行自检。

```text
MATH_PASS case=1 cycles=88 retired=70 IPC_x1000=795
MATH_MIX case=1 alu=38 load=2 store=5 branch=13 jump=12 load_stall=1 mispredict=3
DM[16]=12  DM[17]=23  DM[18]=35  DM[19]=94
```

汇编没有人工 NOP；两条 `lw` 只有一次紧邻 load-use 停顿。BTB 将控制恢复事件降至 3 次。`program.lst` 给出地址、机器码与汇编的逐行对应。
