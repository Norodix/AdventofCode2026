.data

printnum:
.asciz "%d\n"

pattern:
.asciz "abc"

empty_string:
.asciz ""
good_string:
.asciz "a?c?bcabc"
bad_string:
.asciz "a?c?bcabb"
contract_test:
.asciz "a???b???dc"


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
	ldr x1, =empty_string
	bl test_pattern
	mov x1, x0
	ldr x0, =printnum
	bl printf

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

	ldr x0, =good_string
	bl contract_string
	ldr x0, =contract_test
	bl contract_string
	ldr x0, =contract_test
	bl puts





99:
	ldp x24, x25, [sp], 16
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

.end
