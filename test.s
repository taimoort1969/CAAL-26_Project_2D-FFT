.section .text
.global _start

_start:
    li a0, 1          # stdout
    la a1, msg        # address of message
    li a2, 13         # length
    li a7, 64         # write syscall
    ecall

    li a0, 0          # exit code 0
    li a7, 93         # exit syscall
    ecall

.section .data
msg:
    .string "Hello RISC-V\n"
