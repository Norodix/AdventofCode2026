.data

steps:
# .asciz "roygbvroygbvroygbv"
# .asciz "groovyyoyo"
#include "input"
steps_end:
indexes:
.asciz "roygbv"

intercolor_order:
.asciz "vbgyo"
intercolor_end:

printnum:
.asciz "%d\n"

occurences:
.space 24
occurences_end:

.text
.global main

// x21 is the current step pointer
// x22 stores the index from the last step
// x23 is the sum accumulator
main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!

	ldr x21, =steps
	mov x23, 0 // sum
// loop through the steps and calculate the occurences
1:
	ldrb w0, [x21], 1
	cbz w0, 3f // while not \0
	bl get_index_from_char
	// x0 is the next step
	lsl x0, x0, 2 // x0 is the offset into the occurences array
	ldr x2, =occurences
	add x2, x2, x0 // x2 is the pointer in the occurences array
	// increment number in array
	ldr x3, [x2]
	add x3, x3, 1
	str x3, [x2]
	// loop
	b 1b

3:
	// occurences 0 (r) is the starting position, so it adds 1 more
	ldr x2, =occurences
	ldr w0, [x2]
	add w0, w0, 1
	str w0, [x2]
	// occurences have been calculated

	// zero out the characters in intercolor order which do not occur
	bl contract_intercolor
	bl puts
	ldr x0, =intercolor_order
	// Count the number of bytes remaining
	bl strlen
	// This would not if there was no "o" in the input string, but there is so...
	// inter-color steps are 6x-5
	mov x1, 6
	mul x0, x0, x1
	sub x0, x0, 5
	mov x23, x0

	ldr x0, =printnum
	mov x1, x23
	bl printf

	// sum the non-zero occurences
	ldr x0, =occurences
	ldr x2, =occurences_end
4:
	// increment number in array
	ldr w3, [x0]
	cbz w3, 5f
	sub w3, w3, 1
	mov w1, 6
	mul w3, w3, w1
	add x23, x23, x3
5:
	add x0, x0, 4
	cmp x0, x2
	bne 4b

	ldr x0, =printnum
	mov x1, x23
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

// x21 is the end of the string
// x22 is the read pointer
contract_intercolor:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!
	ldr x21, =intercolor_end
	ldr x22, =intercolor_order
1:
	cmp x22, x21
	beq 2f
	ldrb w0, [x22]
	// get the number of occurences
	bl get_index_from_char
	lsl x0, x0, 2
	ldr x1, =occurences
	add x1, x1, x0
	ldr w2, [x1]
	cbnz w2, loop_end
	// if occured zero times, replace with 0
	strb w2, [x22]
loop_end:
	add x22, x22, 1
	b 1b

2:
	ldr x0, =intercolor_order
	sub x1, x22, x0
	bl bubblesort

99:
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	ret


// x0 is the pointer to sort
// x1 is the length in bytes

// x6 is the matching array pointer
// x2 is the array index / array pointer
// x3 is scratch
// x4 is scratch
// x5 is scratch
bubblesort:
	// x1 points over the last
	add x1, x1, x0
	sub x1, x1, 1
1:
	// start from x0, the first element
	mov x2, x0
2:
	ldrb w3, [x2]
	ldrb w4, [x2, 1]
	// if w3 is zero, we should swap
	cbnz w3, no_swap
// swap
	strb w4, [x2]
	strb w3, [x2, 1]
	b swap_end
no_swap:
	strb w3, [x2]
	strb w4, [x2, 1]
swap_end:
	add x2, x2, 1

	cmp x2, x1
	bne 2b
	// one pass complete
	sub x1, x1, 1
	// do until the end is just the 0th element
	cmp x0, x1
	bne 1b
	ret
	

.end
