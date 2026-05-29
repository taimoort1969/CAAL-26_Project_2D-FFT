# twiddle.s
# Generates twiddle factors W_N^k = cos(2*pi*k/N) - j*sin(2*pi*pi/N)
# Stores them in a statically allocated array (real, imag pairs)
# 
# gen_twiddle(N) 
# a0 = N (size of FFT)
# Result stored in twiddle_real and twiddle_imag arrays

.section .data
.global twiddle_real
.global twiddle_imag

twiddle_real:
    .space 128    # 32 floats max (32 * 4 bytes)
twiddle_imag:
    .space 128    # 32 floats max

.section .text
.global gen_twiddle

# gen_twiddle(N)
# a0 = N
gen_twiddle:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)

    mv s0, a0          # s0 = N
    li s1, 0           # s1 = k (loop counter)

twiddle_loop:
    srai t0, s0, 1     # t0 = N/2
    bge s1, t0, twiddle_done

    mv a0, s1          # a0 = k
    mv a1, s0          # a1 = N
    call get_cos       # fa0 = cos(2*pi*k/N)

    # store in twiddle_real[k]
    la t1, twiddle_real
    slli t2, s1, 2     # k * 4
    add t1, t1, t2
    fsw fa0, 0(t1)

    mv a0, s1
    mv a1, s0
    call get_sin       # fa0 = sin(2*pi*k/N)

    # twiddle imag = -sin
    la t2, twiddle_imag
    slli t3, s1, 2
    add t2, t2, t3
    # negate: load -0.0 and use fneg
    fneg.s fa0, fa0
    fsw fa0, 0(t2)

    addi s1, s1, 1
    j twiddle_loop

twiddle_done:
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    addi sp, sp, 32
    ret
