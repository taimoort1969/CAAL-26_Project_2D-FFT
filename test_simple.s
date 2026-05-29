.section .data
msg: .string "Integer load OK\n"

table:
    .word 0x3F800000

.section .text
.global _start

_start:
    # initialize global pointer
    .option push
    .option norelax
    la gp, __global_pointer$
    .option pop

    la  t0, table
    lw  t1, 0(t0)

    li  a0, 1
    la  a1, msg
    li  a2, 16
    li  a7, 64
    ecall

    li  a0, 0
    li  a7, 94
    ecall
