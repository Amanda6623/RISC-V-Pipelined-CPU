 # Initialize registers
    addi x31, x0, 0
    addi x1, x0, 0x123
    addi x2, x0, 7
    addi x7, x0, -16

    # EX/MEM forwarding priority
    addi x24, x0, 10
    addi x24, x0, 20
    add  x3, x24, x2       # Expected: 27

    # MEM/WB forwarding
    addi x25, x0, 10
    addi x27, x0, 1
    add  x28, x25, x2     # Expected: 17
    sw   x28, 0x190(x0)

    # Register arithmetic
    sub  x4, x1, x2
    sll  x5, x2, x2
    srl  x6, x5, x2
    sra  x8, x7, x2
    slt  x9, x7, x0
    sltu x10, x7, x0
    xor  x11, x1, x2
    or   x12, x1, x2
    and  x13, x1, x2

    # Immediate arithmetic and logic
    addi  x14, x0, -5
    slti  x15, x14, 0
    sltiu x16, x14, 1
    xori  x17, x1, 0x55
    ori   x18, x0, 0x123
    andi  x19, x1, 0x0f

    # Immediate shifts
    slli x20, x2, 3
    srli x21, x20, 2
    srai x22, x7, 2

    # Preserve shift results
    sw x5, 0x184(x0)
    sw x6, 0x188(x0)
    sw x7, 0x18c(x0)

    # Initialize data memory with 0x80FF7F01
    lui  x23, 0x80ff8
    addi x23, x23, -255
    sw   x23, 0x80(x0)

    # Test all load instructions
    lb  x24, 0x80(x0)
    lb  x25, 0x82(x0)
    lh  x26, 0x80(x0)
    lh  x27, 0x82(x0)
    lbu x28, 0x82(x0)
    lhu x29, 0x82(x0)
    lw  x30, 0x80(x0)

    # Load-use hazard: LW followed immediately by ADD
    lw  x5, 0x80(x0)
    add x6, x5, x2

    # Store results
    sw x3,  0x100(x0)
    sw x4,  0x104(x0)
    sw x5,  0x108(x0)
    sw x6,  0x10c(x0)
    sw x8,  0x110(x0)
    sw x9,  0x114(x0)
    sw x10, 0x118(x0)
    sw x11, 0x11c(x0)
    sw x12, 0x120(x0)
    sw x13, 0x124(x0)
    sw x14, 0x128(x0)
    sw x15, 0x12c(x0)
    sw x16, 0x130(x0)
    sw x17, 0x134(x0)
    sw x18, 0x138(x0)
    sw x19, 0x13c(x0)
    sw x20, 0x140(x0)
    sw x21, 0x144(x0)
    sw x22, 0x148(x0)
    sw x24, 0x14c(x0)
    sw x25, 0x150(x0)
    sw x26, 0x154(x0)
    sw x27, 0x158(x0)
    sw x28, 0x15c(x0)
    sw x29, 0x160(x0)
    sw x30, 0x164(x0)

    # LUI and AUIPC
    lui   x3, 0x12345
    auipc x4, 0x00001
    sw x3, 0x168(x0)
    sw x4, 0x16c(x0)

    # Initialize branch operands
    addi x1, x0, 5
    addi x2, x0, 5
    addi x7, x0, -1
    addi x8, x0, 1

    # BEQ: taken and not taken
    beq x1, x2, 1f
    jal x0, fail
1:
    beq x1, x8, fail

    # BNE: not taken and taken
    bne x1, x2, fail
    bne x1, x8, 2f
    jal x0, fail
2:
    # BLT: signed
    blt x7, x8, 3f
    jal x0, fail
3:
    blt x8, x7, fail

    # BGE: signed
    bge x8, x7, 4f
    jal x0, fail
4:
    bge x7, x8, fail

    # BLTU: unsigned
    bltu x8, x7, 5f
    jal x0, fail
5:
    bltu x7, x8, fail

    # BGEU: unsigned
    bgeu x7, x8, 6f
    jal x0, fail
6:
    bgeu x8, x7, fail

    # Branch forwarding
    addi x9, x0, 77
    addi x10, x0, 77
    beq x9, x10, 7f
    jal x0, fail
7:

    # JAL and link-register forwarding
    jal x11, jal_target
    jal x0, fail
jal_target:
    addi x12, x11, 0
    sw x12, 0x170(x0)

    # JALR base forwarding and bit-0 clearing
    lui  x13, %hi(jalr_target)
    addi x13, x13, %lo(jalr_target)+1
    jalr x14, 0(x13)
    jal x0, fail

jalr_target:
    addi x15, x14, 0
    sw x15, 0x174(x0)
    sw x14, 0x178(x0)

    # Success marker
    sw x0, 0x17c(x0)
    jal x0, done

fail:
    addi x31, x0, 1
    sw x31, 0x180(x0)

done:
    jal x0, done