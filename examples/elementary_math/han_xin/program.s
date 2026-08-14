# Han Xin counts soldiers: n mod 3=2, mod 5=3, mod 7=2; first result=23.
    addi x20, x0, 64
    addi x1, x0, 0
    addi x3, x0, 0
    addi x5, x0, 0
    addi x7, x0, 0
    addi x13, x0, 3
    addi x15, x0, 5
    addi x17, x0, 7
    addi x2, x0, 2
    addi x4, x0, 3
    addi x6, x0, 2
next_candidate:
    addi x1, x1, 1
    addi x3, x3, 1
    bne  x3, x13, mod5_update
    addi x3, x0, 0
mod5_update:
    addi x5, x5, 1
    bne  x5, x15, mod7_update
    addi x5, x0, 0
mod7_update:
    addi x7, x7, 1
    bne  x7, x17, check
    addi x7, x0, 0
check:
    bne  x3, x2, next_candidate
    bne  x5, x4, next_candidate
    bne  x7, x6, next_candidate
    sw   x1, 0(x20)
    sw   x3, 4(x20)
    sw   x5, 8(x20)
    sw   x7, 12(x20)
    addi x31, x0, 1
    sw   x31, 124(x20)
done:
    jal x0, done

