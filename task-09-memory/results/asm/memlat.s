	.file	"memlat.c"
	.text
	.p2align 4
	.type	cmp_double, @function
cmp_double:
.LFB58:
	.cfi_startproc
	movsd	(%rdi), %xmm0
	movsd	(%rsi), %xmm1
	xorl	%eax, %eax
	comisd	%xmm1, %xmm0
	seta	%al
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
	subl	%edx, %eax
	ret
	.cfi_endproc
.LFE58:
	.size	cmp_double, .-cmp_double
	.p2align 4
	.type	build_cycle, @function
build_cycle:
.LFB57:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rbx
	subq	$16, %rsp
	.cfi_def_cfa_offset 32
	call	malloc@PLT
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L3
	movq	%rbx, %r8
	xorl	%eax, %eax
	shrq	$3, %r8
	testb	$8, %bl
	je	.L5
	xorl	%eax, %eax
	movq	%rax, (%rdi)
	movl	$1, %eax
	cmpq	$1, %r8
	je	.L23
	.p2align 5
	.p2align 4
	.p2align 3
.L5:
	movq	%rax, (%rdi,%rax,8)
	leaq	1(%rax), %rdx
	addq	$2, %rax
	movq	%rdx, (%rdi,%rdx,8)
	cmpq	%rax, %r8
	jne	.L5
.L23:
	movq	%r8, %r10
	subq	$1, %r10
	je	.L6
	movq	rng_state(%rip), %rcx
	movq	%r10, %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.L7:
	movq	%rcx, %rdx
	movq	(%rdi,%rsi,8), %r9
	salq	$13, %rdx
	xorq	%rcx, %rdx
	movq	%rdx, %rax
	shrq	$7, %rax
	xorq	%rdx, %rax
	xorl	%edx, %edx
	movq	%rax, %rcx
	salq	$17, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	divq	%rsi
	leaq	(%rdi,%rdx,8), %rax
	movq	(%rax), %rdx
	movq	%rdx, (%rdi,%rsi,8)
	movq	%r9, (%rax)
	subq	$1, %rsi
	jne	.L7
	movq	%rcx, rng_state(%rip)
	movq	%rbx, %rcx
	salq	$61, %rcx
	subq	%rbx, %rcx
	leaq	(%rcx,%r10,8), %rcx
	movq	%rdx, 16(%rdi,%rcx)
	movq	%r9, (%rax)
.L6:
	movq	$0, 8(%rsp)
	xorl	%eax, %eax
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L8:
	addq	$1, %rax
	movq	(%rdi,%rdx,8), %rdx
	cmpq	%rax, %r8
	jne	.L8
	xorq	%rdx, 8(%rsp)
	movq	8(%rsp), %rax
.L3:
	addq	$16, %rsp
	.cfi_def_cfa_offset 16
	movq	%rdi, %rax
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE57:
	.size	build_cycle, .-build_cycle
	.p2align 4
	.type	chase, @function
chase:
.LFB56:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movq	%rdx, %r15
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	movq	%rdi, %r14
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	movl	%ecx, %r13d
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	movq	%r8, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$56, %rsp
	.cfi_def_cfa_offset 112
	movq	%fs:40, %rax
	movq	%rax, 40(%rsp)
	xorl	%eax, %eax
	testl	%ecx, %ecx
	js	.L26
	xorl	%edx, %edx
	movl	$9219, %esi
	movl	%ecx, %edi
	call	ioctl@PLT
	xorl	%edx, %edx
	movl	$9216, %esi
	movl	%r13d, %edi
	xorl	%eax, %eax
	call	ioctl@PLT
.L26:
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	xorl	%ebx, %ebx
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	cvtsi2sdq	24(%rsp), %xmm0
	pxor	%xmm1, %xmm1
	mulsd	.LC0(%rip), %xmm0
	cvtsi2sdq	16(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 4
	.p2align 3
.L27:
	addq	$1, %rbx
	movq	(%r14,%rbp,8), %rbp
	cmpq	%rbx, %r15
	jne	.L27
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	xorl	%r14d, %r14d
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	cvtsi2sdq	24(%rsp), %xmm0
	pxor	%xmm1, %xmm1
	mulsd	.LC0(%rip), %xmm0
	cvtsi2sdq	16(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	subsd	8(%rsp), %xmm0
	testl	%r13d, %r13d
	js	.L28
	xorl	%edx, %edx
	movl	$9217, %esi
	movl	%r13d, %edi
	xorl	%eax, %eax
	movsd	%xmm0, 8(%rsp)
	call	ioctl@PLT
	movl	$8, %edx
	leaq	16(%rsp), %rsi
	movl	%r13d, %edi
	movq	$0, 16(%rsp)
	call	read@PLT
	movsd	8(%rsp), %xmm0
	cmpq	$8, %rax
	cmove	16(%rsp), %r14
.L28:
	mulsd	.LC1(%rip), %xmm0
	movq	%r14, (%r12)
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rbx, %xmm1
	divsd	%xmm1, %xmm0
	movq	40(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L35
	addq	$56, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
.L35:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE56:
	.size	chase, .-chase
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"usage: %s bytes [reps] [seed]\n"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC5:
	.string	"bad arguments\n"
.LC6:
	.string	"malloc failed\n"
.LC9:
	.string	"%zu,%ld,%.4f,%.4f,%llu,%.1f\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB59:
	.cfi_startproc
	subq	$312, %rsp
	.cfi_def_cfa_offset 320
	movq	%rbp, 272(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movq	%fs:40, %rax
	movq	%rax, 248(%rsp)
	xorl	%eax, %eax
	cmpl	$1, %edi
	jle	.L80
	movq	%rbx, 264(%rsp)
	.cfi_offset 3, -56
	movl	%edi, %ebx
	movq	8(%rsi), %rdi
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	__isoc23_strtoull@PLT
	movq	%rax, 24(%rsp)
	cmpl	$2, %ebx
	jne	.L39
	cmpq	$7, %rax
	jbe	.L40
	testb	$7, %al
	jne	.L40
	movl	$5, 44(%rsp)
	movabsq	$88172645463325252, %rax
.L41:
	movq	24(%rsp), %rdi
	movq	%rax, rng_state(%rip)
	call	build_cycle
	movq	%rax, 8(%rsp)
	testq	%rax, %rax
	je	.L81
	xorl	%eax, %eax
	movl	$36, %ecx
	leaq	96(%rsp), %rdi
	xorl	%r9d, %r9d
	movq	%r13, 288(%rsp)
	movl	$-1, %r8d
	xorl	%edx, %edx
	leaq	96(%rsp), %rsi
	rep stosl
	movl	$-1, %ecx
	movl	$298, %edi
	movl	$144, 100(%rsp)
	movb	$97, 136(%rsp)
	.cfi_offset 13, -32
	call	syscall@PLT
	movq	8(%rsp), %rdi
	leaq	88(%rsp), %r8
	xorl	%esi, %esi
	movl	%eax, %ecx
	movl	$1000000, %edx
	movq	%rax, 64(%rsp)
	movl	%eax, 40(%rsp)
	call	chase
	movl	44(%rsp), %eax
	movsd	%xmm0, (%rsp)
	leaq	0(,%rax,8), %r13
	movq	%rax, 56(%rsp)
	movq	%r13, %rdi
	call	malloc@PLT
	movq	%r13, %rdi
	movq	%rax, 32(%rsp)
	movq	%rax, %rbx
	call	malloc@PLT
	movq	%rax, 48(%rsp)
	testq	%rbx, %rbx
	je	.L61
	testq	%rax, %rax
	je	.L61
	movsd	.LC7(%rip), %xmm1
	divsd	(%rsp), %xmm1
	cvttsd2siq	%xmm1, %rbx
	movl	$2000000000, %eax
	movq	%r15, 304(%rsp)
	movq	24(%rsp), %r10
	.cfi_offset 15, -16
	movq	32(%rsp), %r15
	movq	%r12, 280(%rsp)
	.cfi_offset 12, -40
	movq	48(%rsp), %r12
	movsd	.LC2(%rip), %xmm4
	movq	%r14, 296(%rsp)
	cmpq	%rax, %rbx
	movq	%r15, 72(%rsp)
	cmovg	%rax, %rbx
	movl	$1000000, %eax
	cmpq	%rax, %rbx
	cmovl	%rax, %rbx
	addq	%r15, %r13
	shrq	$3, %r10
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movq	%r13, 16(%rsp)
	xorl	%ebp, %ebp
	movq	%r15, %r13
	movq	%r12, %r15
	movq	%r10, %r12
	.p2align 4
	.p2align 3
.L51:
	movl	40(%rsp), %ecx
	movq	8(%rsp), %rdi
	movq	%rbx, %rdx
	movq	%r14, %rsi
	leaq	96(%rsp), %r8
	movsd	%xmm4, (%rsp)
	call	chase
	movsd	(%rsp), %xmm4
	movq	96(%rsp), %rax
	movsd	%xmm0, 0(%r13)
	comisd	%xmm0, %xmm4
	movq	%rax, (%r15)
	minsd	%xmm4, %xmm0
	cmova	%rax, %rbp
	movq	%rbx, %rax
	xorl	%edx, %edx
	addq	$8, %r13
	movapd	%xmm0, %xmm4
	addq	$8, %r15
	divq	%r12
	leaq	(%rdx,%r14), %rax
	xorl	%edx, %edx
	divq	%r12
	movq	16(%rsp), %rax
	movq	%rdx, %r14
	cmpq	%rax, %r13
	jne	.L51
	movq	32(%rsp), %rcx
	movq	%rax, %r13
	movq	72(%rsp), %rdx
	pxor	%xmm3, %xmm3
	movq	%r13, %rsi
	subq	%rcx, %rsi
	movq	%rcx, %rax
	andb	$8, %sil
	je	.L52
	movq	32(%rsp), %rax
	addsd	(%rax), %xmm3
	addq	$8, %rax
	cmpq	%r13, %rax
	je	.L72
	.p2align 5
	.p2align 4
	.p2align 3
.L52:
	addsd	(%rax), %xmm3
	addq	$16, %rax
	addsd	-8(%rax), %xmm3
	cmpq	%r13, %rax
	jne	.L52
.L72:
	pxor	%xmm2, %xmm2
	cvtsi2sdl	44(%rsp), %xmm2
	pxor	%xmm0, %xmm0
	divsd	%xmm2, %xmm3
	.p2align 5
	.p2align 4
	.p2align 3
.L53:
	movsd	(%rdx), %xmm1
	addq	$8, %rdx
	subsd	%xmm3, %xmm1
	mulsd	%xmm1, %xmm1
	addsd	%xmm1, %xmm0
	cmpq	%r13, %rdx
	jne	.L53
	pxor	%xmm1, %xmm1
	comisd	%xmm1, %xmm3
	ja	.L82
	pxor	%xmm2, %xmm2
.L54:
	movq	32(%rsp), %r15
	movq	56(%rsp), %rsi
	movl	$8, %edx
	leaq	cmp_double(%rip), %rcx
	movsd	%xmm2, 16(%rsp)
	movq	%r15, %rdi
	movsd	%xmm4, (%rsp)
	call	qsort@PLT
	movl	44(%rsp), %eax
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movsd	16(%rsp), %xmm2
	movsd	(%rsp), %xmm0
	leaq	.LC9(%rip), %rdi
	sarl	%eax
	movq	24(%rsp), %rsi
	movsd	(%r15,%rax,8), %xmm1
	movl	$3, %eax
	call	printf@PLT
	cmpl	$0, 64(%rsp)
	js	.L56
	movl	40(%rsp), %edi
	call	close@PLT
.L56:
	movq	32(%rsp), %rdi
	call	free@PLT
	movq	48(%rsp), %rdi
	call	free@PLT
	movq	8(%rsp), %rdi
	call	free@PLT
	movq	264(%rsp), %rbx
	.cfi_restore 3
	xorl	%eax, %eax
	movq	280(%rsp), %r12
	.cfi_restore 12
	movq	288(%rsp), %r13
	.cfi_restore 13
	movq	296(%rsp), %r14
	.cfi_restore 14
	movq	304(%rsp), %r15
	.cfi_restore 15
.L36:
	movq	248(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L83
	movq	272(%rsp), %rbp
	addq	$312, %rsp
	.cfi_def_cfa_offset 8
	ret
.L39:
	.cfi_def_cfa_offset 320
	.cfi_offset 3, -56
	movq	16(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%r12, 280(%rsp)
	.cfi_offset 12, -40
	call	__isoc23_strtol@PLT
	movl	%eax, 44(%rsp)
	movq	%rax, %r12
	cmpl	$3, %ebx
	jne	.L42
	movq	24(%rsp), %rax
	cmpq	$7, %rax
	jbe	.L79
	testb	$7, %al
	jne	.L79
	testl	%r12d, %r12d
	jle	.L79
	movq	280(%rsp), %r12
	.cfi_restore 12
	movabsq	$88172645463325252, %rax
	jmp	.L41
.L42:
	.cfi_offset 12, -40
	movq	24(%rbp), %rdi
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	__isoc23_strtoull@PLT
	movq	24(%rsp), %rcx
	cmpq	$7, %rcx
	ja	.L84
.L79:
	movq	280(%rsp), %r12
	.cfi_restore 12
.L40:
	movq	stderr(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC5(%rip), %rdi
	call	fwrite@PLT
	movq	264(%rsp), %rbx
	.cfi_restore 3
.L38:
	movl	$2, %eax
	jmp	.L36
.L84:
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	andb	$7, %cl
	jne	.L79
	testl	%r12d, %r12d
	jle	.L79
	testq	%rax, %rax
	movq	280(%rsp), %r12
	.cfi_restore 12
	movabsq	$88172645463325252, %rdx
	cmove	%rdx, %rax
	jmp	.L41
.L82:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	divsd	%xmm2, %xmm0
	movsd	%xmm4, (%rsp)
	movsd	%xmm3, 16(%rsp)
	call	sqrt@PLT
	movsd	.LC8(%rip), %xmm2
	movsd	(%rsp), %xmm4
	mulsd	%xmm0, %xmm2
	divsd	16(%rsp), %xmm2
	jmp	.L54
.L80:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	(%rsi), %rdx
	movq	stderr(%rip), %rdi
	leaq	.LC4(%rip), %rsi
	call	fprintf@PLT
	jmp	.L38
.L81:
	.cfi_offset 3, -56
	movq	stderr(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC6(%rip), %rdi
	call	fwrite@PLT
.L47:
	movq	264(%rsp), %rbx
	.cfi_restore 3
	movl	$1, %eax
	jmp	.L36
.L83:
	movq	%rbx, 264(%rsp)
	movq	%r12, 280(%rsp)
	movq	%r13, 288(%rsp)
	movq	%r14, 296(%rsp)
	movq	%r15, 304(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L61:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	stderr(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC6(%rip), %rdi
	call	fwrite@PLT
	movq	288(%rsp), %r13
	.cfi_restore 13
	jmp	.L47
	.cfi_endproc
.LFE59:
	.size	main, .-main
	.data
	.align 8
	.type	rng_state, @object
	.size	rng_state, 8
rng_state:
	.quad	88172645463325252
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	-400107883
	.long	1041313291
	.align 8
.LC1:
	.long	0
	.long	1104006501
	.align 8
.LC2:
	.long	966823146
	.long	1177108057
	.align 8
.LC7:
	.long	0
	.long	1101909349
	.align 8
.LC8:
	.long	0
	.long	1079574528
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
