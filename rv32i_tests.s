# RV32I test program with ones added that were not in brads
# One of each instruction, x31 = 1 means something went wrong

# Setup
    addi x1, x0, 5          # pc = 0x1000, x1 = 0x00000005
    addi x2, x0, 3          # pc = 0x1004, x2 = 0x00000003
    addi x3, x0, -1         # pc = 0x1008, x3 = 0xFFFFFFFF

# U-type
    lui x4, 1               # pc = 0x100C, x4 = 0x00001000
    auipc x5, 1             # pc = 0x1010, x5 = 0x00002010

# I-type
    slti x6, x3, 0          # pc = 0x1014, x6 = 0x00000001
    sltiu x7, x2, 5         # pc = 0x1018, x7 = 0x00000001
    xori x8, x1, 1          # pc = 0x101C, x8 = 0x00000004
    ori x9, x1, 2           # pc = 0x1020, x9 = 0x00000007
    andi x10, x1, 4         # pc = 0x1024, x10 = 0x00000004
    slli x11, x1, 1         # pc = 0x1028, x11 = 0x0000000A
    srli x12, x1, 1         # pc = 0x102C, x12 = 0x00000002
    srai x13, x3, 1         # pc = 0x1030, x13 = 0xFFFFFFFF

# R-type
    add x14, x1, x2         # pc = 0x1034, x14 = 0x00000008
    sub x15, x1, x2         # pc = 0x1038, x15 = 0x00000002
    sll x16, x1, x2         # pc = 0x103C, x16 = 0x00000028
    slt x17, x3, x1         # pc = 0x1040, x17 = 0x00000001
    sltu x18, x3, x1        # pc = 0x1044, x18 = 0x00000000
    xor x19, x1, x2         # pc = 0x1048, x19 = 0x00000006
    srl x20, x14, x2        # pc = 0x104C, x20 = 0x00000001
    sra x21, x3, x2         # pc = 0x1050, x21 = 0xFFFFFFFF
    or x22, x1, x2          # pc = 0x1054, x22 = 0x00000007
    and x23, x1, x2         # pc = 0x1058, x23 = 0x00000001

# Stores
    sw x3, 0(x0)            # pc = 0x105C, mem[0x0] = 0xFFFFFFFF
    sh x1, 4(x0)            # pc = 0x1060, mem[0x4] = 0x0005
    sb x2, 8(x0)            # pc = 0x1064, mem[0x8] = 0x03

# Loads
    lw x24, 0(x0)           # pc = 0x1068, x24 = 0xFFFFFFFF
    lh x25, 4(x0)           # pc = 0x106C, x25 = 0x00000005
    lb x26, 8(x0)           # pc = 0x1070, x26 = 0x00000003
    lhu x27, 0(x0)          # pc = 0x1074, x27 = 0x0000FFFF
    lbu x28, 0(x0)          # pc = 0x1078, x28 = 0x000000FF

# Branches, all taken so they skip the next line
    beq x1, x1, 8           # pc = 0x107C
    addi x31, x0, 1         # pc = 0x1080, skipped
    bne x1, x2, 8           # pc = 0x1084
    addi x31, x0, 1         # pc = 0x1088, skipped
    blt x2, x1, 8           # pc = 0x108C
    addi x31, x0, 1         # pc = 0x1090, skipped
    bge x1, x2, 8           # pc = 0x1094
    addi x31, x0, 1         # pc = 0x1098, skipped
    bltu x2, x1, 8          # pc = 0x109C
    addi x31, x0, 1         # pc = 0x10A0, skipped
    bgeu x1, x2, 8          # pc = 0x10A4
    addi x31, x0, 1         # pc = 0x10A8, skipped

# Jumps
    jal x29, 8              # pc = 0x10AC, x29 = 0x000010B0
    addi x31, x0, 1         # pc = 0x10B0, skipped
    jalr x30, 12(x29)       # pc = 0x10B4, x30 = 0x000010B8, goes to 0x10BC
    addi x31, x0, 1         # pc = 0x10B8, skipped
    jal x0, 0               # pc = 0x10BC, done, loops here forever
