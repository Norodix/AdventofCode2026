.data

printnum:
.asciz "%d\n"

empty_string:
.asciz ""

//barcodes:
.asciz "???"
.asciz "rgbrgbrgbr"
.asciz "?rv"
.asciz "o??v???y"
.asciz "??bg?v??"
.asciz "??b?????"
.word 0

barcodes:
#include "input"
.word 0


.text

.macro max out a b
	cmp \a, \b
	ble max_b
max_a: // a is greater
	mov \out, \a
	b max_out
max_b: // b is greater
	mov \out, \b
max_out:
.endm

// Starting with a string, collect the unique chars it has
// The function takes the unique colors, and does the following recursively
// Take the pattern so far
// In order apply the unique colors one by one at the end
// Test if the new pattern works. If the first n does not apply, abort and return 0
// If it does, count the number of chars and return it
// Then after all the chars are tested, if no solution is found go deeper
// Call the same function with each of the chars appended
// Return the result of the one with the minimum non-zero return

.global main

// contracts the string in-place, removing ? chars and duplicates
// x0 is the string
contract_string:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	// save string pointer
	mov x20, x0
	bl puts
	mov x0, x20
	bl strlen
	add x22, x20, x0 // x22 is the end pointer
	sub x21, x22, 1 // x21 is one before, because outer loop needs to stop there

	mov x0, x20
	mov x2, '?'
	1:
	ldrb w3, [x0]
	cmp w2, w3
	bne 2f
	strb wzr, [x0] // clear if ?
	2:
	add x0, x0, 1
	cmp x0, x22
	bne 1b

	// second loop to clear the duplicates
	mov x0, x20
	1:
	mov x1, x0
	add x1, x1, 1
	ldrb w2, [x0]
	cbz w2, 5f // don't bother if it is \0 anyway
	2:
	ldrb w3, [x1]
	cmp w2, w3
	bne 4f // they are different, continue
	3: // they are equal, so clear the second one
	strb wzr, [x1]
	4:
	add x1, x1, 1
	cmp x1, x22
	bne 2b
	5:
	add x0, x0, 1
	cmp x0, x21
	bne 1b

	// bubble the non-zeros to the front, order does not matter
	0:
	cmp x20, x21
	beq 99f
	1:
	mov x0, x20
	add x0, x0, 1
	2:
	ldrb w2, [x0, -1]
	cbnz w2, 3f
	ldrb w3, [x0]
	strb w3, [x0, -1]
	strb w2, [x0]
	3: // inner continue
	add x0, x0, 1
	cmp x0, x22
	bne 2b
	sub x22, x22, 1
	sub x21, x21, 1
	b 0b // start again until we have reached the end

99:
	mov x0, x20
	bl puts

	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	ret

// x0 points to a memory address that stores the criterium string
// x1 points to a memory address that stores the pattern
test_pattern:
	mov x5, x1
	// early return if pattern string is empty
	ldrb w2, [x1]
	cbnz w2, 1f
	mov x0, 0
	ret
1:
	ldrb w2, [x0]
	cbnz w2, 2f
	// if we get to the end without an early return, it fits
	mov x0, 1
	ret
2:	// still not at the end
	ldrb w3, [x5]
	cbnz w3, 3f // legit char from pattern
	mov x5, x1 // reset pattern to start
	ldrb w3, [x5]
3:
	mov w4, '?'
	cmp w2, w4
	beq 99f // continue
	cmp w2, w3
	beq 99f // continue
	// not the same and not wildcard, pattern does not match
	mov x0, 0
	ret
	
99:	// continue
	add x0, x0, 1
	add x5, x5, 1
	b 1b

// x0 points to a memory address that stores the pattern so far
// the pattern is assumed to be enough zeros to just append without worry (16)
// x1 points to a memory address that holds the criterium string
// x2 points to the legit colors (unique colors from x1)
fit_pattern:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!

	mov x26, 9999 // minimum legit pattern
	// save original arguments
	mov x20, x0
	mov x21, x1
	mov x22, x2
	// save a copy of the pattern to the stack
	stp xzr, xzr, [sp, -16]!
	mov x0, sp
	// x1 still valid
	mov x1, x20
	mov x2, 16
	bl strncpy

	// if pattern is longer than the string, it cannot mean good
	mov x0, x21
	bl strlen
	mov x25, x0
	mov x0, x20
	bl strlen
	cmp x0, x25
	bgt 97f // x0 (pattern len) > x1 (string length)

	// test if pattern works
	mov x0, x21 // x0 is the criterium string that is stored in x21 (originally x1)
	mov x1, sp // x1 is the pattern that comes from this stack
	bl test_pattern
	// it works, so lets just return with this, longer patterns make no sense
	cbnz x0, 98f

	// otherwise, recurse into the other colors
	// pattern start is sp
	// pattern next byte is x23 (the one where we are appending our new color)
	mov x23, sp
1:
	ldrb w0, [x23]
	cbz w0, 2f
	add x23, x23, 1
	b 1b
2:

	mov x24, x22
loop_colors:
	// append next color
	ldrb w0, [x24]
	strb w0, [x23]

	// enter recursion with this new pattern
	mov x0, sp
	mov x1, x21
	mov x2, x22
	bl fit_pattern
	// save the minimum to x26
	cmp x0, x26
	bge 3f
	mov x26, x0
3:
	add x24, x24, 1
	ldrb w0, [x24]
	cbnz x0, loop_colors
	
	// finished this level of recursion, return the minimum
	mov x0, x26
	b 99f
	
97: // pattern is no good, return with absurd length
	mov x0, 9999
	b 99f
98: // legit pattern found, return its length
	mov x0, sp
	bl strlen
99:
	add sp, sp, 16 // remove the saved pattern copy from stack
	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	ret

// x21 is the size of the grid edge
// x22 stores the index from the last step
// x23 is the sum accumulator
main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!
	stp x24, x25, [sp, -16]!

	stp xzr, xzr, [sp, -16]! // room for string manipulation

// loop through barcodes
	ldr x24, =barcodes
	mov x25, 0 // accumulator
1:
	ldrb w0, [x24]
	cbz x0, 98f // null char even after, must be over
	// set up valid chars
	mov x0, sp
	mov x1, x24
	mov x2, 16
	bl strncpy
	mov x0, sp
	bl contract_string
	// edge case if there is no valid chars then any one char suffices
	ldrb w0, [sp]
	cbnz w0, 2f
	mov x0, 1
	b 3f
2:
	ldr x0, =empty_string
	mov x1, x24
	mov x2, sp
	bl fit_pattern
3:
	add x25, x25, x0
	mov x1, x0
	ldr x0, =printnum
	bl printf
	// find the next \0 char
4:
	add x24, x24, 1
	ldrb w0, [x24]
	cbnz x0, 4b
	add x24, x24, 1
	b 1b

98:
	mov x1, x25
	ldr x0, =printnum
	bl printf

99:
	add sp, sp, 16
	ldp x24, x25, [sp], 16
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

.end
