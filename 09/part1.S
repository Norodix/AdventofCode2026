.data

mainboard:

//.ascii ".........."
//side_len=.-mainboard
//.ascii ".|.F..|..."
//.ascii "..|....-.."
//.ascii "...L.F-..J"
//.ascii "L...#...-."
//.ascii ".....-...|"
//.ascii "..7#L..|.."
//.ascii "|........."
//.ascii "..||..-.-."
//.ascii ".........."

#include "input"
mainboard_end:
mainboard_len=.-mainboard
.word 0

print_times:
.space 256

possible_chars:
.asciz "F-7L|J"

printnum:
.asciz "%lu\n"

.text

.global main

// test if w0 connects down
// returns 0 if definitely not, 1 otherwise
// 1 means maybe
blocks_down:
	stp x20, x30, [sp, -16]!
	cmp w0, 'J'
	beq 2f
	cmp w0, 'L'
	beq 2f
	cmp w0, '-'
	beq 2f
	cmp w0, '#'
	beq 2f
1:
	mov x0, 0
	b 99f
2:
	mov x0, 1
99:
	ldp x20, x30, [sp], 16
	ret

connects_down:
	stp x20, x30, [sp, -16]!
	cmp x0, '.'
	beq 2f
	bl blocks_down
	cbnz x0, 2f
	mov x0, 1
	ldp x20, x30, [sp], 16
	ret
2:
	mov x0, 0
	ldp x20, x30, [sp], 16
	ret

blocks_up:
	stp x20, x30, [sp, -16]!
	cmp w0, 'F'
	beq 2f
	cmp w0, '7'
	beq 2f
	cmp w0, '-'
	beq 2f
	cmp w0, '#'
	beq 2f
1:
	mov x0, 0
	b 99f
2:
	mov x0, 1
99:
	ldp x20, x30, [sp], 16
	ret

connects_up:
	stp x20, x30, [sp, -16]!
	cmp x0, '.'
	beq 2f
	bl blocks_up
	cbnz x0, 2f
	mov x0, 1
	ldp x20, x30, [sp], 16
	ret
2:
	mov x0, 0
	ldp x20, x30, [sp], 16
	ret

blocks_left:
	stp x20, x30, [sp, -16]!
	cmp w0, 'F'
	beq 2f
	cmp w0, 'L'
	beq 2f
	cmp w0, '|'
	beq 2f
	cmp w0, '#'
	beq 2f
1:
	mov x0, 0
	b 99f
2:
	mov x0, 1
99:
	ldp x20, x30, [sp], 16
	ret

connects_left:
	stp x20, x30, [sp, -16]!
	cmp x0, '.'
	beq 2f
	bl blocks_left
	cbnz x0, 2f
	mov x0, 1
	ldp x20, x30, [sp], 16
	ret
2:
	mov x0, 0
	ldp x20, x30, [sp], 16
	ret

blocks_right:
	stp x20, x30, [sp, -16]!
	cmp w0, '7'
	beq 2f
	cmp w0, 'J'
	beq 2f
	cmp w0, '|'
	beq 2f
	cmp w0, '#'
	beq 2f
1:
	mov x0, 0
	b 99f
2:
	mov x0, 1
99:
	ldp x20, x30, [sp], 16
	ret

connects_right:
	stp x20, x30, [sp, -16]!
	cmp x0, '.'
	beq 2f
	bl blocks_right
	cbnz x0, 2f
	mov x0, 1
	ldp x20, x30, [sp], 16
	ret
2:
	mov x0, 0
	ldp x20, x30, [sp], 16
	ret

deduce_pos:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!
	stp x27, x28, [sp, -16]!

	pos_index .req x20
	mov pos_index, x0
	ldr x9, =mainboard
	ldrb w0, [x9, pos_index]
	add x9, x9, pos_index
	cmp w0, '.'
	bne no_deduction // if this is not unknown, just skip it

	row .req x21
	col .req x22

	mov x1, side_len
	udiv row, pos_index, x1
	// msub a, b, c = c - a*b
	msub col, row, x1, pos_index

	sub x1, x1, 1 // limit

	north .req w23
	east  .req w24
	south .req w25
	west  .req w26

	cmp row, 0
	bne 1f
	mov north, '#'
	b 2f
1:
	sub x0, x9, side_len
	ldrb north, [x0]
2:

	cmp col, x1
	bne 1f
	mov east, '#'
	b 2f
1:
	add x0, x9, 1
	ldrb east, [x0]
2:

	cmp row, x1
	bne 1f
	mov south, '#'
	b 2f
1:
	add x0, x9, side_len
	ldrb south, [x0]
2:

	cmp col, 0
	bne 1f
	mov west, '#'
	b 2f
1:
	sub x0, x9, 1
	ldrb west, [x0]
2:
	
	// what fits here so far
	mov w27, 0
	ldr x28, =possible_chars

	// for every character that could go here
20:
	// test east
	ldrb w0, [x28]
	bl connects_right
	mov w1, w0
	mov w0, east
	bl blocks_left
	and w0, w0, w1
	cbnz w0, 50f
	ldrb w0, [x28]
	bl blocks_right
	mov w1, w0
	mov w0, east
	bl connects_left
	and w0, w0, w1
	cbnz w0, 50f

	// test west
	ldrb w0, [x28]
	bl connects_left
	mov w1, w0
	mov w0, west
	bl blocks_right
	and w0, w0, w1
	cbnz w0, 50f
	ldrb w0, [x28]
	bl blocks_left
	mov w1, w0
	mov w0, west
	bl connects_right
	and w0, w0, w1
	cbnz w0, 50f

	// test north
	ldrb w0, [x28]
	bl connects_up
	mov w1, w0
	mov w0, north
	bl blocks_down
	and w0, w0, w1
	cbnz w0, 50f
	ldrb w0, [x28]
	bl blocks_up
	mov w1, w0
	mov w0, north
	bl connects_down
	and w0, w0, w1
	cbnz w0, 50f

	// test south
	ldrb w0, [x28]
	bl connects_down
	mov w1, w0
	mov w0, south
	bl blocks_up
	and w0, w0, w1
	cbnz w0, 50f
	ldrb w0, [x28]
	bl blocks_down
	mov w1, w0
	mov w0, south
	bl connects_up
	and w0, w0, w1
	cbnz w0, 50f

	// if we get to this point there is no contradiction
	cbnz w27, multiple_fits
	// otherwise just save this as the candidate
	ldrb w27, [x28]
50:
	add x28, x28, 1
	ldrb w0, [x28]
	cbnz w0, 20b
	b single_or_none_fit

no_deduction:
multiple_fits:
	mov x0, 0
	b 99f

single_or_none_fit:
	mov w0, w27
	
99:
	ldp x27, x28, [sp], 16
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
	subs x20, x20, side_len
	cmp x20, 0
	csel x20, xzr, x20, lt

	mov x20, 0
	b 1b // start from the beggining
2:
	add x20, x20, 1
	mov x15, mainboard_len
	cmp x20, x15
	bne 1b

	mov x0, '\n'
	bl putchar
	bl print_mainboard

	ldr x0, =print_times
	mov x1, 2
	strb w1, [x0, '|']
	mov x1, 3
	strb w1, [x0, '-']
	mov x1, 5
	strb w1, [x0, 'F']
	mov x1, 7
	strb w1, [x0, '7']
	mov x1, 11
	strb w1, [x0, 'L']
	mov x1, 13
	strb w1, [x0, 'J']

	.unreq col
	.unreq row
	row .req x22
	col .req x23
	acc .req x24
	mov acc, 0

	mov row, 0
10:
	mov col, 0
20:
		// index
		mov x6, side_len
		madd x3, row, x6, col
		ldrb w0, [x21, x3]
		ldr x2, =print_times
		ldrb w1, [x2, x0]
		mov x5, 1000
		madd x0, col, x5, row // col * 1000 + row
		add x0, x0, 1
		madd acc, x0, x1, acc // acc += w1*factor

	add col, col, 1
	cmp col, side_len
	bne 20b

	add row, row, 1
	cmp row, side_len
	bne 10b

	mov x1, acc
	ldr x0, =printnum
	bl printf


	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end
