#!/usr/bin/env python3
"""Tiny two-pass assembler for the RV32I subset implemented by this project."""
import re
import sys
from pathlib import Path

REG = {f"x{i}": i for i in range(32)}

def rtype(f7, rs2, rs1, f3, rd):
    return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | 0x33

def itype(imm, rs1, f3, rd, op=0x13):
    return ((imm & 0xfff) << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op

def stype(imm, rs2, rs1):
    u = imm & 0xfff
    return ((u >> 5) << 25) | (rs2 << 20) | (rs1 << 15) | (2 << 12) | ((u & 31) << 7) | 0x23

def btype(off, rs2, rs1, f3):
    u = off & 0x1fff
    return (((u >> 12) & 1) << 31) | (((u >> 5) & 0x3f) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (((u >> 1) & 0xf) << 8) | (((u >> 11) & 1) << 7) | 0x63

def jtype(off, rd):
    u = off & 0x1fffff
    return (((u >> 20) & 1) << 31) | (((u >> 1) & 0x3ff) << 21) | (((u >> 11) & 1) << 20) | (((u >> 12) & 0xff) << 12) | (rd << 7) | 0x6f

def clean(line):
    return line.split("#", 1)[0].split("//", 1)[0].strip().lstrip("\ufeff")

def assemble(path):
    lines = Path(path).read_text(encoding="utf-8").splitlines()
    labels, insts, pc = {}, [], 0
    for raw in lines:
        line = clean(raw)
        if not line:
            continue
        if ":" in line:
            label, line = line.split(":", 1)
            labels[label.strip()] = pc
            line = line.strip()
            if not line:
                continue
        insts.append((pc, line))
        pc += 4

    words = []
    for pc, line in insts:
        p = [x for x in re.split(r"[\s,()]+", line) if x]
        op = p[0].lower()
        r = lambda x: REG[x.lower()]
        n = lambda x: int(x, 0)
        if op in {"add", "sub", "and", "or", "xor", "sll", "srl", "sra"}:
            f3 = {"add":0,"sub":0,"sll":1,"xor":4,"srl":5,"sra":5,"or":6,"and":7}[op]
            f7 = 0x20 if op in {"sub", "sra"} else 0
            word = rtype(f7, r(p[3]), r(p[2]), f3, r(p[1]))
        elif op in {"addi", "ori"}:
            word = itype(n(p[3]), r(p[2]), 6 if op == "ori" else 0, r(p[1]))
        elif op == "lw":
            word = itype(n(p[2]), r(p[3]), 2, r(p[1]), 0x03)
        elif op == "sw":
            word = stype(n(p[2]), r(p[1]), r(p[3]))
        elif op in {"beq", "bne"}:
            word = btype(labels[p[3]] - pc, r(p[2]), r(p[1]), 1 if op == "bne" else 0)
        elif op == "jal":
            word = jtype(labels[p[2]] - pc, r(p[1]))
        else:
            raise ValueError(f"unsupported instruction at 0x{pc:04x}: {line}")
        words.append(word)
    return words, insts

if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: assemble.py input.s output.hex")
    data, insts = assemble(sys.argv[1])
    Path(sys.argv[2]).write_text("".join(f"{x:08x}\n" for x in data), encoding="ascii")
    listing = Path(sys.argv[2]).with_suffix(".lst")
    listing.write_text("".join(f"{pc:08x}  {word:08x}  {line}\n" for (pc, line), word in zip(insts, data)), encoding="utf-8")
    print(f"assembled {len(data)} instructions: {sys.argv[2]}")
