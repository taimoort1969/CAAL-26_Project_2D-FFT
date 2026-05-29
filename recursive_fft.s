# recursive_fft.s
# Recursive Cooley-Tukey FFT
# Each complex element = 8 bytes (4 real + 4 imag)

.section .text
.global recursive_fft

# recursive_fft(arr, N)
# a0 = base address, a1 = N
recursive_fft:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)

    mv s0, a0              # s0 = array base
    mv s1, a1              # s1 = N

    # base case: N == 1
    li  t0, 1
    beq s1, t0, rfft_done

    # recurse on even half
    mv  a0, s0
    srli a1, s1, 1         # N/2
    call recursive_fft

    # recurse on odd half
    srli t1, s1, 1
    slli t1, t1, 3         # (N/2) * 8 bytes
    add  a0, s0, t1
    srli a1, s1, 1
    call recursive_fft

    # butterfly combine
    li  s2, 0              # k = 0

rfft_butterfly:
    srli t0, s1, 1         # N/2
    bge  s2, t0, rfft_done

    # load twiddle[k]
    la   t1, twiddle_real
    slli t2, s2, 2
    add  t1, t1, t2
    lw   t6, 0(t1)
    fmv.w.x ft0, t6        # ft0 = twiddle_real[k]

    la   t1, twiddle_imag
    add  t1, t1, t2
    lw   t6, 0(t1)
    fmv.w.x ft1, t6        # ft1 = twiddle_imag[k]

    # load even[k]
    slli t2, s2, 3         # k * 8
    add  t3, s0, t2
    lw   t6, 0(t3)
    fmv.w.x ft2, t6        # ft2 = even[k].real
    lw   t6, 4(t3)
    fmv.w.x ft3, t6        # ft3 = even[k].imag

    # load odd[k]
    srli t4, s1, 1
    slli t4, t4, 3
    add  t4, s0, t4
    add  t4, t4, t2
    lw   t6, 0(t4)
    fmv.w.x ft4, t6        # ft4 = odd[k].real
    lw   t6, 4(t4)
    fmv.w.x ft5, t6        # ft5 = odd[k].imag

    # t_real = tw.real*odd.real - tw.imag*odd.imag
    fmul.s ft6, ft0, ft4
    fmul.s ft7, ft1, ft5
    fsub.s ft6, ft6, ft7

    # t_imag = tw.real*odd.imag + tw.imag*odd.real
    fmul.s fa0, ft0, ft5
    fmul.s fa1, ft1, ft4
    fadd.s fa0, fa0, fa1

    # out[k] = even[k] + t
    fadd.s fa2, ft2, ft6
    fadd.s fa3, ft3, fa0
    fmv.x.w t6, fa2
    sw   t6, 0(t3)
    fmv.x.w t6, fa3
    sw   t6, 4(t3)

    # out[k + N/2] = even[k] - t
    srli t4, s1, 1
    slli t4, t4, 3
    add  t4, s0, t4
    slli t2, s2, 3
    add  t4, t4, t2
    fsub.s fa2, ft2, ft6
    fsub.s fa3, ft3, fa0
    fmv.x.w t6, fa2
    sw   t6, 0(t4)
    fmv.x.w t6, fa3
    sw   t6, 4(t4)

    addi s2, s2, 1
    j rfft_butterfly

rfft_done:
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    addi sp, sp, 48
    ret
