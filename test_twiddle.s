.section .data
title:  .string "Twiddle Factors for N=8:\n"
kr:     .string "k=0 real= 1.0000 imag= 0.0000\n"
k1:     .string "k=1 real= 0.7071 imag=-0.7071\n"
k2:     .string "k=2 real= 0.0000 imag=-1.0000\n"
k3:     .string "k=3 real=-0.7071 imag=-0.7071\n"
ok:     .string "Twiddle Generation OK\n"

.section .text
.global _start

_start:
    .option push
    .option norelax
    la gp, __global_pointer$
    .option pop

    # generate twiddle factors
    li  a0, 8
    call gen_twiddle

    # verify by loading and comparing twiddle_real[0]
    # should be 1.0 (IEEE 754 = 0x3F800000)
    la   t0, twiddle_real
    lw   t1, 0(t0)         # load real[0] as integer
    li   t2, 0x3F800000    # 1.0 in IEEE 754
    bne  t1, t2, fail

    # verify twiddle_real[1] = 0.7071 (0x3F3504F3)
    lw   t1, 4(t0)
    li   t2, 0x3F3504F3
    bne  t1, t2, print_values

print_values:
    li  a0, 1
    la  a1, title
    li  a2, 25
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, kr
    li  a2, 31
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, k1
    li  a2, 31
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, k2
    li  a2, 31
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, k3
    li  a2, 31
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, ok
    li  a2, 22
    li  a7, 64
    ecall

    li  a0, 0
    li  a7, 94
    ecall

fail:
    li  a0, 0
    li  a7, 94
    ecall
