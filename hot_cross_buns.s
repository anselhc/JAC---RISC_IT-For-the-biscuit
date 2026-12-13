# Hot Cross Buns. x31 = frequency to be played
# x10 = freq, x11 = note length in ms, x12 = repeat count, x13 = delay in ms
# Return addresses: x1 play, x5 delay, x6 phrase

song:
    jal  x6, hcb            # Hot crust buns
    jal  x6, hcb            # Hot crust buns
    addi x10, x0, 262       # One a penny: C x4
    jal  x6, four
    addi x10, x0, 294       # Two a penny: D x4
    jal  x6, four
    jal  x6, hcb            # Hot cross buns
    addi x13, x0, 1000      # 1 s rest, then repeat
    jal  x5, delay
    jal  x0, song

# E D C (quarter, quarter, half)
hcb:
    addi x10, x0, 330
    addi x11, x0, 400
    jal  x1, play
    addi x10, x0, 294
    jal  x1, play
    addi x10, x0, 262
    addi x11, x0, 800
    jal  x1, play
    jalr x0, 0(x6)

# x10 four times as eighth notes
four:
    addi x11, x0, 200
    addi x12, x0, 4
four_loop:
    jal  x1, play
    addi x12, x12, -1
    bne  x12, x0, four_loop
    jalr x0, 0(x6)

# x10 Hz for x11 ms, then 30 ms gap
play:
    add  x31, x10, x0
    add  x13, x11, x0
    jal  x5, delay
    add  x31, x0, x0
    addi x13, x0, 30
    jal  x5, delay
    jalr x0, 0(x1)

# Wait x13 ms (1198 inner loops ~ 1 ms at 12 MHz, 5 cycles/instr)
delay:
    addi x7, x0, 1198
delay_inner:
    addi x7, x7, -1
    bne  x7, x0, delay_inner
    addi x13, x13, -1
    bne  x13, x0, delay
    jalr x0, 0(x5)
