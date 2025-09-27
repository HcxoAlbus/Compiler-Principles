	.text
	.file	"validation_suite_opaque.ll"
	.globl	compute                         # -- Begin function compute
	.p2align	4, 0x90
	.type	compute,@function
compute:                                # @compute
	.cfi_startproc
# %bb.0:                                # %entry
                                        # kill: def $esi killed $esi def $rsi
                                        # kill: def $edi killed $edi def $rdi
	movl	%edi, %eax
	cltd
	idivl	%esi
	leal	(%rdi,%rsi), %ecx
                                        # kill: def $edi killed $edi killed $rdi
	imull	%esi, %edi
	addl	%ecx, %edi
	addl	%edi, %eax
	addl	%edx, %eax
	retq
.Lfunc_end0:
	.size	compute, .Lfunc_end0-compute
	.cfi_endproc
                                        # -- End function
	.globl	factorial                       # -- Begin function factorial
	.p2align	4, 0x90
	.type	factorial,@function
factorial:                              # @factorial
	.cfi_startproc
# %bb.0:                                # %entry
	cmpl	$1, %edi
	jg	.LBB1_2
# %bb.1:                                # %if.then
	movl	$1, %eax
	retq
.LBB1_2:                                # %if.else
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset %rbx, -16
	movl	%edi, %ebx
	leal	-1(%rbx), %edi
	callq	factorial@PLT
	imull	%ebx, %eax
	popq	%rbx
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end1:
	.size	factorial, .Lfunc_end1-factorial
	.cfi_endproc
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	4, 0x90
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:                                # %entry
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	$11111, %edi                    # imm = 0x2B67
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	callq	getint@PLT
	movl	%eax, 4(%rsp)
	callq	getint@PLT
	movl	%eax, 12(%rsp)
	movl	4(%rsp), %edi
	movl	%eax, %esi
	callq	compute@PLT
	movl	%eax, 20(%rsp)
	movl	%eax, %edi
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	movl	4(%rsp), %eax
	cmpl	12(%rsp), %eax
	jle	.LBB2_2
# %bb.1:                                # %if.true
	movl	$1, %edi
	jmp	.LBB2_3
.LBB2_2:                                # %if.false
	xorl	%edi, %edi
.LBB2_3:                                # %if.end
	callq	putint@PLT
	movl	$0, 8(%rsp)
	movl	$0, 16(%rsp)
	.p2align	4, 0x90
.LBB2_4:                                # %loop.header
                                        # =>This Inner Loop Header: Depth=1
	movl	8(%rsp), %eax
	cmpl	4(%rsp), %eax
	jge	.LBB2_6
# %bb.5:                                # %loop.body
                                        #   in Loop: Header=BB2_4 Depth=1
	movl	8(%rsp), %eax
	addl	%eax, 16(%rsp)
	incl	%eax
	movl	%eax, 8(%rsp)
	jmp	.LBB2_4
.LBB2_6:                                # %loop.exit
	movl	16(%rsp), %edi
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	movl	12(%rsp), %edi
	callq	factorial@PLT
	movl	%eax, 36(%rsp)
	movl	%eax, %edi
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	movl	4(%rsp), %eax
	movl	%eax, 24(%rsp)
	movl	12(%rsp), %edi
	movl	%edi, 28(%rsp)
	movl	20(%rsp), %eax
	movl	%eax, 32(%rsp)
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	movq	b_global@GOTPCREL(%rip), %rax
	movl	(%rax), %edi
	addl	$100, %edi
	movl	%edi, (%rax)
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	movl	$99999, %edi                    # imm = 0x1869F
	callq	putint@PLT
	movl	$10, %edi
	callq	putch@PLT
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end2:
	.size	main, .Lfunc_end2-main
	.cfi_endproc
                                        # -- End function
	.type	a_const,@object                 # @a_const
	.section	.rodata,"a",@progbits
	.globl	a_const
	.p2align	2, 0x0
a_const:
	.long	100                             # 0x64
	.size	a_const, 4

	.type	b_global,@object                # @b_global
	.data
	.globl	b_global
	.p2align	2, 0x0
b_global:
	.long	200                             # 0xc8
	.size	b_global, 4

	.section	".note.GNU-stack","",@progbits
