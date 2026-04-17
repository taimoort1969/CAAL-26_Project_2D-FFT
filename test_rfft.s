# test_rfft.s (Updated for Milestone 3 Vectorized FFT)
# Test vectorized FFT with N=8, input=[1,2,3,4,5,6,7,8]

.section .data
.align 4
input_arr:
    .float 1.0, 0.0
    .float 2.0, 0.0
    .float 3.0, 0.0
    .float 4.0, 0.0
    .float 5.0, 0.0
    .float 6.0, 0.0
    .float 7.0, 0.0
    .float 8.0, 0.0

# Required for Milestone 3 twiddle generation
# Changed to .word to match your twiddle logic in fft_vectorized.s
test_indices: .word 0, 1, 2, 3, 4, 5, 6, 7

title:  .string "Vectorized Iterative FFT N=8 input=[1,2,3,4,5,6,7,8]\n"
ok_msg: .string "FFT Execution Complete. Check terminal above for values.\n"

.align 4
stack_bottom:
    .space 2048
stack_top:

.section .text
.global _start

_start:
    # 0. Initialize Stack Pointer
    lla     sp, stack_top

    # 1. Generate Twiddle Factors (Vectorized)
    li      a0, 8                   # N = 8
    lla     a1, test_indices        # index array
    lla     a2, v_twiddle_real      # Defined in your fft_vectorized.s
    lla     a3, v_twiddle_imag      # Defined in your fft_vectorized.s
    call    generate_twiddle_vector

    # 2. Run Iterative FFT (Vectorized Wrapper)
    lla     a0, input_arr           # Base address
    li      a1, 8                   # N = 8
    li      a2, 3                   # log2N = 3

    # Start Cycle Counter
    rdcycle s10
    # ADD THIS TO test_rfft.s
    li a0, 1
    lla a1, title
    li a2, 53
    li a7, 64
    ecall
    call    iterative_fft_vector
    rdcycle s11                     # End Cycle Counter

    # 3. Print Header
    li      a0, 1
    lla     a1, title
    li      a2, 53
    li      a7, 64
    ecall

    # 4. Print Exit Message
    li      a0, 1
    lla     a1, ok_msg
    li      a2, 57
    li      a7, 64
    ecall

    # 5. Exit
    li      a0, 0
    li      a7, 94
    ecall
