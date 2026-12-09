.data

mainboard:
.ascii ".........."
side_len=.-mainboard
.ascii ".|.F..|..."
.ascii "..|....-.."
.ascii "...L.F-..J"
.ascii "L...#...-."
.ascii ".....-...|"
.ascii "..7#L..|.."
.ascii "|........."
.ascii "..||..-.-."
.ascii ".........."
mainboard_end:
mainboard_len=.-mainboard
.word 0

char_map:
// Obstruction to deduction map
// NESW
// -
.byte 0
// W
.byte 0
// S
.byte 0
// SW
.byte 'L'
// E
.byte 0
// E W
.byte '|'
// ES
.byte 'J'
// ESW
.byte 0
// N
.byte 0
// N  W
.byte 'F'
// N S
.byte '-'
// N SW
.byte 0
// NE
.byte '7'
// NE W
.byte 0
// NES
.byte 0
// NESW
.byte 0


.text

.global main


deduce_pos:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!

	pos_index .req x20
	mov pos_index, x0
	ldr x21, =mainboard
	ldrb w0, [x21, pos_index]
	cmp w0, '.'
	bne no_deduction // if this is not unknown, just skip it

	row .req x22
	col .req x23

	mov x1, side_len
	udiv row, pos_index, x1
	// msub a, b, c = c - a*b
	msub col, row, x1, pos_index

	// check 4 neighbors
	// collect obstructions in the lower 4 bits of x2
	mov x2, 0
	cbz row, north_obstructed
	sub x0, row, 1
	madd x0, x0, x1, col
	ldrb w0, [x21, x0]
	cmp w0, '#'
	beq north_obstructed
	cmp w0, '-'
	beq north_obstructed
	cmp w0, 'L'
	beq north_obstructed
	cmp w0, 'J'
	beq north_obstructed
	b 1f
north_obstructed:
	orr x2, x2, 1
1:

	lsl x2, x2, 1
	sub x0, x1, 1
	cmp col, x0
	beq east_obstructed
	add x0, col, 1
	madd x0, row, x1, x0
	ldrb w0, [x21, x0]
	cmp w0, '#'
	beq east_obstructed
	cmp w0, '|'
	beq east_obstructed
	cmp w0, 'L'
	beq east_obstructed
	cmp w0, 'F'
	beq east_obstructed
	b 1f
east_obstructed:
	orr x2, x2, 1
1:

	lsl x2, x2, 1
	sub x0, x1, 1
	cmp row, x0
	beq south_obstructed
	add x0, row, 1
	madd x0, x0, x1, col
	ldrb w0, [x21, x0]
	cmp w0, '#'
	beq south_obstructed
	cmp w0, '-'
	beq south_obstructed
	cmp w0, 'F'
	beq south_obstructed
	cmp w0, '7'
	beq south_obstructed
	b 1f
south_obstructed:
	orr x2, x2, 1
1:

	lsl x2, x2, 1
	cbz col, west_obstructed
	sub x0, col, 1
	madd x0, row, x1, x0
	ldrb w0, [x21, x0]
	cmp w0, '#'
	beq west_obstructed
	cmp w0, '|'
	beq west_obstructed
	cmp w0, '7'
	beq west_obstructed
	cmp w0, 'J'
	beq west_obstructed
	b 1f
west_obstructed:
	orr x2, x2, 1
1:
	
	// get the deduced char from the char map based on obstructions
	ldr x0, =char_map
	ldrb w0, [x0, x2]
	b 99f

no_deduction:
	mov x0, 0
99:
	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
ret

print_mainboard:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!

	ldr x20, =mainboard
	mov x21, 0
1:
	mov x22, 0
2:
		mov x1, side_len
		madd x0, x21, x1, x22
		ldrb w0, [x20, x0]
		bl putchar
		add x22, x22, 1
		cmp x22, side_len
		bne 2b
		
	mov x0, '\n'
	bl putchar
	add x21, x21, 1
	cmp x21, side_len
	bne 1b

	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret


main:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!

	bl print_mainboard
	mov x20, 0
	ldr x21, =mainboard
1:
	mov x0, x20
	bl deduce_pos
	cbz x0, 2f
	// a char has been found
	strb w0, [x21, x20] // save it
	mov x20, 0
	b 1b // start from the beggining
2:
	add x20, x20, 1
	cmp x20, mainboard_len
	bne 1b

	mov x0, '\n'
	bl putchar
	bl print_mainboard

	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end
