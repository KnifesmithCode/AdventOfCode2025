// hello.s
// Print "Hello, world!" to standard output using syscalls

.text
.global _start

_start:
    // Syscall for 'write' (number 64)
    mov x8, #64         // Syscall number for 'write' in x8 (or w8)
    mov x0, #1          // First argument (x0): file descriptor 1 (STDOUT)
    adr x1, message     // Second argument (x1): address of the message string
    mov x2, #14         // Third argument (x2): length of the message string (14 bytes)
    svc #0              // Invoke syscall

_exit:
    // Syscall for 'exit' (number 93)
    mov x8, #93         // Syscall number for 'exit' in x8 (or w8)
    mov x0, #0          // First argument (x0): exit code 0 (success)
    svc #0              // Invoke syscall

.data
message:
    .ascii "Hello, world!\n"
