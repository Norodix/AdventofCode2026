.data

printnum:
.asciz "%d\n"

empty_string:
.asciz ""

// barcode:
.asciz "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"
.word 0

barcode:
#include "input2"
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

.global main

// x0 points to a memory address that stores the criterium string
// x1 is the proposed pattern length
// x2 is the offset to test in the string
test_pattern_offset:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!

	// save original args
	mov x20, x0
	mov x21, x1
	mov x22, x20
	mov x23, 0 // x23 is the currently accepted color for this position
	// 0 if it is still up for grabs
	mov x24, '?' // helper

1:
	add x22, x22, 1
	ldrb w0, [x22]
	cbnz w0, 1b
	// x22 now holds the end pointer

	// start with offset x2
	add x0, x20, x2
2:
	ldrb w1, [x0]
	cmp w1, w24
	beq 3f
	cbz x23, save_col
	// not about to be saved, not wildcard, check if the same
	cmp w1, w23
	beq 3f
	// not same, already save and not wildcard, this means fail
	b pattern_fail
save_col:
	mov x23, x1
3:
	add x0, x0, x21
	cmp x0, x22
	bge pattern_good // reached the end without early return, good
	b 2b // otherwise keep looking

pattern_fail:
	mov x0, 0
	b 99f
pattern_good:
	mov x0, 1
99:
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	ret

// x0 points to a memory address that stores the criterium string
// x1 is the proposed pattern length
test_pattern:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!

	mov x20, x0
	mov x21, x1

	mov x22, 0
1:
	mov x0, x20
	mov x1, x21
	mov x2, x22
	bl test_pattern_offset
	cbz x0, 98f
	add x22, x22, 1
	cmp x22, x21
	blt 1b

	// tested all offsets without fail, success
	mov x0, 1
	b 99f
98:
	mov x0, 0
99:
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	ret



main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!
	stp x24, x25, [sp, -16]!


	mov x20, 1 // proposed cycle len
	ldr x22, =barcode // barcode address
	mov x0, x22
	bl strlen
	mov x21, x0

1:
	mov x0, x22
	mov x1, x20
	bl test_pattern
	cbnz x0, 2f

	add x20, x20, 1
	cmp x20, x21
	ble 1b
2:	
	mov x1, x20
	ldr x0, =printnum
	bl printf

99:
	ldp x24, x25, [sp], 16
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

.end
