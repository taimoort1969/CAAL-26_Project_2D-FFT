.section .data
ok_msg: .string "get_cos OK\n"

.section .text
.global _start

_start:
    .option push
    .option norelax
    la gp, __global_pointer$
    .option pop

    li  a0, 0              # k = 0
    li  a1, 8              # N = 8
    call get_cos           # fa0 should = 1.0

    li  a0, 1
    la  a1, ok_msg
    li  a2, 11
    li  a7, 64
    ecall

    li  a0, 0
    li  a7, 94
    ecall
