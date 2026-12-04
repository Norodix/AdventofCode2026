.data

printnum:
.asciz "%d\n"

pattern:
.asciz "abc"

good_string:
.asciz "a?c?bcabc"
bad_string:
.asciz "a?c?bcabb"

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

// x0 points to a memory address that stores the criterium string
// x1 points to a memory address that stores the pattern
test_pattern:
	mov x5, x1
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

colors_len = 6
// x0 points to a memory address that stores the pattern so far
// x1 points to a memory address that stores the remaining chars
fit_pattern:

// x21 is the size of the grid edge
// x22 stores the index from the last step
// x23 is the sum accumulator
main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!
	stp x24, x25, [sp, -16]!

	ldr x0, =good_string
	ldr x1, =pattern
	bl test_pattern
	mov x1, x0
	ldr x0, =printnum
	bl printf

	ldr x0, =bad_string
	ldr x1, =pattern
	bl test_pattern
	mov x1, x0
	ldr x0, =printnum
	bl printf


99:
	ldp x24, x25, [sp], 16
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

.end
