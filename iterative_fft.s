# iterative_fft.s
# Iterative Cooley-Tukey FFT
# No recursion - uses nested loops only
# Each complex element = 8 bytes (4 real + 4 imag)

.section .text
.global iterative_fft

# iterative_fft(arr, N, log2N)
# a0 = base address, a1 = N, a2 = log2N
iterative_fft:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3,  8(sp)

    mv s0, a0              # s0 = array base
    mv s1, a1              # s1 = N
    mv s2, a2              # s2 = log2N

    # Step 1: reorder array
    mv  a0, s0
    mv  a1, s1
    mv  a2, s2
    call reorder_array

    # Step 2: generate twiddle factors
    mv  a0, s1
    call gen_twiddle

    # Step 3: iterative stages
    li  s3, 1              # s3 = stage

ifft_stage_loop:
    bgt s3, s2, ifft_done

    li  t0, 1
    sll t0, t0, s3         # group_size = 2^stage
    srli t1, t0, 1         # half_size = group_size/2

    li  t2, 0              # group start = 0

ifft_group_loop:
    bge t2, s1, ifft_next_stage

    li  t3, 0              # k = 0

ifft_k_loop:
    bge t3, t1, ifft_next_group

    # load twiddle[k]
    la   t4, twiddle_real
    slli t5, t3, 2
    add  t4, t4, t5
    lw   t6, 0(t4)
    fmv.w.x ft0, t6        # ft0 = twiddle_real[k]

    la   t4, twiddle_imag
    add  t4, t4, t5
    lw   t6, 0(t4)
    fmv.w.x ft1, t6        # ft1 = twiddle_imag[k]

    # load even element
    add  t4, t2, t3
    slli t4, t4, 3
    add  t4, s0, t4
    lw   t6, 0(t4)
    fmv.w.x ft2, t6        # ft2 = even.real
    lw   t6, 4(t4)
    fmv.w.x ft3, t6        # ft3 = even.imag

    # load odd element
    add  t5, t2, t3
    add  t5, t5, t1
    slli t5, t5, 3
    add  t5, s0, t5
    lw   t6, 0(t5)
    fmv.w.x ft4, t6        # ft4 = odd.real
    lw   t6, 4(t5)
    fmv.w.x ft5, t6        # ft5 = odd.imag

    # t_real = tw.real*odd.real - tw.imag*odd.imag
    fmul.s ft6, ft0, ft4
    fmul.s ft7, ft1, ft5
    fsub.s ft6, ft6, ft7

    # t_imag = tw.real*odd.imag + tw.imag*odd.real
    fmul.s fa0, ft0, ft5
    fmul.s fa1, ft1, ft4
    fadd.s fa0, fa0, fa1

    # even = even + t
    fadd.s fa2, ft2, ft6
    fadd.s fa3, ft3, fa0
    fmv.x.w t6, fa2
    sw   t6, 0(t4)
    fmv.x.w t6, fa3
    sw   t6, 4(t4)

    # odd = even - t
    fsub.s fa2, ft2, ft6
    fsub.s fa3, ft3, fa0
    fmv.x.w t6, fa2
    sw   t6, 0(t5)
    fmv.x.w t6, fa3
    sw   t6, 4(t5)

    addi t3, t3, 1
    j ifft_k_loop

ifft_next_group:
    add t2, t2, t0
    j ifft_group_loop

ifft_next_stage:
    addi s3, s3, 1
    j ifft_stage_loop

ifft_done:
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    ld s3, 8(sp)
    addi sp, sp, 48
    ret
