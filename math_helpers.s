.section .data
.global cos_table_8
.global sin_table_8
.global cos_table_16
.global sin_table_16
.global cos_table_32
.global sin_table_32

cos_table_8:
    .float  1.0000
    .float  0.7071
    .float  0.0000
    .float -0.7071
    .float -1.0000
    .float -0.7071
    .float  0.0000
    .float  0.7071

sin_table_8:
    .float  0.0000
    .float  0.7071
    .float  1.0000
    .float  0.7071
    .float  0.0000
    .float -0.7071
    .float -1.0000
    .float -0.7071

cos_table_16:
    .float  1.0000
    .float  0.9239
    .float  0.7071
    .float  0.3827
    .float  0.0000
    .float -0.3827
    .float -0.7071
    .float -0.9239
    .float -1.0000
    .float -0.9239
    .float -0.7071
    .float -0.3827
    .float  0.0000
    .float  0.3827
    .float  0.7071
    .float  0.9239

sin_table_16:
    .float  0.0000
    .float  0.3827
    .float  0.7071
    .float  0.9239
    .float  1.0000
    .float  0.9239
    .float  0.7071
    .float  0.3827
    .float  0.0000
    .float -0.3827
    .float -0.7071
    .float -0.9239
    .float -1.0000
    .float -0.9239
    .float -0.7071
    .float -0.3827

cos_table_32:
    .float  1.0000
    .float  0.9808
    .float  0.9239
    .float  0.8315
    .float  0.7071
    .float  0.5556
    .float  0.3827
    .float  0.1951
    .float  0.0000
    .float -0.1951
    .float -0.3827
    .float -0.5556
    .float -0.7071
    .float -0.8315
    .float -0.9239
    .float -0.9808
    .float -1.0000
    .float -0.9808
    .float -0.9239
    .float -0.8315
    .float -0.7071
    .float -0.5556
    .float -0.3827
    .float -0.1951
    .float  0.0000
    .float  0.1951
    .float  0.3827
    .float  0.5556
    .float  0.7071
    .float  0.8315
    .float  0.9239
    .float  0.9808

sin_table_32:
    .float  0.0000
    .float  0.1951
    .float  0.3827
    .float  0.5556
    .float  0.7071
    .float  0.8315
    .float  0.9239
    .float  0.9808
    .float  1.0000
    .float  0.9808
    .float  0.9239
    .float  0.8315
    .float  0.7071
    .float  0.5556
    .float  0.3827
    .float  0.1951
    .float  0.0000
    .float -0.1951
    .float -0.3827
    .float -0.5556
    .float -0.7071
    .float -0.8315
    .float -0.9239
    .float -0.9808
    .float -1.0000
    .float -0.9808
    .float -0.9239
    .float -0.8315
    .float -0.7071
    .float -0.5556
    .float -0.3827
    .float -0.1951

.section .text
.global get_cos
.global get_sin

# get_cos(k, N) -> fa0 = cos(2*pi*k/N)
# a0 = k, a1 = N
get_cos:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd a0, 16(sp)
    sd a1,  8(sp)

    li t0, 8
    beq a1, t0, gc_8
    li t0, 16
    beq a1, t0, gc_16
    la t1, cos_table_32
    j gc_load
gc_8:
    la t1, cos_table_8
    j gc_load
gc_16:
    la t1, cos_table_16
gc_load:
    ld t2, 16(sp)      # reload k
    slli t2, t2, 2     # k * 4
    add t1, t1, t2
    flw fa0, 0(t1)

    ld ra, 24(sp)
    addi sp, sp, 32
    ret

# Wrappers for libm single-precision sqrtf and logf
.global fsqrt
fsqrt:
    addi sp, sp, -16
    sd ra, 8(sp)
    # input: fa0 (float)
    call sqrtf
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

.global flog
flog:
    addi sp, sp, -16
    sd ra, 8(sp)
    # input: fa0 (float)
    call logf
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

get_sin:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd a0, 16(sp)
    sd a1,  8(sp)

    li t0, 8
    beq a1, t0, gs_8
    li t0, 16
    beq a1, t0, gs_16
    la t1, sin_table_32
    j gs_load
gs_8:
    la t1, sin_table_8
    j gs_load
gs_16:
    la t1, sin_table_16
gs_load:
    ld t2, 16(sp)      # reload k
    slli t2, t2, 2     # k * 4
    add t1, t1, t2
    flw fa0, 0(t1)

    ld ra, 24(sp)
    addi sp, sp, 32
    ret
