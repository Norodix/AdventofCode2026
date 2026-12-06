.bss

// allocate space for 2000 lights
// each light can have up to 4 neighbors
// 0 is an invalid id
// ids are stored in 4 bytes
lights:
.space 8000
lights_end:

.data

printnum:
.asciz "%d\n"
printnum_tab:
.asciz "%d\t"

printlight:
.asciz "%d -> %d %d %d %d"

input_connections:
.asciz "7-8"
.asciz "6-9,8"
.asciz "1-4,6"
.asciz "5-7,6,2"
.asciz "9-2,4"
.asciz "3-1"
.asciz "8-3"
input_connections_end:

.text

// prints the light at address addr
.macro print_light addr
mov x0, \addr
ldr x1, =lights
sub x2, x0, x1
mov x1, 4
udiv x1, x2, x1
ldr w2, [x0]
ldr w3, [x0, 4]
ldr w4, [x0, 8]
ldr w5, [x0, 12]
ldr x0, =printlight
bl printf
.endm

.global main

// Add connection to light
// Find the first zero connection in x0 and overwrite it with x1
// Both x0 and x1 are id-s
add_conn:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!

	mov x20, x0
	mov x21, x1
	ldr x0, =printnum_tab
	mov x1, x20
	bl printf
	ldr x0, =printnum
	mov x1, x21
	bl printf

	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
ret

// Disconnect light
// Find the connection x1 in x0 and replace it with 0
// Both x0 and x1 are id-s
remove_conn:
ret

main:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	sub sp, sp, 16

	ldr x20, =lights
	ldr x21, =input_connections

	// get the connection source
	mov x0, x21
parse_next_line:
	mov x1, sp // write the next char after the conversion to the stack
	mov x2, 10
	bl strtol
	mov x22, x0 // id of light
parse_next_connection:
	// parse the connected lights
	ldr x0, [sp] // pointer to next char
	ldrb w1, [x0]
	cbz w1, next_line // end of this line, go to next line
	add x0, x0, 1 // advance to next number from the comma
	// otherwise get the number printed here
	mov x1, sp // write the next char after the conversion to the stack
	mov x2, 10
	bl strtol
	mov x23, x0
	// add connected lines to each other
	mov x0, x22
	mov x1, x23
	bl add_conn
	mov x1, x22
	mov x0, x23
	bl add_conn
	b parse_next_connection
next_line:
	// x0 points to the end of the previous line
	add x0, x0, 1
	ldr x1, =input_connections_end
	cmp x0, x1
	bne parse_next_line
// finished parsing

99:
	add sp, sp, 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end
