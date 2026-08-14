# Five-stage Pipeline IPC Optimization Report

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
