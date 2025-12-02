.text
.global _start

_start:
    // --- 1. Read from STDIN (Syscall #63) ---
    mov x8, #63         // x8 = syscall number for 'read'
    mov x0, #0          // x0 = file descriptor 0 (STDIN)
    adr x1, buffer      // x1 = address of the input buffer
    mov x2, #20000      // x2 = maximum number of bytes to read (buffer size)
    svc #0              // Execute read syscall

    // buffer now contains the input

    // x0: buffer position, address
    // x1: current character
    // x2: current count
    // x3: direction
    // x4: current value being read
    // x6: answer
    adr x0, buffer // x0 = buffer
    mov x2, #50

main_loop:
    ldrb w3, [x0], #1 // x3 = direction; x0++
    cmp x3, #0
    beq end // If we hit a null byte, end
    mov x4, #0 // x4 = 0
read_integer:
    ldrb w5, [x0], #1 // x5 = number from stdin
    cmp x5, #'\n'
    beq dec_integer // Break if hit newline
    mov x1, #10
    mul x4, x4, x1 // multiply number by 10
    sub x5, x5, #'0' // convert to integer
    add x4, x4, x5 // add new number
    b read_integer
    // x3 is the direction
    // x4 is the integer
dec_integer:
    CMP x4, #100
    blt integer_small_enough
    // Increment answer
    ldr x1, answer
    add x1, x1, #1
    stp x2, x3, [SP, #-16]!
    adr x2, answer
    str x1, [x2]
    ldp x2, x3, [SP], #16
    // Decrease x4 by 100
    sub x4, x4, #100
    b dec_integer

integer_small_enough:
    // now time to add or subtract to / from running total
    // x4 is new value
    // running total is in x2
    // if 'R', jump
    CMP x3, #'R'
    beq found_R

found_L:
    sub x2, x2, x4
    CMP x2, #0
    bge check_if_gt_100
less_than_zero:
    // Increment answer (should probably be a subroutine)
    ldr x1, answer
    add x1, x1, #1
    stp x2, x3, [SP, #-16]!
    adr x2, answer
    str x1, [x2]
    ldp x2, x3, [SP], #16
    add x2, x2, #100
    b check_if_gt_100

found_R:
    add x2, x2, x4

check_if_gt_100:
    cmp x2, #100
    blt main_loop
    // x2 >= 100
    // Increment answer (should probably be a subroutine)
    ldr x1, answer
    add x1, x1, #1
    stp x2, x3, [SP, #-16]!
    adr x2, answer
    str x1, [x2]
    ldp x2, x3, [SP], #16
    sub x2, x2, #100
    b main_loop


end:
    // answer contains the answer
    // nothing else matters
    ldr x0, answer
    // determine how many places to print out
    mov x7, #0
    mov x2, #10
places_loop:
    cmp x0, #0
    beq places_loop_end
    add x7, x7, #1
    sdiv x0, x0, x2
    cmp x0, #0
    bgt places_loop

places_loop_end:
    mov x8, x7
    ldr x0, answer
    adr x1, output
    add x1, x1, x7

print_loop:
    mov x2, #10
    sdiv x3, x0, x2
    mov x7, #10
    mul x2, x3, x7
    sub x2, x0, x2
    add x2, x2, #'0'
    mov x0, x3
    strb w2, [x1]
    sub x1, x1, #1
    adr x2, output
    cmp x1, x2
    bne print_loop

adr x1, output
find_print_start:
    ldrb w2, [x1]
    cmp x2, #0
    bne write_answer
    add x1, x1, #1
    b find_print_start

write_answer:
    // Newline
    // x1 holds print start
    // x8 holds length
    add x0, x1, x8
    add x8, x8, #1
    mov x2, #'\n'
    strb w2, [x0]

    // Syscall for 'write' (number 64)
    mov x2, x8          // Third argument (x2): length of the message string
    mov x8, #64         // Syscall number for 'write' in x8 (or w8)
    mov x0, #1          // First argument (x0): file descriptor 1 (STDOUT)
    // adr x1, output      // Second argument (x1): address of the message string
    svc #0              // Invoke syscall


    // --- 3. Exit (Syscall #93) ---
    mov x8, #93         // x8 = syscall number for 'exit'
    mov x0, #0          // x0 = exit code 0
    svc #0              // Execute exit syscall

.data
.bss
answer:
    .quad 0
output:
    .zero 10 // 10 bytes for the output
buffer:
    .zero 20000           // Reserve 100 uninitialized bytes for the input buffer
