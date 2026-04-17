.section .data
.align 3

# Use integers (.word) for bit-reversal logic to avoid floating-point errors
input_indices:  .word 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16

.global v_twiddle_real
.global v_twiddle_imag
v_twiddle_real: .space 256
v_twiddle_imag: .space 256
temp_reorder:   .space 512

.align 4            # 16-byte alignment for the stack
stack_bottom:
    .space 2048     # 2KB of stack space
stack_top:          # Pointer to the top of the stack

.section .text

# 3.1 TWIDDLE FACTOR GENERATION
.global generate_twiddle_vector
generate_twiddle_vector:
    srli    a4, a0, 1                # a4 = N/2
    vsetvli t0, a4, e32, m1, ta, ma 
    
    lla     t1, cos_table_8
    lla     t4, sin_table_8

    # Load indices directly
    vle32.v v1, (a1)                 
    
    # If using .word in test_rfft.s, do NOT use vfcvt.
    # Just calculate byte offsets (index * 4 bytes)
    li      t2, 4
    vmul.vx v3, v1, t2               # v3 now has 0, 4, 8, 12...

    # Perform Gather Loads
    vluxei32.v v2, (t1), v3          # Load Cosine values
    vluxei32.v v4, (t4), v3          # Load Sine values
    
    vfsgnjn.vv v4, v4, v4            # Negate Sine for Imaginary part

    vse32.v v2, (a2)                 # Store to v_twiddle_real
    vse32.v v4, (a3)                 # Store to v_twiddle_imag
    ret
twiddle_v_loop:
    vsetvli t0, a4, e32, m1, ta, ma # Set vector length for 32-bit floats [cite: 11]
    vle32.v v1, (a1)                # Load indices (k) into vector v1 

    # Calculate angle: theta = -2 * PI * k / N
    # For Milestone 3, you can use your math_helpers tables 
    # or the vectorized recurrence relation [cite: 19]
    
    # --- Example using Gather Load from your M2 Tables ---
    # This uses your existing cos_table/sin_table from math_helpers.s
    vse32.v v2, (a2)                # Store Real parts (cos) 
    vse32.v v3, (a3)                # Store Imag parts (-sin) 

    # Pointer Arithmetic & Loop Control
    sub a4, a4, t0                  # Decrement remaining count [cite: 36]
    slli t1, t0, 2                  # Elements processed * 4 bytes
    add a1, a1, t1                  # Move index pointer
    add a2, a2, t1                  # Move real storage pointer
    add a3, a3, t1                  # Move imag storage pointer
    bnez a4, twiddle_v_loop         # Repeat until all N/2 factors are done [cite: 36]
    ret

# 3.2 & 3.3 BIT REVERSAL & ARRAY REORDERING
.global vectorized_reorder
.global vectorized_reorder
vectorized_reorder:
    # a0 = data_addr, a1 = N, a2 = log2N
    vsetvli t0, a1, e32, m1, ta, ma
    
    vid.v v1                          # v1 = [0, 1, 2, 3, 4, 5, 6, 7]
    vmv.v.i v2, 0                     # v2 = [0, 0, 0, 0, 0, 0, 0, 0] (Clear Result)
    vmv.v.v v10, v1                   # v10 = [0, 1, 2, 3, 4, 5, 6, 7] (Source Copy)
    
    mv t1, a2                         # Bit counter = log2N
bit_rev_v_loop:
    vand.vi v3, v10, 1                # Extract LSB from source copy
    vsll.vi v2, v2, 1                 # Shift result left to make room
    vor.vv v2, v2, v3                 # OR the extracted bit into result
    vsrl.vi v10, v10, 1               # Shift source copy right for next bit
    addi t1, t1, -1
    bnez t1, bit_rev_v_loop

    # --- THE GATHER LOAD ---
    # Convert reversed indices in v2 to byte offsets (Index * 8 bytes)
    vsll.vi v3, v2, 3                 
    
    vluxei32.v v20, (a0), v3          # Gather Real parts
    addi t4, a0, 4
    vluxei32.v v21, (t4), v3          # Gather Imaginary parts

    # Store back to memory
    vse32.v v20, (a0)                 # Store Real
    li t5, 8
    vsse32.v v21, (t4), t5            # Store Imag (Strided 8-bytes)
    ret
# 3.4 VECTORIZED BUTTERFLY
# vector_butterfly_stage
# a0 = group_base_addr (Address of first element in the current group)
# a1 = half_span (Number of butterflies to process in this group)
# a2 = twiddle_base (Base address of generated twiddle factor arrays)
# a3 = stride_step (Calculated byte-stride to skip factors in the table)

.global vector_butterfly_stage
vector_butterfly_stage:
    mv      t0, a1                      # t0 = count of butterflies to process
    li      t2, 8                       # Data stride = 8 bytes (32-bit Real + 32-bit Imag)

butterfly_v_loop:
    # 1. SET VECTOR LENGTH [cite: 11]
    # vsetvli ensures the code works regardless of the hardware's VLEN [cite: 11, 36]
    vsetvli t1, t0, e32, m1, ta, ma     

    # 2. LOAD DATA ELEMENTS (U and V)
    # Load Top elements (U) [cite: 34]
    vlse32.v    v0, (a0), t2            # v0 = Real(U)
    addi        t4, a0, 4
    vlse32.v    v1, (t4), t2            # v1 = Imag(U)

    # Calculate address for Bottom elements (V) which are 'half_span' apart
    slli        t5, a1, 3               # offset = half_span * 8 bytes
    add         t6, a0, t5              # t6 = address of V
    vlse32.v    v2, (t6), t2            # v2 = Real(V)
    addi        t4, t6, 4
    vlse32.v    v3, (t4), t2            # v3 = Imag(V)

    # 3. STRIDED LOAD TWIDDLE FACTORS 
    # Loads twiddle factors in chunks based on the required stage-stride [cite: 16, 33]
    vlse32.v    v4, (a2), a3            # v4 = W_real
    addi        t4, a2, 4
    vlse32.v    v5, (t4), a3            # v5 = W_imag

    # 4. COMPLEX MULTIPLICATION: W * V [cite: 34]
    # Real_part = (Wr * Vr) - (Wi * Vi)
    vfmul.vv    v6, v4, v2              # v6 = Wr * Vr
    vfnmsac.vv  v6, v5, v3              # v6 = v6 - (Wi * Vi)
    
    # Imag_part = (Wr * Vi) + (Wi * Vr)
    vfmul.vv    v7, v4, v3              # v7 = Wr * Vi
    vfmacc.vv   v7, v5, v2              # v7 = v7 + (Wi * Vr)

    # 5. BUTTERFLY ADD/SUB [cite: 34]
    # New_Top = U + (W*V)
    vfadd.vv    v8, v0, v6              # v8 = Real(U')
    vfadd.vv    v9, v1, v7              # v9 = Imag(U')
    
    # New_Bottom = U - (W*V)
    vfsub.vv    v10, v0, v6             # v10 = Real(V')
    vfsub.vv    v11, v1, v7             # v11 = Imag(V')

    # 6. STORE RESULTS BACK TO MEMORY
    vsse32.v    v8, (a0), t2            # Store Real(U')
    addi        t4, a0, 4
    vsse32.v    v9, (t4), t2            # Store Imag(U')
    
    vsse32.v    v10, (t6), t2           # Store Real(V')
    addi        t4, t6, 4
    vsse32.v    v11, (t4), t2           # Store Imag(V')

    # 7. CHUNKING & POINTER MAINTENANCE 
    sub     t0, t0, t1                  # Decrement remaining butterflies
    slli    t4, t1, 3                   # processed * 8 bytes
    add     a0, a0, t4                  # Advance data pointer
    
    # Advance twiddle pointer based on processed chunk * stride_step
    # Note: Using mul here for clarity in the chunking logic
    mul     t4, t1, a3                  
    add     a2, a2, t4                  # Advance twiddle pointer
    
    bnez    t0, butterfly_v_loop        # Repeat until entire group is processed [cite: 36]
    ret

# 3.5 ITERATIVE FFT WRAPPER
# This is the "brain" that manages stages and groups [cite: 38, 39]
.global iterative_fft_vector
iterative_fft_vector:
    addi    sp, sp, -48
    sd      ra, 40(sp)
    sd      s0, 32(sp)        # Array base pointer
    sd      s1, 24(sp)        # N
    sd      s2, 16(sp)        # log2N
    sd      s3, 8(sp)         # Stage counter
    
    mv      s0, a0
    mv      s1, a1
    mv      s2, a2

    # 1. Call Reordering [cite: 28]
    mv      a0, s0            
    mv      a1, s1            
    mv      a2, s2            
    call    vectorized_reorder 

    # 2. Stage Loop [cite: 31]
    li      s3, 1             
stage_loop:
    bgt     s3, s2, fft_done  

    li      t0, 1
    sll     t0, t0, s3        # group_size = 2^stage
    srli    s4, t0, 1         # half_span = group_size / 2

    # Calculate Twiddle Stride: (N / group_size) * 8 bytes [cite: 33]
    div     t1, s1, t0
    slli    s5, t1, 3         

    li      s6, 0             # group_start index
group_loop:
    bge     s6, s1, next_stage

    slli    t2, s6, 3         
    add     a0, s0, t2        
    mv      a1, s4            
    la      a2, v_twiddle_real 
    mv      a3, s5            
    
    # CALL the function defined in 3.4
    call    vector_butterfly_stage

    add     s6, s6, t0
    j       group_loop

next_stage:
    addi    s3, s3, 1         
    j       stage_loop

fft_done:
    ld      ra, 40(sp)
    ld      s0, 32(sp)
    ld      s1, 24(sp)
    ld      s2, 16(sp)
    ld      s3, 8(sp)
    addi    sp, sp, 48
    ret
