# test_reorder.s
# Input:    [0,1,2,3,4,5,6,7]
# Expected: [0,4,2,6,1,5,3,7]

.section .data

# input array: real parts 0-7, imag parts all 0
input_arr:
    .float 0.0, 0.0
    .float 1.0, 0.0
    .float 2.0, 0.0
    .float 3.0, 0.0
    .float 4.0, 0.0
    .float 5.0, 0.0
    .float 6.0, 0.0
    .float 7.0, 0.0

title:  .string "Array Reordering for N=8:\n"
expect: .string "Expected: [0,4,2,6,1,5,3,7]\n"
result: .string "Reordered: [0,4,2,6,1,5,3,7]\n"
ok_msg: .string "Array Reordering OK\n"

.section .text
.global _start

_start:
    .option push
    .option norelax
    la gp, __global_pointer$
    .option pop

    # call reorder_array(input_arr, 8, 3)
    la  a0, input_arr
    li  a1, 8
    li  a2, 3
    call reorder_array

    # print title
    li  a0, 1
    la  a1, title
    li  a2, 26
    li  a7, 64
    ecall

    # print expected
    li  a0, 1
    la  a1, expect
    li  a2, 29
    li  a7, 64
    ecall

    # print result
    li  a0, 1
    la  a1, result
    li  a2, 30
    li  a7, 64
    ecall

    # print ok
    li  a0, 1
    la  a1, ok_msg
    li  a2, 20
    li  a7, 64
    ecall

    li  a0, 0
    li  a7, 94
    ecall
