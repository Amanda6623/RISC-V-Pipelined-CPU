
    addi x1, x0, -1
    addi x2, x0, 1
    slli x3, x2, 4

    # Immediate instructions
    slti  x4, x1, 0
    sltiu x5, x1, 1
    xori  x6, x1, 0x55
    ori   x7, x0, 0x123
    andi  x8, x7, 0x23

    # Register instructions
    add  x9,  x2, x3
    sub  x10, x2, x3
    sll  x11, x2, x3
    slt  x12, x1, x2
    sltu x13, x1, x2
    xor  x14, x1, x2
    or   x15, x2, x3
    and  x16, x1, x2

    # Initialize memory
    addi x17, x0, 0x80

    # Construct 0x80FF7F01
    addi x18, x0, 0x80
    slli x18, x18, 8
    ori  x18, x18, 0xFF
    slli x18, x18, 8
    ori  x18, x18, 0x7F
    slli x18, x18, 8
    ori  x18, x18, 0x01

    sw x18, 0(x17)

    # Load instructions
    lb  x19, 3(x17)
    lh  x21, 2(x17)
    lw  x22, 0(x17)
    lbu x23, 3(x17)
    lhu x24, 2(x17)

    # BEQ test
    beq x2, x2, branch_taken
    addi x28, x0, 99

branch_taken:
    addi x28, x0, 42

    # JAL test
    jal x29, jal_target
    addi x30, x0, 99

jal_target:
    addi x30, x0, 7

    # Save results starting at 0x100
    addi x31, x0, 0x100

    sw x1,  0(x31)
    sw x2,  4(x31)
    sw x3,  8(x31)
    sw x4,  12(x31)
    sw x5,  16(x31)
    sw x6,  20(x31)
    sw x7,  24(x31)
    sw x8,  28(x31)
    sw x9,  32(x31)
    sw x10, 36(x31)
    sw x11, 40(x31)
    sw x12, 44(x31)
    sw x13, 48(x31)
    sw x14, 52(x31)
    sw x15, 56(x31)
    sw x16, 60(x31)

    sw x19, 64(x31)
    sw x21, 68(x31)
    sw x22, 72(x31)
    sw x23, 76(x31)
    sw x24, 80(x31)

    sw x28, 84(x31)
    sw x29, 88(x31)
    sw x30, 92(x31)
