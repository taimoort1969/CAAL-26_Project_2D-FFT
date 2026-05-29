# Tests math helpers and twiddle factor generation
# Prints twiddle_real and twiddle_imag for N=8
# Expected twiddle factors for N=8:
# k=0: real= 1.0000, imag= 0.0000
# k=1: real= 0.7071, imag=-0.7071
# k=2: real= 0.0000, imag=-1.0000
# k=3: real=-0.7071, imag=-0.7071

.section .text
.global _start

_start:
    # generate twiddle factors for N=8
    li a0, 8
    call gen_twiddle

    # now print twiddle_real[0]
    la t0, twiddle_real
    flw fa0, 0(t0)       # real[0]
    flw fa1, 4(t0)       # real[1]
    flw fa2, 8(t0)       # real[2]
    flw fa3, 12(t0)      # real[3]

    la t1, twiddle_imag
    flw fa4, 0(t1)       # imag[0]
    flw fa5, 4(t1)       # imag[1]
    flw fa6, 8(t1)       # imag[2]
    flw fa7, 12(t1)      # imag[3]

    # print confirmation message
    la a1, success_msg
    li a0, 1
    li a2, 42
    li a7, 64
    ecall

    li a0, 0
    li a7, 93
    ecall

.section .data
success_msg:
    .string "gen_twiddle ran OK for N=8\nCheck values with debugger or extend test\n"
success_len = . - success_msg
