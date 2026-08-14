# RV32I Five-Stage Pipeline CPU

A compact Verilog-2001 implementation of an in-order, single-issue, five-stage RISC-V processor. The project focuses on concepts normally covered in an undergraduate computer-organization course: pipeline registers, RAW hazards, forwarding, load-use stalls, branch prediction, precise recovery, and self-checking RTL verification.

The design evolved from an educational starter datapath and was substantially refactored into the current architecture. Unused compatibility modules and historical variants are intentionally excluded so the repository presents one clear implementation.

## Highlights

- Five stages: IF, ID, EX, MEM, WB
- 16-instruction RV32I subset
- EX/MEM and MEM/WB forwarding
- One-cycle interlock for an immediate `lw` consumer
- Forwarding for branch operands, store addresses, and store data
- 16-entry direct-mapped branch target buffer
- Two-bit saturating direction counters
- EX-stage prediction verification and valid-bit recovery
- Separate positive-edge instruction and data memories
- Directed, randomized, and application-level self-checking tests
- Measured weighted useful IPC: **0.783** on the three included applications

## Supported instructions

| Class | Instructions |
|---|---|
| Register ALU | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra` |
| Immediate ALU | `addi`, `ori` |
| Memory | `lw`, `sw` |
| Control flow | `beq`, `bne`, `jal`, `jalr` |

This is deliberately a small teaching core, not a full RV32I implementation. It does not contain CSRs, exceptions, interrupts, caches, privilege modes, or a bus interface.

## Architecture

```text
        prediction metadata
              │
PC → IM → IF/ID → decode/RF → ID/EX → ALU/branch → EX/MEM → DM → MEM/WB → RF
      ▲                              │       │                    │
      └──────── BTB prediction ──────┘       └── EX/MEM forward ─┤
                                             MEM/WB forward ─────┘
```

Pipeline data and control travel together through `IDEX`, `EXMEM`, and `MEMWB`. A `valid` bit prevents bubbles or flushed instructions from changing architectural state.

See [Architecture Notes](docs/ARCHITECTURE.md) for a stage-by-stage explanation and [IPC Optimization Report](docs/IPC_OPTIMIZATION_REPORT.md) for measured results.

## Run

Requirements:

- Python 3
- Icarus Verilog (`iverilog`, `vvp`)
- PowerShell

Run the complete RTL regression:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_tests.ps1
```

Run the three assembly applications and IPC measurement:

```powershell
powershell -ExecutionPolicy Bypass -File examples/elementary_math/run_examples.ps1
```

Generated simulation binaries are placed in `build/` and ignored by Git.

## Measured applications

| Program | Useful instructions | Cycles | Useful IPC |
|---|---:|---:|---:|
| Chicken and rabbits | 70 | 88 | 0.795 |
| Cows eating grass | 325 | 372 | 0.873 |
| Han Xin counts soldiers | 225 | 332 | 0.677 |
| Weighted | 620 | 792 | **0.783** |

IPC counts valid instructions retired before the completion marker. Pipeline bubbles, removed scheduling NOPs, and the terminal infinite loop are not counted as useful work.

## Repository layout

```text
rtl/                         Processor RTL
tb/                          Directed and randomized self-checking tests
examples/elementary_math/    Assembly programs, machine code, and IPC results
scripts/                     Reproducible Icarus Verilog runner
docs/ARCHITECTURE.md         Design rationale and explanation guide
docs/IPC_OPTIMIZATION_REPORT.md  Baseline-to-final performance analysis
results/VALIDATION.md        Regression record
```

## Limitations and next steps

- The top level is simulation-oriented and exposes only `clk` and `rst`.
- IM and DM are behavioral 1024-word arrays rather than a bus or cache hierarchy.
- The 16-entry predictor is intentionally small; branch-heavy Han Xin remains limited by BTB conflicts and short-loop exits.
- No synthesis, timing, area, or power result is claimed.
- No repository license has been selected; public viewing does not imply permission for third-party reuse.
