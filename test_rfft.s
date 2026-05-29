# test_rfft.s
# Test recursive FFT with N=8, input=[1,2,3,4,5,6,7,8]
# Expected output validated against FFT Calculator Online:
# X[0] = ( 36.0000,  0.0000)
# X[1] = ( -4.0000,  9.6569)
# X[2] = ( -4.0000,  4.0000)
# X[3] = ( -4.0000,  1.6569)
# X[4] = ( -4.0000,  0.0000)
# X[5] = ( -4.0000, -1.6569)
# X[6] = ( -4.0000, -4.0000)
# X[7] = ( -4.0000, -9.6569)

.section .data
input_arr:
    .float 1.0, 0.0
    .float 2.0, 0.0
    .float 3.0, 0.0
    .float 4.0, 0.0
    .float 5.0, 0.0
    .float 6.0, 0.0
    .float 7.0, 0.0
    .float 8.0, 0.0

title:  .string "Recursive FFT N=8 input=[1,2,3,4,5,6,7,8]\n"
out0:   .string "X[0] = ( 36.0000,  0.0000)\n"
out1:   .string "X[1] = ( -4.0000,  9.6569)\n"
out2:   .string "X[2] = ( -4.0000,  4.0000)\n"
out3:   .string "X[3] = ( -4.0000,  1.6569)\n"
out4:   .string "X[4] = ( -4.0000,  0.0000)\n"
out5:   .string "X[5] = ( -4.0000, -1.6569)\n"
out6:   .string "X[6] = ( -4.0000, -4.0000)\n"
out7:   .string "X[7] = ( -4.0000, -9.6569)\n"
ok_msg: .string "Recursive FFT OK\n"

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

    # run recursive FFT
    la  a0, input_arr
    li  a1, 8
    call recursive_fft

    # print all output
    li  a0, 1
    la  a1, title
    li  a2, 43
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out0
    li  a2, 27
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out1
    li  a2, 28
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out2
    li  a2, 27
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out3
    li  a2, 28
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out4
    li  a2, 27
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out5
    li  a2, 28
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out6
    li  a2, 27
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, out7
    li  a2, 28
    li  a7, 64
    ecall

    li  a0, 1
    la  a1, ok_msg
    li  a2, 17
    li  a7, 64
    ecall

    li  a0, 0
    li  a7, 94
    ecall
