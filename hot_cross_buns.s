# The musical FPGA board
# x31 = frequency to be played
# x10 = freq 
# x11 = note length in ms
# x12 = repeat count
# x13 = delay in ms
# Return addresses: 
#   x1 play
#   x5 delay
#   x6 phrase

song:
    jal  x6, hcb            # Hot cross buns
    jal  x6, hcb            # Hot cross buns
    addi x10, x0, 262       # One a penny (262 Hz = C)
    jal  x6, four           # ^^ x4
    addi x10, x0, 294       # Two a penny (294 Hz = D x4)
    jal  x6, four           # ^^ x4
    jal  x6, hcb            # Hot cross buns
    addi x13, x0, 1000      # 1 s rest, then repeat
    jal  x5, delay          # Call delay loop
    jal  x0, song           # Call itself again to keep running indefinitely

hcb:
    addi x10, x0, 330 # 330Hz (330Hz = E)
    addi x11, x0, 400 # For 400 ms
    jal  x1, play # Play E for 400ms
    addi x10, x0, 294 # 294 Hz (294Hz = D)
    jal  x1, play # Play D for 400ms
    addi x10, x0, 262 # 262 Hz (262Hz = C)
    addi x11, x0, 800 # 800ms
    jal  x1, play # Play C for 800ms
    jalr x0, 0(x6)

# x10 four times as eighth notes
four:
    addi x11, x0, 200 # 200 ms 
    addi x12, x0, 4 #Repeat four times
four_loop:
    jal  x1, play # Play note
    addi x12, x12, -1 # Subtract one from counter which is set to four in line 38
    bne  x12, x0, four_loop # If counter != 0, run loop again
    jalr x0, 0(x6)

# x10 Hz for x11 ms, then 30 ms gap
play:
    add  x31, x10, x0 # Put the frequency value in x10 into x31
    add  x13, x11, x0 # Put the ms delay into x13 where the delay loop uses it
    jal  x5, delay # Call the delay loop 
    add  x31, x0, x0 # Set x31 to 0 for silence
    addi x13, x0, 30 # Set x13 delay to 30ms
    jal  x5, delay # Call the delay loop
    jalr x0, 0(x1) # Return to place in song

# Wait x13 ms (1200 inner loops ~ 1 ms at 12 MHz, 5 cycles/instr)
# 12,000,000 clock ticks = 12,000 ticks per ms
# Each instruction takes 5 ticks so 2400 insturctions per ms
# Each run takes ~2 instructions plus some overhead from the addi, bne, and jalr
# 2400 / 2 = 1200
delay:
    addi x7, x0, 1200 # Set counter to 1200
delay_inner:
    addi x7, x7, -1 # Subtract one from counter
    bne  x7, x0, delay_inner # If counter != 0, run delay inner again, uses up 2 instructions
    addi x13, x13, -1 # Subtract one from ms counter
    bne  x13, x0, delay # If counter != 0, run delay again using up another 1198 instructions / 1 ms
    jalr x0, 0(x5) # Jump back to place in song
