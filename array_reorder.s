# array_reorder.s
# Reorders input array in-place using bit reversal
# Each element = 8 bytes (4 real + 4 imag)

.section .text
.global reorder_array

# reorder_array(arr, N, log2N)
# a0 = base address, a1 = N, a2 = log2N
reorder_array:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3,  8(sp)

    mv s0, a0              # s0 = array base
    mv s1, a1              # s1 = N
    mv s2, a2              # s2 = log2N
    li s3, 0               # s3 = i

reorder_loop:
    bge s3, s1, reorder_done

    mv  a0, s3
    mv  a1, s2
    call bit_reverse       # a0 = bit_reverse(i)
    mv  t3, a0             # t3 = j

    ble t3, s3, skip_swap  # skip if j <= i

    # compute addresses
    slli t4, s3, 3         # i * 8
    add  t4, s0, t4        # t4 = &arr[i]
    slli t5, t3, 3         # j * 8
    add  t5, s0, t5        # t5 = &arr[j]

    # swap real parts
    lw  t0, 0(t4)
    lw  t1, 0(t5)
    sw  t1, 0(t4)
    sw  t0, 0(t5)

    # swap imag parts
    lw  t0, 4(t4)
    lw  t1, 4(t5)
    sw  t1, 4(t4)
    sw  t0, 4(t5)

skip_swap:
    addi s3, s3, 1
    j reorder_loop

reorder_done:
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    ld s3,  8(sp)
    addi sp, sp, 48
    ret
