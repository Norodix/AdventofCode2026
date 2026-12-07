// The grid is 41x41
// We can either try to reconstruct the whole grid and then afterwards transform it so it fits
// Or we can do a 3 circle cross section method but the circles are manhattan circles
// To do that we need a bfs to find the distance (radii of the circles) and then iterate over the 
// edges of one of the circles and find a coordinate pair that matches all 3 distances

next_nodes_size=0x4000 // at least 1681*8bytes ~= 13K

.bss

// allocate space for 2050 lights
// each light can have up to 4 neighbors (16 bytes)
// 0 is an invalid id
// ids are stored in 4 bytes
lights:
.space 32800
lights_end:

.data

printnum:
.asciz "%d\n"
printnum_tab:
.asciz "%d\t"
print_conn_dot:
.asciz "%d -- %d;\n"

printlight:
.asciz "%d -> %d %d %d %d\n"

//input_connections:
.asciz "7-8"
.asciz "6-9,8"
.asciz "1-4,6"
.asciz "5-7,6,2"
.asciz "9-2,4"
.asciz "3-1"
.asciz "8-3"
//input_connections_end:

input_connections:
#include "input"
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

// prints the light at address addr
.macro print_light_id id
mov x1, \id
ldr x2, =lights
mov x3, 16
madd x0, x1, x3, x2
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

//	mov x1, x20
//	mov x2, x21
//	ldr x0, =print_conn_dot
//	bl printf
	
	ldr x0, =lights
	mov x1, 16
	madd x22, x20, x1, x0 // pointer to light

	mov x1, 4
1:
	ldr w0, [x22]
	cbz w0, 2f
	add x22, x22, x1
	b 1b
2:
	str w21, [x22]

	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
ret

// x0 is the number to search for
// x1 is the base pointer of the null-terminated array (4 byte elements + 4 byte padding)
is_in_array:
1:
	ldr w2, [x1]
	cmp w2, w0
	beq 3f
	cbz w2, 2f
	add x1, x1, 8
	b 1b
2: // not in array
	mov x0, 0
	ret
3: // in array
	mov x0, 1
	ret


// Get the distance between x0 and x1 (starting from x0)
// x0 and x1 are light ids
// x22 is used for visited nodes
// x23 is the top of the next nodes list (read pointer)
// x24 is the bottom of the next nodes list (write pointer)
get_distance_bfs:
	stp x20, x30, [sp, -16]!
	stp x21, x22, [sp, -16]!
	stp x23, x24, [sp, -16]!
	stp x25, x26, [sp, -16]!
	mov x20, x0
	mov x21, x1
	// Allocate space for ids to be visited and the associated distances
	sub sp, sp, next_nodes_size
	mov x23, sp
	mov x24, sp
	// clear the stack
	mov x0, sp
	mov x1, 0
	mov x2, next_nodes_size
	bl memset
	// push x0 to the next id array with distance 0
	stp w20, wzr, [x24], 8 // post increment

1:
	// take the next id from the array
	ldp w25, w26, [x23], 8
	// if this is the target id, return its distance
	cmp w25, w21
	beq 99f
	// else loop through its neighbors

	ldr x2, =lights
	mov x3, 16
	madd x4, x25, x3, x2 // pointer to light
	add x5, x4, x3 // pointer to next light
10:
		//   check if neighboris 0, if so move on to the next neighbor
		ldr w6, [x4]
		cbz w6, 20f // zero neighbor, dont care
		//   check if neighbor is in the visited array
		mov w0, w6
		mov x1, sp
		bl is_in_array
		cbnz x0, 20f // already visited, move on
		//   if not, add it to to the next array with this distance+1
		add w7, w26, 1
		stp w6, w7, [x24], 8 // post increment
20:
		add x4, x4, 4
		cmp x5, x4
		beq 30f
		b 10b
30:
	b 1b // do this until the target (x21 is found)

99:
	mov w0, w26
	add sp, sp, next_nodes_size
	ldp x25, x26, [sp], 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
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
	
	mov x0, 1
	mov x1, 2026
	bl get_distance_bfs
	mov x21, x0
	mov x0, 2
	mov x1, 2026
	bl get_distance_bfs
	mov x22, x0
	mov x0, 3
	mov x1, 2026
	bl get_distance_bfs
	mov x23, x0

	mov x1, x21
	ldr x0, =printnum
	bl printf
	mov x1, x22
	ldr x0, =printnum
	bl printf
	mov x1, x23
	ldr x0, =printnum
	bl printf

10:

99:
	add sp, sp, 16
	ldp x23, x24, [sp], 16
	ldp x21, x22, [sp], 16
	ldp x20, x30, [sp], 16
	mov x0, 0
	ret

.end
