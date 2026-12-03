.data

map:
#include "input"
// .ascii "#####"
// .ascii "#####"
// .ascii "#####"
// .ascii "#####"
// .ascii "#####"
.byte 0
map_end:


printnum:
.asciz "%d\n"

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

// x21 is the size of the grid edge
// x22 stores the index from the last step
// x23 is the sum accumulator
main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!
	stp x24, x25, [sp, -16]!

	ldr x0, =map
	bl puts

	ldr x0, =map
	bl strlen

	// convert to float, call sqrt and then back
	scvtf d0, x0
	bl sqrt
	fcvtzs x21, d0

	// tripple nested loop
	// x22 is top left corner's row
	// x23 is top left corner's column
	// x24 is the size of the square
	// x25 is the accumulator
	mov x25, 0

	mov x22, 0
loop_row:
	mov x23, 0
loop_col:
	// x1 is max size (1 means 1 step so 2x2 square)
	max x24 x22 x23
	sub x24, x21, x24
	sub x24, x24, 1
loop_square:
	// x24 is the maximum step-size
	// zero step is not considered a square, so skip it too
	cbz x24, loop_square_end

	mov x0, x22 // row
	mov x1, x23 // col
	mov x2, x24 // step
	mov x3, x21 // total size
	bl check_square
	add x25, x25, x0 // accumulate

	sub x24, x24, 1
	b loop_square
loop_square_end:


	add x23, x23, 1
	cmp x23, x21
	blt loop_col
loop_col_end:
	
	add x22, x22, 1
	cmp x22, x21
	blt loop_row
loop_row_end:

	mov x1, x25
	ldr x0, =printnum
	bl printf

99:
	ldp x24, x25, [sp], 16
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

.macro test_square
	ldrb w7, [x5]
	cmp x7, x6
	bne not_square
.endm
// x0 is the row
// x1 is the column
// x2 is the size (step-size)
// x3 is the total size
check_square:
	// x3 is validity
	mov x4, 1
	// ax+b -> madd to, a, x, b
	madd x5, x0, x3, x1
	ldr x7, =map
	add x5, x7, x5
	mov x6, '#'

	// top left
	test_square

	// top right
	add x5, x5, x2
	test_square

	// bottom right
	madd x5, x3, x2, x5
	test_square

	// bottom left
	sub x5, x5, x2
	test_square

	mov x0, 1
	ret

not_square:
	mov x0, 0
	ret


.end
