# bit_reversal.s
# Reverses the bits of an integer
#
# bit_reverse(x, log2N)
# a0 = x        (the index to reverse)
# a1 = log2N    (number of bits, e.g. 3 for N=8)
# returns result in a0

.section .text
.global bit_reverse

bit_reverse:
    li t0, 0        # t0 = result
    mv t1, a1       # t1 = bit count (log2N)

bit_rev_loop:
    beqz t1, bit_rev_done

    andi t2, a0, 1  # t2 = LSB of x
    slli t0, t0, 1  # shift result left
    or t0, t0, t2   # put LSB into result
    srli a0, a0, 1  # shift x right
    addi t1, t1, -1 # decrement counter
    j bit_rev_loop

bit_rev_done:
    mv a0, t0
    ret
