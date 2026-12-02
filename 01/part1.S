.data

# nums: .word 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76
nums:
#include "input"
nums_end:

// array to store the number of occurences for each number
occurences:
.space 4000
occurences_size = . - occurences
nums_out:
.space 4000
nums_out_end:
numprint: .asciz "%d\n"
occurence_print: .asciz "%d occured %d times\n"

.text
.global main

// x21 is the start of the number array
// x22 is the end of the number array (1 byte over)
main:
	stp x21, x30, [sp, -16]!
	stp xzr, x22, [sp, -16]!

	ldr x0, =nums_out
	ldr x1, =nums_out_end
	mov x2, xzr
// preload nums_out indexes
0:
	str w2, [x0], 4
	add w2, w2, 1
	cmp x0, x1
	bne 0b

// count occurences to sort by them
	ldr x21, =nums
	ldr x22, =nums_end
	mov x0, x21
	ldr x3, =occurences
count:
	ldr w1, [x0]
	lsl x1, x1, 2
	add x1, x1, x3
	ldr x2, [x1]
	add x2, x2, 1
	str x2, [x1]
	add x0, x0, 4
	cmp x0, x22
	bne count

	ldr x0, =occurences
	mov x1, occurences_size
	ldr x8, =nums_out
	bl bubblesort

	ldr x21, =occurences
	ldr x22, =nums_out
	ldr x23, =nums_out_end

	b 3f
1:
	ldr x0, =occurence_print
	ldr w1, [x22]
	ldr w2, [x21]
	cbz x2, 2f
	bl printf
2:
	add x21, x21, 4
	add x22, x22, 4
3:
	cmp x22, x23
	bne 1b
99:
	ldp xzr, x22, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

// x0 is the pointer to sort
// x1 is the length in bytes
// x8 is the mathcing pointer to sort

// x6 is the matching array pointer
// x2 is the array index / array pointer
// x3 is scratch
// x4 is scratch
// x5 is scratch
bubblesort:
	// do not go until the last element as that would over-index
	mov x2, 4
	sub x1, x1, x2
	// x1 points to the last - 4
	add x1, x1, x0
1:
	// start from x0, the first element
	mov x2, x0
	mov x6, x8
2:
	// swap with previous if wrong order
	ldp w3, w4, [x2]
	cmp w3, w4
	blt no_swap
// swap
	stp w4, w3, [x2]
	ldp w3, w4, [x6]
	stp w4, w3, [x6]
	b swap_end
no_swap:
	stp w3, w4, [x2]
swap_end:
	add x2, x2, 4
	add x6, x6, 4

	cmp x2, x1
	bne 2b
	// one pass complete
	sub x1, x1, 4
	// do until the end is just the 0th element
	cmp x0, x1
	bne 1b
	ret
	
.end
