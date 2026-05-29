.section .data
title: .string "Bit Reversal Results for N=8 (log2N=3):\n"
prefix: .string "bit_reverse("
mid:    .string ") = "
newline: .byte 10

.section .text
.global _start

_start:
    .option push
    .option norelax
    la gp, __global_pointer$
    .option pop

    # print title
    li  a0, 1
    la  a1, title
    li  a2, 41
    li  a7, 64
    ecall

    li  s0, 0              # s0 = i (0 to 7)

loop:
    li  t0, 8
    bge s0, t0, exit

    # print "bit_reverse("
    li  a0, 1
    la  a1, prefix
    li  a2, 12
    li  a7, 64
    ecall

    # print i as digit
    addi t1, s0, 48        # ASCII of i
    sb   t1, -1(sp)
    li   a0, 1
    addi a1, sp, -1
    li   a2, 1
    li   a7, 64
    ecall

    # print ") = "
    li  a0, 1
    la  a1, mid
    li  a2, 4
    li  a7, 64
    ecall

    # call bit_reverse(i, 3)
    mv  a0, s0
    li  a1, 3
    call bit_reverse

    # print result as digit
    addi t1, a0, 48
    sb   t1, -1(sp)
    li   a0, 1
    addi a1, sp, -1
    li   a2, 1
    li   a7, 64
    ecall

    # print newline
    li  a0, 1
    la  a1, newline
    li  a2, 1
    li  a7, 64
    ecall

    addi s0, s0, 1
    j loop

exit:
    li  a0, 0
    li  a7, 94
    ecall
