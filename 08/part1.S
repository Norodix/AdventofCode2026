.data

password_start=60
password_len=8
password_space=password_start+password_len
password:
.asciz "abcde"
.space password_space
password_end:

printnum:
.asciz "%d\n"
printnum_tab:
.asciz "%d\t"

.text

.global main

main:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!

	// put the write pointer to the first 0 char
	// x20 is the write pointer
	ldr x20, =password
1:
	add x20, x20, 1
	ldrb w0, [x20]
	cbnz w0, 1b

	// save the end pointer to a register
	// x21 is the end pointer
	ldr x21, =password_end

	// while write_pointer != end_pointer
	// x22 is the step counter (steps are 0 indexed contrary to the task)
	mov x22, 0
	// set pointer to end of copy area
5:
	ldr x23, =password
	add x23, x23, x22 // x23 points to the first letter that is to be copied last
	add x24, x23, x22 // x24 points to the last letter that is to be copied first
10:
	// copy while decrementing pointer
	ldrb w0, [x24], -1
	strb w0, [x20], 1
	cmp x20, x21
	beq password_buffer_full
	cmp x24, x23
	bge 10b
	// increment step counter
	add x22, x22, 1
	b 5b

password_buffer_full:
	ldr x0, =password
	add x0, x0, password_start
	sub x0, x0, 1
	add x1, x0, password_len
	strb wzr, [x1]
	bl puts

	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end
