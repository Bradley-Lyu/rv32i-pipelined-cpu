# Cows eating grass: infer growth and initial grass; result for five days=25 cows.
    addi x20, x0, 64
    addi x1, x0, 10
    addi x2, x0, 20
    addi x3, x0, 0
work200:
    beq  x2, x0, first_done
    add  x3, x3, x1
    addi x2, x2, -1
    jal  x0, work200
first_done:
    addi x4, x0, 15
    addi x5, x0, 10
    addi x6, x0, 0
work150:
    beq  x5, x0, second_done
    add  x6, x6, x4
    addi x5, x5, -1
    jal  x0, work150
second_done:
    sub  x7, x3, x6
    addi x8, x0, 0
growth_div10:
    beq  x7, x0, growth_done
    addi x7, x7, -10
    addi x8, x8, 1
    jal  x0, growth_div10
growth_done:
    addi x9, x0, 10
    addi x10, x6, 0
initial_grass:
    beq  x9, x0, initial_done
    sub  x10, x10, x8
    addi x9, x9, -1
    jal  x0, initial_grass
initial_done:
    addi x11, x0, 5
    addi x12, x10, 0
add_growth5:
    beq  x11, x0, total_done
    add  x12, x12, x8
    addi x11, x11, -1
    jal  x0, add_growth5
total_done:
    addi x13, x0, 0
divide_by5:
    beq  x12, x0, answer
    addi x12, x12, -5
    addi x13, x13, 1
    jal  x0, divide_by5
answer:
    sw   x8, 0(x20)
    sw   x10, 4(x20)
    sw   x13, 8(x20)
    addi x31, x0, 1
    sw   x31, 124(x20)
done:
    jal x0, done

