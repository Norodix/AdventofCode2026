.data

steps:
// .asciz "vbgyor"
#include "input"
steps_end:
indexes:
.asciz "roygbv"
printnum:
.asciz "%d\n"

.text
.global main

// x21 is the current step pointer
// x22 stores the index from the last step
// x23 is the sum accumulator
main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!

	ldr x0, =steps
	bl get_inter_color_steps
	mov x1, x0

3:
	ldr x0, =printnum
	bl printf
99:
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

get_inter_color_steps:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!

	mov x21, x0
	mov x22, 0 // starts from 0
	mov x23, 0 // sum
// loop through the steps and calculate the offset
1:
	ldrb w0, [x21], 1
	cbz w0, 99f // while not \0
	bl get_index_from_char
	// x0 is the next step, x22 is the previous step
	sub x22, x0, x22
	cmp x22, xzr
	// if more than zero, just use as-is
	bgt 2f
	// otherwise add 6
	add x22, x22, 6
2:
	add x23, x23, x22
	
	// save next index to previous
	mov x22, x0
	b 1b

99:
	mov x0, x23
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	ret

// x0 is the character
// TODO implement jump table
get_index_from_char:
	ldr x1, =indexes
	mov x3, x1
1:
	ldrb w2, [x1]
	cmp x0, x2
	bne 2f

	// found it
	sub x0, x1, x3
	ret
2:
	add x1, x1, 1
	cbnz x1, 1b
	ret
.end
