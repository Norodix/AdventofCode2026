.data

map:
#include "input"

.ascii ".#..."
.ascii "....#"
.ascii "....."
.ascii "#...."
.ascii "...#."
.byte 0

.ascii "..#...."
.ascii "....#.."
.ascii ".#....#"
.ascii "...#..."
.ascii "#....#."
.ascii "..#...."
.ascii "....#.."
.byte 0

.ascii "#..#..#"
.ascii "......."
.ascii "......."
.ascii "#..#..#"
.ascii "......."
.ascii "......."
.ascii "#..#..#"
.byte 0

.ascii "#######"
.ascii "#######"
.ascii "#######"
.ascii "#######"
.ascii "#######"
.ascii "#######"
.ascii "#######"
.byte 0

.ascii "#.###"
.ascii ".##.#"
.ascii "##.##"
.ascii ".#.#."
.ascii ".##.#"
.byte 0


printnum:
.asciz "%d\n"
printpair:
.asciz "%d %d\n"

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
main:
	stp x21, x30, [sp, -16]!
	stp x22, x23, [sp, -16]!
	stp x24, x25, [sp, -16]!

	ldr x0, =map
	bl puts

	ldr x0, =map
	bl strlen
	mov x24, x0

	// convert to float, call sqrt and then back
	scvtf d0, x0
	bl sqrt
	fcvtzs x21, d0

	// nested loop
	// find each pair of # chars
	// from the 2 chars, we know where the 3rd and 4th should be
	// check that they are valid positions and that they are all #

	// x22 is the outer loop
	// x23 is the inner loop
	// x24 is the total string length
	mov x22, 0
	mov x25, 0
	mov w8, '#'
loop_outer:
	mov w8, '#'
	add x23, x22, 1
	ldr x0, =map
	add x0, x0, x22
	ldrb w0, [x0]
	cmp w0, w8
	bne loop_outer_continue
loop_inner:
	mov w8, '#'
	ldr x0, =map
	add x0, x0, x23
	ldrb w0, [x0]
	cmp w0, w8
	bne loop_inner_continue

	// both are #, go to the check
	mov x0, x22
	mov x1, x23
	mov x2, x21
	bl check_square
	add x25, x25, x0 // accumulate
	cbz x0, loop_inner_continue

	ldr x0, =printpair
	mov x1, x22
	mov x2, x23
	bl printf
	
loop_inner_continue:
	add x23, x23, 1
	cmp x23, x24
	blt loop_inner

loop_outer_continue:
	add x22, x22, 1
	cmp x22, x24
	blt loop_outer



	mov x1, x25
	ldr x0, =printnum
	bl printf

99:
	ldp x24, x25, [sp], 16
	ldp x22, x23, [sp], 16
	ldp x21, x30, [sp], 16
	mov x0, 0
	ret

// x5 is the row
// x6 is the col
.macro test_square
	// invalid positions, fall outside the field
	cmp x5, xzr
	blt not_square
	cmp x5, x2
	bge not_square
	cmp x6, xzr
	blt not_square
	cmp x6, x2
	bge not_square
	// valid position
	madd x5, x5, x2, x6 // get index back
	ldr x6, =map
	add x5, x5, x6
	ldrb w7, [x5]
	cmp x7, x8
	bne not_square
.endm

// x0 is the A index
// x1 is the B index
// x2 is the total size (n)
check_square:
	// dx = (B-A)%n
	// dy = (B-A)/n
	sub x9, x1, x0 // B - A
	udiv x10, x9, x2 // (B-A) / n
	// msub a, b, c = c - a*b
	udiv x3, x0, x2 // A / n
	msub x3, x2, x3, x0 // A % n alias (A-(A/N)*N)
	udiv x4, x1, x2 // B / n
	msub x4, x2, x4, x1 // B % n
	sub x11, x4, x3

	// Don't consider the case where B is above or to the left
	cmp x10, xzr
	blt not_square
	cmp x11, xzr
	// Don't consider case where A is directly above B to avoid re-counting
	ble not_square
	mov x8, '#'
	// To check the other two vertices, get their r and c
	// dx -> dy
	// dy * (-1) -> dx
	// This is not computed correctly
	udiv x12, x0, x2 // A / n -> row
	// msub a, b, c = c - a*b
	msub x13, x2, x12, x0 // A % n -> col
	add x5, x12, x11 // x11 is the dx, this becomes dy
	sub x6, x13, x10 // x10 is the dy, its negative becomes dx
	test_square

	udiv x12, x1, x2 // B / n -> row
	// msub a, b, c = c - a*b
	msub x13, x2, x12, x1 // B % n -> col
	add x5, x12, x11 // x11 is the dx, this becomes dy
	sub x6, x13, x10 // x10 is the dy, its negative becomes dx
	test_square

	mov x0, 1
	ret

not_square:
	mov x0, 0
	ret


.end
