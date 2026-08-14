# 牛吃草

## 题干

草每天匀速生长。10 头牛 20 天吃完，15 头牛 10 天吃完。若 5 天吃完，需要多少头牛？

CPU 用循环累加和重复减法模拟乘除法，得到每日生长量 5、初始草量 100、答案 25 头牛。

```text
MATH_PASS case=2 cycles=372 retired=325 IPC_x1000=873
MATH_MIX case=2 alu=165 load=0 store=4 branch=81 jump=75 load_stall=0 mispredict=13
DM[16]=5  DM[17]=100  DM[18]=25
```

ALU 累加链由前递消除停顿；BTB 学会循环目标后，75 条循环跳转大多不再冲刷流水，最终只有 13 次误预测恢复。
