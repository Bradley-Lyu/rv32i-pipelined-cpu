# Repository Refactoring Report

## Current identity

This repository is maintained as a personal undergraduate CPU-design portfolio. It is no longer organized as a competition submission. The implementation evolved from an educational starter datapath; the current personal work is the coherent five-stage pipeline, hazard handling, dynamic predictor, verification environment, application examples, and quantitative performance analysis.

## RTL retained

The public RTL now contains one implementation and 13 focused files:

- `riscv.v`: datapath integration, forwarding, control resolution, retirement signals
- `ControlUnit.v`: decode, fetch control, load-use interlock
- `PipelineRegs.v`: ID/EX, EX/MEM, MEM/WB payload registers
- `ForwardingUnit.v`: textbook EX/MEM and MEM/WB hazard comparisons
- `BranchPredictor.v`: 16-entry BTB and two-bit counters
- `PC.v`, `IM.v`, `IR.v`: fetch path
- `RF.v`, `ALU.v`, `DM.v`: execution and architectural state
- `instruction_def.v`, `ctrl_signal_def.v`: compact encodings

## Removed during the portfolio refactor

- `EXT.v`: immediate generation is clearer beside instruction-field extraction in the top-level decode path.
- `Flopr.v`: generic one-word delay was replaced by named pipeline payload registers.
- `MUX_2to1_A.v`, `MUX_3to1.v`, `MUX_3to1_B.v`, `MUX_3to1_LMD.v`: these belonged to the older distributed-delay datapath and were unused after coherent forwarding was introduced.
- `NPC.v`: next-PC selection is now one explicit expression beside prediction and recovery logic.
- `global_def.v`: it only enabled verbose register dumps; self-checking tests provide cleaner diagnostics.
- Competition requirement documents and the obsolete pre-refactor hazard plan: they described restrictions or wiring that no longer matches this independent portfolio architecture.

No functional RTL path was removed without first confirming it had no active instance. The refactor preserved the measured application results and complete architectural-state regression.

## Verification retained

- Four directed functional/hazard tests
- Six deterministic randomized stress programs with RF and DM expectations
- Dedicated `jal`/`jalr` safety reproduction
- Three assembly applications with source, machine code, listing, exact DM checks, instruction mix, stalls, mispredictions, and useful IPC

All tests compile from the single `rtl/` directory through `scripts/run_tests.ps1` and `examples/elementary_math/run_examples.ps1`.

## Security and repository hygiene

- No API keys, passwords, tokens, or private keys were detected.
- No active personal absolute path is stored in the repository.
- No generated `.vvp`, waveform, large log, cache, or Vivado build directory is retained.
- No file is larger than 1 MB.
- The repository still has no explicit license. Public viewing should not be presented as permission for third-party reuse.

## CV suitability

The strongest accurate CV points are:

1. Designed a single-issue five-stage RV32I-subset pipeline with coherent valid-bit stage registers.
2. Implemented EX/MEM and MEM/WB forwarding plus a one-cycle load-use interlock, removing 51 software scheduling NOPs from three applications.
3. Built a 16-entry BTB with two-bit dynamic prediction and precise EX-stage recovery.
4. Improved weighted useful IPC from 0.295 to 0.783 on deterministic application workloads.
5. Developed directed and randomized self-checking verification with exact register-file and data-memory comparison.

Do not describe this as a complete RV32I core, production SoC, tape-out, or synthesized 200 MHz design. No synthesis, physical design, area, power, or frequency result is claimed.
