# Chicken and rabbits: 35 heads, 94 legs; result rabbits=12, chickens=23.
    addi x20, x0, 64
    addi x1, x0, 35
    addi x2, x0, 94
    add  x15, x1, x1
    sub  x4, x2, x15
    addi x3, x0, 2
    addi x5, x0, 0
divide_two:
    beq  x4, x0, divided
    addi x5, x5, 1
    sub  x4, x4, x3
    jal  x0, divide_two
divided:
    sub  x6, x1, x5
    sw   x5, 0(x20)
    sw   x6, 4(x20)
    lw   x9, 0(x20)
    lw   x10, 4(x20)
    add  x11, x9, x10
    add  x12, x10, x10
    add  x13, x9, x9
    add  x13, x13, x13
    add  x14, x12, x13
    sw   x11, 8(x20)
    sw   x14, 12(x20)
    addi x31, x0, 1
    sw   x31, 124(x20)
done:
    jal x0, done

