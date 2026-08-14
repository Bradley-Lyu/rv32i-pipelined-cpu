# Validation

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
