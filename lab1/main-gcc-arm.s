	.arch armv8-a
	.file	"main.c"
	.text
	.global	THE_ANSWER
	.section	.rodata
	.align	2
	.type	THE_ANSWER, %object
	.size	THE_ANSWER, 4
THE_ANSWER:
	.word	42
	.global	global_var
	.data
	.align	2
	.type	global_var, %object
	.size	global_var, 4
global_var:
	.word	7
	.text
	.align	2
	.global	compute_sum
	.type	compute_sum, %function
compute_sum:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	str	x0, [sp, 24]
	str	w1, [sp, 20]
	str	xzr, [sp, 40]
	str	wzr, [sp, 36]
	b	.L2
.L3:
	ldrsw	x0, [sp, 36]
	lsl	x0, x0, 3
	ldr	x1, [sp, 24]
	add	x0, x1, x0
	ldr	d0, [x0]
	fabs	d0, d0
	bl	sqrt
	fmov	d2, d0
	ldrsw	x0, [sp, 36]
	lsl	x0, x0, 3
	ldr	x1, [sp, 24]
	add	x0, x1, x0
	ldr	d1, [x0]
	ldrsw	x0, [sp, 36]
	lsl	x0, x0, 3
	ldr	x1, [sp, 24]
	add	x0, x1, x0
	ldr	d0, [x0]
	fmul	d0, d1, d0
	fadd	d0, d2, d0
	ldr	d1, [sp, 40]
	fadd	d0, d1, d0
	str	d0, [sp, 40]
	ldr	w0, [sp, 36]
	add	w0, w0, 1
	str	w0, [sp, 36]
.L2:
	ldr	w1, [sp, 36]
	ldr	w0, [sp, 20]
	cmp	w1, w0
	blt	.L3
	ldr	d0, [sp, 40]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE1:
	.size	compute_sum, .-compute_sum
	.section	.rodata
	.align	3
.LC0:
	.string	"Total: %.2f\n"
	.align	3
.LC1:
	.string	"Result: %d\n"
	.text
	.align	2
	.global	main
	.type	main, %function
main:
.LFB2:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x29, sp
	str	wzr, [sp, 16]
	b	.L6
.L7:
	ldr	w0, [sp, 16]
	scvtf	d0, w0
	adrp	x0, data.0
	add	x0, x0, :lo12:data.0
	ldrsw	x1, [sp, 16]
	str	d0, [x0, x1, lsl 3]
	ldr	w0, [sp, 16]
	add	w0, w0, 1
	str	w0, [sp, 16]
.L6:
	ldr	w0, [sp, 16]
	cmp	w0, 99
	ble	.L7
	mov	w1, 100
	adrp	x0, data.0
	add	x0, x0, :lo12:data.0
	bl	compute_sum
	str	d0, [sp, 24]
	ldr	d0, [sp, 24]
	adrp	x0, .LC0
	add	x0, x0, :lo12:.LC0
	bl	printf
	adrp	x0, global_var
	add	x0, x0, :lo12:global_var
	ldr	w0, [x0]
	ldr	d0, [sp, 24]
	fcvtzs	w1, d0
	bl	add
	mov	w1, w0
	mov	w0, 42
	add	w0, w1, w0
	str	w0, [sp, 20]
	ldr	w1, [sp, 20]
	adrp	x0, .LC1
	add	x0, x0, :lo12:.LC1
	bl	printf
	mov	w0, 0
	ldp	x29, x30, [sp], 32
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE2:
	.size	main, .-main
	.local	data.0
	.comm	data.0,800,8
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
