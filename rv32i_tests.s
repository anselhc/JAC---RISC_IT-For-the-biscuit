# RV32I test program with ones added that were not in brads
# One of each instruction, x31 = 1 means something went wrong

# Setup
    addi x1, x0, 5          # x1 = x0 + 5; x0 is always 0, so this loads 5 into x1 | pc = 0x1000, x1 = 0x00000005
    addi x2, x0, 3          # x2 = x0 + 3; loads 3 into x2 | pc = 0x1004, x2 = 0x00000003
    addi x3, x0, -1         # x3 = x0 + (-1); immediate is sign-extended, so x3 = all 1s | pc = 0x1008, x3 = 0xFFFFFFFF

# U-type
    lui x4, 1               # x4 = 1 shifted left 12 bits; lower 12 bits are zero | pc = 0x100C, x4 = 0x00001000
    auipc x5, 1             # x5 = pc + (1 shifted left 12 bits) | pc = 0x1010, x5 = 0x00002010

# I-type
    slti x6, x3, 0          # x6 = 1 if x3 < 0 (signed), else 0; x3 is -1 so x6 = 1 | pc = 0x1014, x6 = 0x00000001
    sltiu x7, x2, 5         # x7 = 1 if x2 < 5 (unsigned), else 0; 3 < 5 so x7 = 1 | pc = 0x1018, x7 = 0x00000001
    xori x8, x1, 1          # x8 = x1 XOR 1; flips the lowest bit, 5 -> 4 | pc = 0x101C, x8 = 0x00000004
    ori x9, x1, 2           # x9 = x1 OR 2; sets bit 1, 5 -> 7 | pc = 0x1020, x9 = 0x00000007
    andi x10, x1, 4         # x10 = x1 AND 4; keeps only bit 2, 5 -> 4 | pc = 0x1024, x10 = 0x00000004
    slli x11, x1, 1         # x11 = x1 shifted left 1; same as x1 * 2, 5 -> 10 | pc = 0x1028, x11 = 0x0000000A
    srli x12, x1, 1         # x12 = x1 shifted right 1, fills with 0s; 5 -> 2 | pc = 0x102C, x12 = 0x00000002
    srai x13, x3, 1         # x13 = x3 shifted right 1, fills with the sign bit; -1 stays -1 | pc = 0x1030, x13 = 0xFFFFFFFF

# R-type
    add x14, x1, x2         # x14 = x1 + x2 = 5 + 3 = 8 | pc = 0x1034, x14 = 0x00000008
    sub x15, x1, x2         # x15 = x1 - x2 = 5 - 3 = 2 | pc = 0x1038, x15 = 0x00000002
    sll x16, x1, x2         # x16 = x1 shifted left by x2 (3) = 5 * 8 = 40 | pc = 0x103C, x16 = 0x00000028
    slt x17, x3, x1         # x17 = 1 if x3 < x1 (signed), else 0; -1 < 5 so x17 = 1 | pc = 0x1040, x17 = 0x00000001
    sltu x18, x3, x1        # x18 = 1 if x3 < x1 (unsigned), else 0; 0xFFFFFFFF < 5 is false so x18 = 0 | pc = 0x1044, x18 = 0x00000000
    xor x19, x1, x2         # x19 = x1 XOR x2 = 5 ^ 3 = 6 | pc = 0x1048, x19 = 0x00000006
    srl x20, x14, x2        # x20 = x14 shifted right by x2 (3), fills with 0s; 8 -> 1 | pc = 0x104C, x20 = 0x00000001
    sra x21, x3, x2         # x21 = x3 shifted right by x2 (3), fills with sign bit; -1 stays -1 | pc = 0x1050, x21 = 0xFFFFFFFF
    or x22, x1, x2          # x22 = x1 OR x2 = 5 | 3 = 7 | pc = 0x1054, x22 = 0x00000007
    and x23, x1, x2         # x23 = x1 AND x2 = 5 & 3 = 1 | pc = 0x1058, x23 = 0x00000001

# Stores
    sw x3, 0(x0)            # write all 4 bytes of x3 to memory address 0 | pc = 0x105C, mem[0x0] = 0xFFFFFFFF
    sh x1, 4(x0)            # write the low 2 bytes of x1 to memory address 4 | pc = 0x1060, mem[0x4] = 0x0005
    sb x2, 8(x0)            # write the low byte of x2 to memory address 8 | pc = 0x1064, mem[0x8] = 0x03

# Loads
    lw x24, 0(x0)           # read 4 bytes from address 0 into x24 | pc = 0x1068, x24 = 0xFFFFFFFF
    lh x25, 4(x0)           # read 2 bytes from address 4, sign-extended into x25 | pc = 0x106C, x25 = 0x00000005
    lb x26, 8(x0)           # read 1 byte from address 8, sign-extended into x26 | pc = 0x1070, x26 = 0x00000003
    lhu x27, 0(x0)          # read 2 bytes from address 0, zero-extended into x27 | pc = 0x1074, x27 = 0x0000FFFF
    lbu x28, 0(x0)          # read 1 byte from address 0, zero-extended into x28 | pc = 0x1078, x28 = 0x000000FF

# Branches, all taken so they skip the next line
    beq x1, x1, 8           # if x1 == x1 (always true), jump ahead 8 bytes, skipping the next line | pc = 0x107C
    addi x31, x31, 0         # skipped by the branch above; x31 should stay 0 | pc = 0x1080, skipped 
    bne x1, x2, 8           # if x1 != x2 (5 != 3, true), jump ahead 8 bytes | pc = 0x1084
    addi x31, x31, 0         # skipped by the branch above; x31 should stay 0 | pc = 0x1088, skipped
    blt x2, x1, 8           # if x2 < x1 signed (3 < 5, true), jump ahead 8 bytes | pc = 0x108C (PROBLEM CHILD)
    addi x31, x31, 1         # skipped by the branch above; x31 should stay 0 | pc = 0x1090, skipped 
    bge x1, x2, 8           # if x1 >= x2 signed (5 >= 3, true), jump ahead 8 bytes | pc = 0x1094
    addi x31, x31, 0         # skipped by the branch above; x31 should stay 0 | pc = 0x1098, skipped
    bltu x2, x1, 8          # if x2 < x1 unsigned (3 < 5, true), jump ahead 8 bytes | pc = 0x109C (PROBLEM CHILD)
    addi x31, x31, 1         # skipped by the branch above; x31 should stay 0 | pc = 0x10A0, skipped
    bgeu x1, x2, 8          # if x1 >= x2 unsigned (5 >= 3, true), jump ahead 8 bytes | pc = 0x10A4
    addi x31, x31, 0        # skipped by the branch above; x31 should stay 0 | pc = 0x10A8, skipped

# Jumps
    jal x29, 8              # save the address of the next line in x29, then jump ahead 8 bytes | pc = 0x10AC, x29 = 0x000010B0
    addi x31, x31, 0         # skipped by the jump above; x31 should stay 0 | pc = 0x10B0, skipped
    jalr x30, 12(x29)       # save the next address in x30, jump to x29 + 12 (0x10B0 + 12 = 0x10BC) | pc = 0x10B4, x30 = 0x000010B8, goes to 0x10BC
    addi x31, x31, 0         # skipped by the jump above; x31 should stay 0 | pc = 0x10B8, skipped
    jal x0, 0               # jump to itself forever; writing to x0 throws the return address away | pc = 0x10BC, done, loops here forever
