	.cpu arm7tdmi
	.fpu softvfp
	.eabi_attribute 20, 1
	.eabi_attribute 21, 1
	.eabi_attribute 23, 3
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 1
	.eabi_attribute 30, 6
	.eabi_attribute 34, 0
	.eabi_attribute 18, 4
	.file	"shooter.c"
	.comm	grid,2400,4
	.comm	next_grid,2400,4
	.comm	player,20,4
	.comm	game_state,4,4
	.comm	move_timer,4,4
	.text
	.align	2
	.global	main
	.type	main, %function
main:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #16
	mov	r3, #67108864
	str	r3, [fp, #-16]
	ldr	r3, [fp, #-16]
	ldr	r2, .L9
	strh	r2, [r3]	@ movhi
	bl	game_restart
	mov	r3, #0
	str	r3, [fp, #-8]
	mov	r3, #0
	strh	r3, [fp, #-10]	@ movhi
.L8:
	bl	vsync
	bl	read_keys
	mov	r3, r0
	strh	r3, [fp, #-18]	@ movhi
	ldrh	r3, [fp, #-10]
	mvn	r3, r3
	mov	r3, r3, asl #16
	mov	r2, r3, lsr #16
	ldrh	r3, [fp, #-18]
	and	r3, r3, r2
	mov	r3, r3, asl #16
	mov	r3, r3, lsr #16
	strh	r3, [fp, #-20]	@ movhi
	ldr	r3, .L9+4
	ldr	r3, [r3]
	cmp	r3, #0
	bne	.L2
	ldrh	r3, [fp, #-18]
	mov	r0, r3
	bl	player_update
	ldrh	r3, [fp, #-20]
	and	r3, r3, #1
	cmp	r3, #0
	beq	.L3
	bl	player_shoot
.L3:
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
	ldr	r3, [fp, #-8]
	cmp	r3, #29
	ble	.L4
	mov	r3, #0
	str	r3, [fp, #-8]
	bl	ca_step
	bl	walls_apply
	bl	draw_goal_zone
	bl	player_check_hit
	mov	r3, r0
	cmp	r3, #0
	beq	.L4
	ldr	r3, .L9+8
	mov	r2, #0
	str	r2, [r3, #16]
	ldr	r3, .L9+4
	mov	r2, #2
	str	r2, [r3]
	bl	show_dead_screen
.L4:
	bl	player_in_goal
	mov	r3, r0
	cmp	r3, #0
	beq	.L5
	ldr	r3, .L9+4
	mov	r2, #1
	str	r2, [r3]
	bl	show_goal_screen
.L5:
	ldr	r3, .L9+4
	ldr	r3, [r3]
	cmp	r3, #0
	bne	.L7
	bl	player_erase
	bl	player_draw
	b	.L7
.L2:
	ldrh	r3, [fp, #-20]
	and	r3, r3, #1
	cmp	r3, #0
	beq	.L7
	bl	game_restart
	mov	r3, #0
	str	r3, [fp, #-8]
.L7:
	ldrh	r3, [fp, #-18]	@ movhi
	strh	r3, [fp, #-10]	@ movhi
	b	.L8
.L10:
	.align	2
.L9:
	.word	3843
	.word	game_state
	.word	player
	.size	main, .-main
	.align	2
	.global	game_restart
	.type	game_restart, %function
game_restart:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	mov	r0, #15360
	bl	drawBack
	bl	ca_init
	bl	walls_apply
	bl	vsync
	bl	stage_load
	bl	ca_render_all
	bl	draw_goal_zone
	mov	r0, #30
	mov	r1, #35
	bl	player_init
	bl	player_draw
	ldr	r3, .L12
	mov	r2, #0
	str	r2, [r3]
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L13:
	.align	2
.L12:
	.word	game_state
	.size	game_restart, .-game_restart
	.align	2
	.global	draw_point
	.type	draw_point, %function
draw_point:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #28
	str	r0, [fp, #-16]
	str	r1, [fp, #-20]
	mov	r3, r2
	strh	r3, [fp, #-22]	@ movhi
	ldr	r3, [fp, #-16]
	cmp	r3, #0
	blt	.L15
	ldr	r3, [fp, #-16]
	cmp	r3, #239
	bgt	.L15
	ldr	r3, [fp, #-20]
	cmp	r3, #0
	blt	.L15
	ldr	r3, [fp, #-20]
	cmp	r3, #159
	ble	.L16
.L15:
	b	.L14
.L16:
	ldr	r2, [fp, #-20]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #4
	mov	r2, r3
	ldr	r3, [fp, #-16]
	add	r3, r2, r3
	add	r3, r3, #50331648
	mov	r3, r3, asl #1
	str	r3, [fp, #-8]
	ldr	r3, [fp, #-8]
	ldrh	r2, [fp, #-22]	@ movhi
	strh	r2, [r3]	@ movhi
.L14:
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
	.size	draw_point, .-draw_point
	.align	2
	.global	drawBack
	.type	drawBack, %function
drawBack:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #20
	mov	r3, r0
	strh	r3, [fp, #-14]	@ movhi
	mov	r3, #100663296
	str	r3, [fp, #-8]
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L19
.L20:
	ldr	r3, [fp, #-8]
	ldrh	r2, [fp, #-14]	@ movhi
	strh	r2, [r3]	@ movhi
	ldr	r3, [fp, #-8]
	add	r3, r3, #2
	str	r3, [fp, #-8]
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L19:
	ldr	r3, [fp, #-12]
	cmp	r3, #38400
	blt	.L20
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
	.size	drawBack, .-drawBack
	.align	2
	.global	fill_rect
	.type	fill_rect, %function
fill_rect:
	@ Function supports interworking.
	@ args = 4, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #24
	str	r0, [fp, #-16]
	str	r1, [fp, #-20]
	str	r2, [fp, #-24]
	str	r3, [fp, #-28]
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L22
.L25:
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L23
.L24:
	ldr	r2, [fp, #-16]
	ldr	r3, [fp, #-8]
	add	r1, r2, r3
	ldr	r2, [fp, #-20]
	ldr	r3, [fp, #-12]
	add	r2, r2, r3
	ldrh	r3, [fp, #4]
	mov	r0, r1
	mov	r1, r2
	mov	r2, r3
	bl	draw_point
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L23:
	ldr	r2, [fp, #-8]
	ldr	r3, [fp, #-24]
	cmp	r2, r3
	blt	.L24
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L22:
	ldr	r2, [fp, #-12]
	ldr	r3, [fp, #-28]
	cmp	r2, r3
	blt	.L25
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	fill_rect, .-fill_rect
	.align	2
	.global	vsync
	.type	vsync, %function
vsync:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	ldr	r3, .L29
	str	r3, [fp, #-8]
	mov	r0, r0	@ nop
.L27:
	ldr	r3, [fp, #-8]
	ldrh	r3, [r3]	@ movhi
	mov	r3, r3, asl #16
	mov	r3, r3, lsr #16
	cmp	r3, #159
	bhi	.L27
	mov	r0, r0	@ nop
.L28:
	ldr	r3, [fp, #-8]
	ldrh	r3, [r3]	@ movhi
	mov	r3, r3, asl #16
	mov	r3, r3, lsr #16
	cmp	r3, #159
	bls	.L28
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L30:
	.align	2
.L29:
	.word	67108870
	.size	vsync, .-vsync
	.align	2
	.global	read_keys
	.type	read_keys, %function
read_keys:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	ldr	r3, .L33
	str	r3, [fp, #-8]
	ldr	r3, [fp, #-8]
	ldrh	r3, [r3]	@ movhi
	mov	r3, r3, asl #16
	mov	r3, r3, lsr #16
	mvn	r3, r3
	mov	r3, r3, asl #16
	mov	r3, r3, lsr #16
	mov	r3, r3, asl #22
	mov	r3, r3, lsr #22
	mov	r3, r3, asl #16
	mov	r3, r3, lsr #16
	mov	r0, r3
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L34:
	.align	2
.L33:
	.word	67109168
	.size	read_keys, .-read_keys
	.align	2
	.global	state_to_color
	.type	state_to_color, %function
state_to_color:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	mov	r3, r0
	strb	r3, [fp, #-5]
	ldrb	r3, [fp, #-5]	@ zero_extendqisi2
	cmp	r3, #3
	bne	.L36
	ldr	r3, .L40
	b	.L37
.L36:
	ldrb	r3, [fp, #-5]	@ zero_extendqisi2
	cmp	r3, #2
	bne	.L38
	ldr	r3, .L40+4
	b	.L37
.L38:
	ldrb	r3, [fp, #-5]	@ zero_extendqisi2
	cmp	r3, #1
	bne	.L39
	mov	r3, #15
	b	.L37
.L39:
	mov	r3, #15360
.L37:
	mov	r0, r3
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L41:
	.align	2
.L40:
	.word	32767
	.word	511
	.size	state_to_color, .-state_to_color
	.align	2
	.global	draw_cell
	.type	draw_cell, %function
draw_cell:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 40
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #40
	str	r0, [fp, #-32]
	str	r1, [fp, #-36]
	mov	r3, r2
	strb	r3, [fp, #-37]
	ldrb	r3, [fp, #-37]	@ zero_extendqisi2
	mov	r0, r3
	bl	state_to_color
	mov	r3, r0
	strh	r3, [fp, #-14]	@ movhi
	ldr	r3, [fp, #-32]
	mov	r3, r3, asl #2
	str	r3, [fp, #-20]
	ldr	r3, [fp, #-36]
	mov	r3, r3, asl #2
	str	r3, [fp, #-24]
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L43
.L46:
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L44
.L45:
	ldr	r2, [fp, #-20]
	ldr	r3, [fp, #-8]
	add	r1, r2, r3
	ldr	r2, [fp, #-24]
	ldr	r3, [fp, #-12]
	add	r2, r2, r3
	ldrh	r3, [fp, #-14]
	mov	r0, r1
	mov	r1, r2
	mov	r2, r3
	bl	draw_point
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L44:
	ldr	r3, [fp, #-8]
	cmp	r3, #3
	ble	.L45
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L43:
	ldr	r3, [fp, #-12]
	cmp	r3, #3
	ble	.L46
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	draw_cell, .-draw_cell
	.align	2
	.global	draw_goal_zone
	.type	draw_goal_zone, %function
draw_goal_zone:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #24
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L48
.L56:
	mov	r3, #25
	str	r3, [fp, #-8]
	b	.L49
.L55:
	ldr	r0, [fp, #-8]
	ldr	r1, [fp, #-12]
	bl	ca_get
	mov	r3, r0
	cmp	r3, #3
	beq	.L50
	ldr	r3, [fp, #-8]
	mov	r3, r3, asl #2
	str	r3, [fp, #-24]
	ldr	r3, [fp, #-12]
	mov	r3, r3, asl #2
	str	r3, [fp, #-28]
	mov	r3, #0
	str	r3, [fp, #-20]
	b	.L51
.L54:
	mov	r3, #0
	str	r3, [fp, #-16]
	b	.L52
.L53:
	ldr	r2, [fp, #-24]
	ldr	r3, [fp, #-16]
	add	r1, r2, r3
	ldr	r2, [fp, #-28]
	ldr	r3, [fp, #-20]
	add	r3, r2, r3
	mov	r0, r1
	mov	r1, r3
	ldr	r2, .L57
	bl	draw_point
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	str	r3, [fp, #-16]
.L52:
	ldr	r3, [fp, #-16]
	cmp	r3, #3
	ble	.L53
	ldr	r3, [fp, #-20]
	add	r3, r3, #1
	str	r3, [fp, #-20]
.L51:
	ldr	r3, [fp, #-20]
	cmp	r3, #3
	ble	.L54
.L50:
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L49:
	ldr	r3, [fp, #-8]
	cmp	r3, #34
	ble	.L55
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L48:
	ldr	r3, [fp, #-12]
	cmp	r3, #4
	ble	.L56
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L58:
	.align	2
.L57:
	.word	29568
	.size	draw_goal_zone, .-draw_goal_zone
	.align	2
	.global	player_in_goal
	.type	player_in_goal, %function
player_in_goal:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {r4, fp, lr}
	add	fp, sp, #8
	sub	sp, sp, #20
	ldr	r3, .L66
	ldr	r3, [r3, #16]
	cmp	r3, #0
	bne	.L60
	mov	r3, #0
	b	.L61
.L60:
	mov	r3, #0
	str	r3, [fp, #-16]
	b	.L62
.L65:
	ldr	r3, .L66
	ldr	r4, [r3]
	ldr	r0, [fp, #-16]
	bl	arrow_dx
	mov	r3, r0
	add	r3, r4, r3
	str	r3, [fp, #-20]
	ldr	r3, .L66
	ldr	r4, [r3, #4]
	ldr	r0, [fp, #-16]
	bl	arrow_dy
	mov	r3, r0
	add	r3, r4, r3
	str	r3, [fp, #-24]
	ldr	r3, [fp, #-20]
	cmp	r3, #24
	ble	.L63
	ldr	r3, [fp, #-20]
	cmp	r3, #34
	bgt	.L63
	ldr	r3, [fp, #-24]
	cmp	r3, #0
	blt	.L63
	ldr	r3, [fp, #-24]
	cmp	r3, #4
	ble	.L64
.L63:
	mov	r3, #0
	b	.L61
.L64:
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	str	r3, [fp, #-16]
.L62:
	ldr	r3, [fp, #-16]
	cmp	r3, #4
	ble	.L65
	mov	r3, #1
.L61:
	mov	r0, r3
	sub	sp, fp, #8
	@ sp needed
	ldmfd	sp!, {r4, fp, lr}
	bx	lr
.L67:
	.align	2
.L66:
	.word	player
	.size	player_in_goal, .-player_in_goal
	.align	2
	.global	show_goal_screen
	.type	show_goal_screen, %function
show_goal_screen:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	mov	r0, #0
	bl	drawBack
	ldr	r3, .L69
	str	r3, [sp]
	mov	r0, #0
	mov	r1, #0
	mov	r2, #240
	mov	r3, #20
	bl	fill_rect
	ldr	r3, .L69
	str	r3, [sp]
	mov	r0, #0
	mov	r1, #140
	mov	r2, #240
	mov	r3, #20
	bl	fill_rect
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L70:
	.align	2
.L69:
	.word	5023
	.size	show_goal_screen, .-show_goal_screen
	.align	2
	.global	show_dead_screen
	.type	show_dead_screen, %function
show_dead_screen:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	mov	r0, #0
	bl	drawBack
	ldr	r3, .L72
	str	r3, [sp]
	mov	r0, #0
	mov	r1, #0
	mov	r2, #240
	mov	r3, #20
	bl	fill_rect
	ldr	r3, .L72
	str	r3, [sp]
	mov	r0, #0
	mov	r1, #140
	mov	r2, #240
	mov	r3, #20
	bl	fill_rect
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L73:
	.align	2
.L72:
	.word	4255
	.size	show_dead_screen, .-show_dead_screen
	.align	2
	.global	ca_init
	.type	ca_init, %function
ca_init:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L75
.L78:
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L76
.L77:
	ldr	r1, .L79
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	mov	r2, #0
	strb	r2, [r3]
	ldr	r1, .L79+4
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	mov	r2, #0
	strb	r2, [r3]
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L76:
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	ble	.L77
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L75:
	ldr	r3, [fp, #-12]
	cmp	r3, #39
	ble	.L78
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L80:
	.align	2
.L79:
	.word	grid
	.word	next_grid
	.size	ca_init, .-ca_init
	.align	2
	.global	ca_get
	.type	ca_get, %function
ca_get:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	str	r0, [fp, #-8]
	str	r1, [fp, #-12]
	ldr	r3, [fp, #-8]
	cmp	r3, #0
	blt	.L82
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	bgt	.L82
	ldr	r3, [fp, #-12]
	cmp	r3, #0
	blt	.L82
	ldr	r3, [fp, #-12]
	cmp	r3, #39
	ble	.L83
.L82:
	mov	r3, #0
	b	.L84
.L83:
	ldr	r1, .L85
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r3, [r3]
	and	r3, r3, #255
.L84:
	mov	r0, r3
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L86:
	.align	2
.L85:
	.word	grid
	.size	ca_get, .-ca_get
	.align	2
	.global	ca_set
	.type	ca_set, %function
ca_set:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #20
	str	r0, [fp, #-8]
	str	r1, [fp, #-12]
	mov	r3, r2
	strb	r3, [fp, #-13]
	ldr	r3, [fp, #-8]
	cmp	r3, #0
	blt	.L88
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	bgt	.L88
	ldr	r3, [fp, #-12]
	cmp	r3, #0
	blt	.L88
	ldr	r3, [fp, #-12]
	cmp	r3, #39
	ble	.L89
.L88:
	b	.L87
.L89:
	ldr	r1, .L91
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r2, [fp, #-13]
	strb	r2, [r3]
.L87:
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L92:
	.align	2
.L91:
	.word	grid
	.size	ca_set, .-ca_set
	.align	2
	.global	ca_count_alive
	.type	ca_count_alive, %function
ca_count_alive:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #24
	str	r0, [fp, #-24]
	str	r1, [fp, #-28]
	mov	r3, #0
	str	r3, [fp, #-8]
	mvn	r3, #0
	str	r3, [fp, #-16]
	b	.L94
.L99:
	mvn	r3, #0
	str	r3, [fp, #-12]
	b	.L95
.L98:
	ldr	r3, [fp, #-12]
	cmp	r3, #0
	bne	.L96
	ldr	r3, [fp, #-16]
	cmp	r3, #0
	bne	.L96
	b	.L97
.L96:
	ldr	r2, [fp, #-24]
	ldr	r3, [fp, #-12]
	add	r1, r2, r3
	ldr	r2, [fp, #-28]
	ldr	r3, [fp, #-16]
	add	r3, r2, r3
	mov	r0, r1
	mov	r1, r3
	bl	ca_get
	mov	r3, r0
	cmp	r3, #3
	bne	.L97
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L97:
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L95:
	ldr	r3, [fp, #-12]
	cmp	r3, #1
	ble	.L98
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	str	r3, [fp, #-16]
.L94:
	ldr	r3, [fp, #-16]
	cmp	r3, #1
	ble	.L99
	ldr	r3, [fp, #-8]
	mov	r0, r3
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	ca_count_alive, .-ca_count_alive
	.align	2
	.global	ca_step
	.type	ca_step, %function
ca_step:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #24
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L102
.L113:
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L103
.L112:
	ldr	r0, [fp, #-8]
	ldr	r1, [fp, #-12]
	bl	ca_count_alive
	str	r0, [fp, #-20]
	ldr	r1, .L119
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r3, [r3]
	strb	r3, [fp, #-21]
	ldrb	r3, [fp, #-21]	@ zero_extendqisi2
	cmp	r3, #0
	bne	.L104
	ldr	r3, [fp, #-20]
	cmp	r3, #2
	bne	.L105
	mov	r3, #3
	b	.L106
.L105:
	mov	r3, #0
.L106:
	strb	r3, [fp, #-13]
	b	.L107
.L104:
	ldrb	r3, [fp, #-21]	@ zero_extendqisi2
	cmp	r3, #3
	bne	.L108
	ldr	r3, [fp, #-20]
	cmp	r3, #3
	beq	.L109
	ldr	r3, [fp, #-20]
	cmp	r3, #4
	beq	.L109
	ldr	r3, [fp, #-20]
	cmp	r3, #5
	bne	.L110
.L109:
	mov	r3, #3
	b	.L111
.L110:
	mov	r3, #2
.L111:
	strb	r3, [fp, #-13]
	b	.L107
.L108:
	ldrb	r3, [fp, #-21]
	sub	r3, r3, #1
	strb	r3, [fp, #-13]
.L107:
	ldr	r1, .L119+4
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r2, [fp, #-13]
	strb	r2, [r3]
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L103:
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	ble	.L112
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L102:
	ldr	r3, [fp, #-12]
	cmp	r3, #39
	ble	.L113
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L114
.L118:
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L115
.L117:
	ldr	r1, .L119+4
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r3, [r3]
	and	r1, r3, #255
	ldr	r0, .L119
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r0, r3
	ldrb	r3, [r3]
	and	r3, r3, #255
	cmp	r1, r3
	beq	.L116
	ldr	r1, .L119+4
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r3, [r3]
	and	r3, r3, #255
	ldr	r0, [fp, #-8]
	ldr	r1, [fp, #-12]
	mov	r2, r3
	bl	draw_cell
.L116:
	ldr	r1, .L119+4
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r3, [r3]
	and	r0, r3, #255
	ldr	r1, .L119
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	mov	r2, r0
	strb	r2, [r3]
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L115:
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	ble	.L117
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L114:
	ldr	r3, [fp, #-12]
	cmp	r3, #39
	ble	.L118
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L120:
	.align	2
.L119:
	.word	grid
	.word	next_grid
	.size	ca_step, .-ca_step
	.align	2
	.global	ca_render_all
	.type	ca_render_all, %function
ca_render_all:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	mov	r3, #0
	str	r3, [fp, #-12]
	b	.L122
.L125:
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L123
.L124:
	ldr	r1, .L126
	ldr	r2, [fp, #-12]
	mov	r3, r2
	mov	r3, r3, asl #4
	rsb	r3, r2, r3
	mov	r3, r3, asl #2
	ldr	r2, [fp, #-8]
	add	r3, r3, r2
	add	r3, r1, r3
	ldrb	r3, [r3]
	and	r3, r3, #255
	ldr	r0, [fp, #-8]
	ldr	r1, [fp, #-12]
	mov	r2, r3
	bl	draw_cell
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L123:
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	ble	.L124
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	str	r3, [fp, #-12]
.L122:
	ldr	r3, [fp, #-12]
	cmp	r3, #39
	ble	.L125
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L127:
	.align	2
.L126:
	.word	grid
	.size	ca_render_all, .-ca_render_all
	.align	2
	.global	arrow_dx
	.type	arrow_dx, %function
arrow_dx:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	str	r0, [fp, #-8]
	ldr	r3, [fp, #-8]
	cmp	r3, #1
	bne	.L129
	mvn	r3, #0
	b	.L130
.L129:
	ldr	r3, [fp, #-8]
	cmp	r3, #3
	bne	.L131
	mov	r3, #1
	b	.L130
.L131:
	mov	r3, #0
.L130:
	mov	r0, r3
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
	.size	arrow_dx, .-arrow_dx
	.align	2
	.global	arrow_dy
	.type	arrow_dy, %function
arrow_dy:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	str	r0, [fp, #-8]
	ldr	r3, [fp, #-8]
	cmp	r3, #0
	bne	.L133
	mvn	r3, #0
	b	.L134
.L133:
	ldr	r3, [fp, #-8]
	cmp	r3, #4
	bne	.L135
	mov	r3, #1
	b	.L134
.L135:
	mov	r3, #0
.L134:
	mov	r0, r3
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
	.size	arrow_dy, .-arrow_dy
	.align	2
	.global	player_init
	.type	player_init, %function
player_init:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	str	r0, [fp, #-8]
	str	r1, [fp, #-12]
	ldr	r2, .L137
	ldr	r3, [fp, #-8]
	str	r3, [r2]
	ldr	r2, .L137
	ldr	r3, [fp, #-12]
	str	r3, [r2, #4]
	ldr	r2, .L137
	ldr	r3, [fp, #-8]
	str	r3, [r2, #8]
	ldr	r2, .L137
	ldr	r3, [fp, #-12]
	str	r3, [r2, #12]
	ldr	r3, .L137
	mov	r2, #1
	str	r2, [r3, #16]
	ldr	r3, .L137+4
	mov	r2, #0
	str	r2, [r3]
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L138:
	.align	2
.L137:
	.word	player
	.word	move_timer
	.size	player_init, .-player_init
	.align	2
	.global	player_erase
	.type	player_erase, %function
player_erase:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {r4, fp, lr}
	add	fp, sp, #8
	sub	sp, sp, #20
	mov	r3, #0
	str	r3, [fp, #-16]
	b	.L140
.L141:
	ldr	r3, .L142
	ldr	r4, [r3, #8]
	ldr	r0, [fp, #-16]
	bl	arrow_dx
	mov	r3, r0
	add	r3, r4, r3
	str	r3, [fp, #-20]
	ldr	r3, .L142
	ldr	r4, [r3, #12]
	ldr	r0, [fp, #-16]
	bl	arrow_dy
	mov	r3, r0
	add	r3, r4, r3
	str	r3, [fp, #-24]
	ldr	r0, [fp, #-20]
	ldr	r1, [fp, #-24]
	bl	ca_get
	mov	r3, r0
	ldr	r0, [fp, #-20]
	ldr	r1, [fp, #-24]
	mov	r2, r3
	bl	draw_cell
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	str	r3, [fp, #-16]
.L140:
	ldr	r3, [fp, #-16]
	cmp	r3, #4
	ble	.L141
	sub	sp, fp, #8
	@ sp needed
	ldmfd	sp!, {r4, fp, lr}
	bx	lr
.L143:
	.align	2
.L142:
	.word	player
	.size	player_erase, .-player_erase
	.align	2
	.global	player_update
	.type	player_update, %function
player_update:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	@ link register save eliminated.
	str	fp, [sp, #-4]!
	add	fp, sp, #0
	sub	sp, sp, #12
	mov	r3, r0
	strh	r3, [fp, #-6]	@ movhi
	ldr	r3, .L151
	ldr	r3, [r3, #16]
	cmp	r3, #0
	bne	.L145
	b	.L144
.L145:
	ldr	r3, .L151
	ldr	r3, [r3]
	ldr	r2, .L151
	str	r3, [r2, #8]
	ldr	r3, .L151
	ldr	r3, [r3, #4]
	ldr	r2, .L151
	str	r3, [r2, #12]
	ldr	r3, .L151+4
	ldr	r3, [r3]
	cmp	r3, #0
	ble	.L147
	ldr	r3, .L151+4
	ldr	r3, [r3]
	sub	r3, r3, #1
	ldr	r2, .L151+4
	str	r3, [r2]
	b	.L144
.L147:
	ldrh	r3, [fp, #-6]
	and	r3, r3, #240
	cmp	r3, #0
	beq	.L144
	ldr	r3, .L151+4
	mov	r2, #4
	str	r2, [r3]
	ldrh	r3, [fp, #-6]
	and	r3, r3, #32
	cmp	r3, #0
	beq	.L148
	ldr	r3, .L151
	ldr	r3, [r3]
	cmp	r3, #1
	ble	.L148
	ldr	r3, .L151
	ldr	r3, [r3]
	sub	r3, r3, #1
	ldr	r2, .L151
	str	r3, [r2]
.L148:
	ldrh	r3, [fp, #-6]
	and	r3, r3, #16
	cmp	r3, #0
	beq	.L149
	ldr	r3, .L151
	ldr	r3, [r3]
	cmp	r3, #57
	bgt	.L149
	ldr	r3, .L151
	ldr	r3, [r3]
	add	r3, r3, #1
	ldr	r2, .L151
	str	r3, [r2]
.L149:
	ldrh	r3, [fp, #-6]
	and	r3, r3, #64
	cmp	r3, #0
	beq	.L150
	ldr	r3, .L151
	ldr	r3, [r3, #4]
	cmp	r3, #0
	ble	.L150
	ldr	r3, .L151
	ldr	r3, [r3, #4]
	sub	r3, r3, #1
	ldr	r2, .L151
	str	r3, [r2, #4]
.L150:
	ldrh	r3, [fp, #-6]
	and	r3, r3, #128
	cmp	r3, #0
	beq	.L144
	ldr	r3, .L151
	ldr	r3, [r3, #4]
	cmp	r3, #37
	bgt	.L144
	ldr	r3, .L151
	ldr	r3, [r3, #4]
	add	r3, r3, #1
	ldr	r2, .L151
	str	r3, [r2, #4]
.L144:
	sub	sp, fp, #0
	@ sp needed
	ldr	fp, [sp], #4
	bx	lr
.L152:
	.align	2
.L151:
	.word	player
	.word	move_timer
	.size	player_update, .-player_update
	.align	2
	.global	player_draw
	.type	player_draw, %function
player_draw:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {r4, fp, lr}
	add	fp, sp, #8
	sub	sp, sp, #28
	ldr	r3, .L162
	ldr	r3, [r3, #16]
	cmp	r3, #0
	bne	.L154
	b	.L153
.L154:
	mov	r3, #0
	str	r3, [fp, #-16]
	b	.L156
.L161:
	ldr	r3, .L162
	ldr	r4, [r3]
	ldr	r0, [fp, #-16]
	bl	arrow_dx
	mov	r3, r0
	add	r3, r4, r3
	mov	r3, r3, asl #2
	str	r3, [fp, #-28]
	ldr	r3, .L162
	ldr	r4, [r3, #4]
	ldr	r0, [fp, #-16]
	bl	arrow_dy
	mov	r3, r0
	add	r3, r4, r3
	mov	r3, r3, asl #2
	str	r3, [fp, #-32]
	mov	r3, #0
	str	r3, [fp, #-24]
	b	.L157
.L160:
	mov	r3, #0
	str	r3, [fp, #-20]
	b	.L158
.L159:
	ldr	r2, [fp, #-28]
	ldr	r3, [fp, #-20]
	add	r1, r2, r3
	ldr	r2, [fp, #-32]
	ldr	r3, [fp, #-24]
	add	r3, r2, r3
	mov	r0, r1
	mov	r1, r3
	mov	r2, #992
	bl	draw_point
	ldr	r3, [fp, #-20]
	add	r3, r3, #1
	str	r3, [fp, #-20]
.L158:
	ldr	r3, [fp, #-20]
	cmp	r3, #3
	ble	.L159
	ldr	r3, [fp, #-24]
	add	r3, r3, #1
	str	r3, [fp, #-24]
.L157:
	ldr	r3, [fp, #-24]
	cmp	r3, #3
	ble	.L160
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	str	r3, [fp, #-16]
.L156:
	ldr	r3, [fp, #-16]
	cmp	r3, #4
	ble	.L161
.L153:
	sub	sp, fp, #8
	@ sp needed
	ldmfd	sp!, {r4, fp, lr}
	bx	lr
.L163:
	.align	2
.L162:
	.word	player
	.size	player_draw, .-player_draw
	.align	2
	.global	player_shoot
	.type	player_shoot, %function
player_shoot:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	ldr	r3, .L168
	ldr	r3, [r3, #16]
	cmp	r3, #0
	bne	.L165
	b	.L164
.L165:
	ldr	r3, .L168
	ldr	r3, [r3]
	str	r3, [fp, #-8]
	ldr	r3, .L168
	ldr	r3, [r3, #4]
	sub	r3, r3, #4
	str	r3, [fp, #-12]
	ldr	r3, [fp, #-12]
	cmp	r3, #0
	bgt	.L167
	b	.L164
.L167:
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	ldr	r0, [fp, #-8]
	mov	r1, r3
	mov	r2, #1
	bl	ca_set
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	ldr	r0, [fp, #-8]
	mov	r1, r3
	mov	r2, #1
	bl	draw_cell
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #1
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #1
	bl	draw_cell
	ldr	r0, [fp, #-8]
	ldr	r1, [fp, #-12]
	mov	r2, #2
	bl	ca_set
	ldr	r0, [fp, #-8]
	ldr	r1, [fp, #-12]
	mov	r2, #2
	bl	draw_cell
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	mov	r0, r3
	ldr	r1, [fp, #-12]
	mov	r2, #2
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	mov	r0, r3
	ldr	r1, [fp, #-12]
	mov	r2, #2
	bl	draw_cell
	ldr	r3, [fp, #-12]
	sub	r3, r3, #1
	ldr	r0, [fp, #-8]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-12]
	sub	r3, r3, #1
	ldr	r0, [fp, #-8]
	mov	r1, r3
	mov	r2, #3
	bl	draw_cell
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	sub	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	sub	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	draw_cell
.L164:
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
.L169:
	.align	2
.L168:
	.word	player
	.size	player_shoot, .-player_shoot
	.align	2
	.global	player_check_hit
	.type	player_check_hit, %function
player_check_hit:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {r4, r5, fp, lr}
	add	fp, sp, #12
	sub	sp, sp, #8
	mov	r3, #0
	str	r3, [fp, #-16]
	b	.L171
.L174:
	ldr	r3, .L175
	ldr	r4, [r3]
	ldr	r0, [fp, #-16]
	bl	arrow_dx
	mov	r3, r0
	add	r5, r4, r3
	ldr	r3, .L175
	ldr	r4, [r3, #4]
	ldr	r0, [fp, #-16]
	bl	arrow_dy
	mov	r3, r0
	add	r3, r4, r3
	mov	r0, r5
	mov	r1, r3
	bl	ca_get
	mov	r3, r0
	cmp	r3, #3
	bne	.L172
	mov	r3, #1
	b	.L173
.L172:
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	str	r3, [fp, #-16]
.L171:
	ldr	r3, [fp, #-16]
	cmp	r3, #4
	ble	.L174
	mov	r3, #0
.L173:
	mov	r0, r3
	sub	sp, fp, #12
	@ sp needed
	ldmfd	sp!, {r4, r5, fp, lr}
	bx	lr
.L176:
	.align	2
.L175:
	.word	player
	.size	player_check_hit, .-player_check_hit
	.align	2
	.global	place_triple_cross
	.type	place_triple_cross, %function
place_triple_cross:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #16
	str	r0, [fp, #-16]
	str	r1, [fp, #-20]
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L178
.L179:
	ldr	r2, [fp, #-16]
	ldr	r3, [fp, #-8]
	add	r2, r2, r3
	ldr	r3, [fp, #-20]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L178:
	ldr	r3, [fp, #-8]
	cmp	r3, #8
	ble	.L179
	ldr	r3, [fp, #-16]
	add	r3, r3, #1
	mov	r0, r3
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r3, r3, #4
	mov	r0, r3
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r3, r3, #7
	mov	r0, r3
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #1
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #4
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #7
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	place_triple_cross, .-place_triple_cross
	.align	2
	.global	place_triple_cross_v
	.type	place_triple_cross_v, %function
place_triple_cross_v:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #16
	str	r0, [fp, #-16]
	str	r1, [fp, #-20]
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L181
.L182:
	ldr	r3, [fp, #-16]
	add	r1, r3, #1
	ldr	r2, [fp, #-20]
	ldr	r3, [fp, #-8]
	add	r3, r2, r3
	mov	r0, r1
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L181:
	ldr	r3, [fp, #-8]
	cmp	r3, #8
	ble	.L182
	ldr	r3, [fp, #-20]
	add	r3, r3, #1
	ldr	r0, [fp, #-16]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #2
	ldr	r3, [fp, #-20]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-20]
	add	r3, r3, #4
	ldr	r0, [fp, #-16]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #2
	ldr	r3, [fp, #-20]
	add	r3, r3, #4
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-20]
	add	r3, r3, #7
	ldr	r0, [fp, #-16]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #2
	ldr	r3, [fp, #-20]
	add	r3, r3, #7
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	place_triple_cross_v, .-place_triple_cross_v
	.align	2
	.global	place_kotei2
	.type	place_kotei2, %function
place_kotei2:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #16
	str	r0, [fp, #-16]
	str	r1, [fp, #-20]
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L184
.L185:
	ldr	r2, [fp, #-16]
	ldr	r3, [fp, #-8]
	add	r2, r2, r3
	ldr	r3, [fp, #-20]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L184:
	ldr	r3, [fp, #-8]
	cmp	r3, #9
	ble	.L185
	ldr	r0, [fp, #-16]
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	ldr	r0, [fp, #-16]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r3, r3, #2
	mov	r0, r3
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #2
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r3, r3, #5
	mov	r0, r3
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #5
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r3, r3, #8
	mov	r0, r3
	ldr	r1, [fp, #-20]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-16]
	add	r2, r3, #8
	ldr	r3, [fp, #-20]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	place_kotei2, .-place_kotei2
	.align	2
	.global	place_kotei3
	.type	place_kotei3, %function
place_kotei3:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	str	r0, [fp, #-8]
	str	r1, [fp, #-12]
	ldr	r3, [fp, #-8]
	add	r3, r3, #2
	mov	r0, r3
	ldr	r1, [fp, #-12]
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #3
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-12]
	add	r3, r3, #2
	ldr	r0, [fp, #-8]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #3
	ldr	r3, [fp, #-12]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #4
	ldr	r3, [fp, #-12]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #3
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #3
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #3
	ldr	r3, [fp, #-12]
	add	r3, r3, #3
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #4
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	place_kotei3, .-place_kotei3
	.align	2
	.global	place_kotei5
	.type	place_kotei5, %function
place_kotei5:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	str	r0, [fp, #-8]
	str	r1, [fp, #-12]
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	mov	r0, r3
	ldr	r1, [fp, #-12]
	mov	r2, #2
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r3, r3, #2
	mov	r0, r3
	ldr	r1, [fp, #-12]
	mov	r2, #1
	bl	ca_set
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	ldr	r0, [fp, #-8]
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #3
	ldr	r3, [fp, #-12]
	add	r3, r3, #1
	mov	r0, r2
	mov	r1, r3
	mov	r2, #2
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #2
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #3
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #1
	ldr	r3, [fp, #-12]
	add	r3, r3, #4
	mov	r0, r2
	mov	r1, r3
	mov	r2, #3
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #2
	ldr	r3, [fp, #-12]
	add	r3, r3, #4
	mov	r0, r2
	mov	r1, r3
	mov	r2, #2
	bl	ca_set
	ldr	r3, [fp, #-8]
	add	r2, r3, #3
	ldr	r3, [fp, #-12]
	add	r3, r3, #4
	mov	r0, r2
	mov	r1, r3
	mov	r2, #1
	bl	ca_set
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	place_kotei5, .-place_kotei5
	.align	2
	.global	stage_load
	.type	stage_load, %function
stage_load:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	mov	r0, #1
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #10
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #19
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #28
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #37
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #46
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #50
	mov	r1, #8
	bl	place_triple_cross
	mov	r0, #14
	mov	r1, #11
	bl	place_kotei3
	mov	r0, #41
	mov	r1, #13
	bl	place_kotei3
	mov	r0, #20
	mov	r1, #21
	bl	place_kotei2
	mov	r0, #36
	mov	r1, #21
	bl	place_kotei2
	mov	r0, #5
	mov	r1, #24
	bl	place_triple_cross_v
	mov	r0, #15
	mov	r1, #17
	bl	place_triple_cross_v
	mov	r0, #24
	mov	r1, #29
	bl	place_kotei3
	mov	r0, #31
	mov	r1, #27
	bl	place_kotei3
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	stage_load, .-stage_load
	.align	2
	.global	walls_apply
	.type	walls_apply, %function
walls_apply:
	@ Function supports interworking.
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 1, uses_anonymous_args = 0
	stmfd	sp!, {fp, lr}
	add	fp, sp, #4
	sub	sp, sp, #8
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L190
.L191:
	ldr	r0, [fp, #-8]
	mov	r1, #39
	mov	r2, #3
	bl	ca_set
	ldr	r0, [fp, #-8]
	mov	r1, #39
	mov	r2, #3
	bl	draw_cell
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L190:
	ldr	r3, [fp, #-8]
	cmp	r3, #59
	ble	.L191
	mov	r3, #0
	str	r3, [fp, #-8]
	b	.L192
.L193:
	mov	r0, #0
	ldr	r1, [fp, #-8]
	mov	r2, #3
	bl	ca_set
	mov	r0, #0
	ldr	r1, [fp, #-8]
	mov	r2, #3
	bl	draw_cell
	mov	r0, #59
	ldr	r1, [fp, #-8]
	mov	r2, #3
	bl	ca_set
	mov	r0, #59
	ldr	r1, [fp, #-8]
	mov	r2, #3
	bl	draw_cell
	ldr	r3, [fp, #-8]
	add	r3, r3, #1
	str	r3, [fp, #-8]
.L192:
	ldr	r3, [fp, #-8]
	cmp	r3, #38
	ble	.L193
	sub	sp, fp, #4
	@ sp needed
	ldmfd	sp!, {fp, lr}
	bx	lr
	.size	walls_apply, .-walls_apply
	.ident	"GCC: (devkitARM release 44) 4.9.2"
