	.file	"sums.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	"sum_fwd_f", @function
"sum_fwd_f":
.LFB16:
	.cfi_startproc
	test	edi, edi
	jle	.L4
	movss	xmm3, DWORD PTR .LC1[rip]
	add	edi, 1
	mov	eax, 1
	pxor	xmm0, xmm0
	.p2align 5
	.p2align 4
	.p2align 3
.L3:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, eax
	add	eax, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	eax, edi
	jne	.L3
	ret
	.p2align 4,,10
	.p2align 3
.L4:
	pxor	xmm0, xmm0
	ret
	.cfi_endproc
.LFE16:
	.size	"sum_fwd_f", .-"sum_fwd_f"
	.p2align 4
	.type	"sum_bwd_f", @function
"sum_bwd_f":
.LFB17:
	.cfi_startproc
	pxor	xmm0, xmm0
	test	edi, edi
	jle	.L10
	movss	xmm3, DWORD PTR .LC1[rip]
	.p2align 5
	.p2align 4
	.p2align 3
.L9:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, edi
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	sub	edi, 1
	jne	.L9
	ret
	.p2align 4,,10
	.p2align 3
.L10:
	ret
	.cfi_endproc
.LFE17:
	.size	"sum_bwd_f", .-"sum_bwd_f"
	.p2align 4
	.type	"pair_f", @function
"pair_f":
.LFB18:
	.cfi_startproc
	mov	eax, esi
	sub	eax, edi
	cmp	eax, 63
	jg	.L13
	cmp	esi, edi
	jl	.L16
	movss	xmm3, DWORD PTR .LC1[rip]
	add	esi, 1
	pxor	xmm0, xmm0
	.p2align 5
	.p2align 4
	.p2align 3
.L15:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, edi
	add	edi, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	esi, edi
	jne	.L15
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	pxor	xmm0, xmm0
	ret
	.p2align 4,,10
	.p2align 3
.L13:
	push	rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	sar	eax
	mov	ebx, esi
	add	eax, edi
	mov	esi, eax
	sub	rsp, 16
	.cfi_def_cfa_offset 32
	mov	DWORD PTR 12[rsp], eax
	call	"pair_f"
	mov	eax, DWORD PTR 12[rsp]
	mov	esi, ebx
	movss	DWORD PTR 8[rsp], xmm0
	lea	edi, 1[rax]
	call	"pair_f"
	addss	xmm0, DWORD PTR 8[rsp]
	add	rsp, 16
	.cfi_def_cfa_offset 16
	pop	rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE18:
	.size	"pair_f", .-"pair_f"
	.p2align 4
	.type	"sum_kahan_f", @function
"sum_kahan_f":
.LFB20:
	.cfi_startproc
	test	edi, edi
	jle	.L24
	pxor	xmm2, xmm2
	movss	xmm4, DWORD PTR .LC1[rip]
	add	edi, 1
	mov	eax, 1
	movaps	xmm1, xmm2
	.p2align 6
	.p2align 4
	.p2align 3
.L23:
	pxor	xmm3, xmm3
	movaps	xmm0, xmm4
	cvtsi2ss	xmm3, eax
	add	eax, 1
	divss	xmm0, xmm3
	movaps	xmm3, xmm1
	subss	xmm0, xmm2
	addss	xmm1, xmm0
	movaps	xmm2, xmm1
	subss	xmm2, xmm3
	subss	xmm2, xmm0
	cmp	edi, eax
	jne	.L23
	movaps	xmm0, xmm1
	ret
	.p2align 4,,10
	.p2align 3
.L24:
	pxor	xmm1, xmm1
	movaps	xmm0, xmm1
	ret
	.cfi_endproc
.LFE20:
	.size	"sum_kahan_f", .-"sum_kahan_f"
	.p2align 4
	.type	"sum_fwd_d", @function
"sum_fwd_d":
.LFB21:
	.cfi_startproc
	test	edi, edi
	jle	.L29
	movsd	xmm3, QWORD PTR .LC3[rip]
	add	edi, 1
	mov	eax, 1
	pxor	xmm0, xmm0
	.p2align 5
	.p2align 4
	.p2align 3
.L28:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, eax
	divsd	xmm1, xmm2
	add	eax, 1
	addsd	xmm0, xmm1
	cmp	eax, edi
	jne	.L28
	ret
	.p2align 4,,10
	.p2align 3
.L29:
	pxor	xmm0, xmm0
	ret
	.cfi_endproc
.LFE21:
	.size	"sum_fwd_d", .-"sum_fwd_d"
	.p2align 4
	.type	"sum_bwd_d", @function
"sum_bwd_d":
.LFB22:
	.cfi_startproc
	pxor	xmm0, xmm0
	test	edi, edi
	jle	.L34
	movsd	xmm3, QWORD PTR .LC3[rip]
	.p2align 5
	.p2align 4
	.p2align 3
.L33:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, edi
	divsd	xmm1, xmm2
	addsd	xmm0, xmm1
	sub	edi, 1
	jne	.L33
	ret
	.p2align 4,,10
	.p2align 3
.L34:
	ret
	.cfi_endproc
.LFE22:
	.size	"sum_bwd_d", .-"sum_bwd_d"
	.p2align 4
	.type	"pair_d", @function
"pair_d":
.LFB23:
	.cfi_startproc
	mov	eax, esi
	sub	eax, edi
	cmp	eax, 63
	jg	.L37
	cmp	esi, edi
	jl	.L40
	movsd	xmm3, QWORD PTR .LC3[rip]
	add	esi, 1
	pxor	xmm0, xmm0
	.p2align 5
	.p2align 4
	.p2align 3
.L39:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, edi
	divsd	xmm1, xmm2
	add	edi, 1
	addsd	xmm0, xmm1
	cmp	esi, edi
	jne	.L39
	ret
	.p2align 4,,10
	.p2align 3
.L40:
	pxor	xmm0, xmm0
	ret
	.p2align 4,,10
	.p2align 3
.L37:
	push	rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	sar	eax
	mov	ebx, esi
	add	eax, edi
	mov	esi, eax
	sub	rsp, 16
	.cfi_def_cfa_offset 32
	mov	DWORD PTR 12[rsp], eax
	call	"pair_d"
	mov	eax, DWORD PTR 12[rsp]
	mov	esi, ebx
	movsd	QWORD PTR [rsp], xmm0
	lea	edi, 1[rax]
	call	"pair_d"
	addsd	xmm0, QWORD PTR [rsp]
	add	rsp, 16
	.cfi_def_cfa_offset 16
	pop	rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE23:
	.size	"pair_d", .-"pair_d"
	.p2align 4
	.type	"sum_kahan_d", @function
"sum_kahan_d":
.LFB25:
	.cfi_startproc
	test	edi, edi
	jle	.L48
	pxor	xmm2, xmm2
	movsd	xmm4, QWORD PTR .LC3[rip]
	add	edi, 1
	mov	eax, 1
	movapd	xmm1, xmm2
	.p2align 6
	.p2align 4
	.p2align 3
.L47:
	pxor	xmm3, xmm3
	movapd	xmm0, xmm4
	cvtsi2sd	xmm3, eax
	divsd	xmm0, xmm3
	movapd	xmm3, xmm1
	add	eax, 1
	subsd	xmm0, xmm2
	addsd	xmm1, xmm0
	movapd	xmm2, xmm1
	subsd	xmm2, xmm3
	subsd	xmm2, xmm0
	cmp	edi, eax
	jne	.L47
	movapd	xmm0, xmm1
	ret
	.p2align 4,,10
	.p2align 3
.L48:
	pxor	xmm1, xmm1
	movapd	xmm0, xmm1
	ret
	.cfi_endproc
.LFE25:
	.size	"sum_kahan_d", .-"sum_kahan_d"
	.p2align 4
	.type	"sum_pair_f", @function
"sum_pair_f":
.LFB19:
	.cfi_startproc
	test	edi, edi
	jg	.L52
	pxor	xmm0, xmm0
	ret
	.p2align 4,,10
	.p2align 3
.L52:
	mov	esi, edi
	mov	edi, 1
	jmp	"pair_f"
	.cfi_endproc
.LFE19:
	.size	"sum_pair_f", .-"sum_pair_f"
	.p2align 4
	.type	"sum_pair_d", @function
"sum_pair_d":
.LFB24:
	.cfi_startproc
	test	edi, edi
	jg	.L55
	pxor	xmm0, xmm0
	ret
	.p2align 4,,10
	.p2align 3
.L55:
	mov	esi, edi
	mov	edi, 1
	jmp	"pair_d"
	.cfi_endproc
.LFE24:
	.size	"sum_pair_d", .-"sum_pair_d"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC5:
	.string	"PASS"
.LC6:
	.string	"FAIL"
.LC7:
	.string	"check"
.LC10:
	.string	"%.36Qe"
.LC11:
	.string	"# sums: n=%d\n"
.LC12:
	.string	"ref_ld = %.21Lg\n"
.LC13:
	.string	"ref_q  = %s\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC14:
	.base64	"cmVmX2xkIC0gcmVmX3EgPSAlKy4zTGUgKNC+0YLQvS4gJSsuM0xlKQoA"
	.align 8
.LC15:
	.string	"float  forward  %.9g  rel %+.6Le\n"
	.align 8
.LC16:
	.string	"float  backward %.9g  rel %+.6Le\n"
	.align 8
.LC17:
	.string	"float  pairwise %.9g  rel %+.6Le\n"
	.align 8
.LC18:
	.string	"float  kahan    %.9g  rel %+.6Le\n"
	.align 8
.LC19:
	.string	"double forward  %.17g  rel %+.6Le\n"
	.align 8
.LC20:
	.string	"double backward %.17g  rel %+.6Le\n"
	.align 8
.LC21:
	.string	"double pairwise %.17g  rel %+.6Le\n"
	.align 8
.LC22:
	.string	"double kahan    %.17g  rel %+.6Le\n"
	.align 8
.LC23:
	.string	"ratio |forward/kahan| float  = %.3Le\n"
	.align 8
.LC24:
	.string	"ratio |forward/kahan| double = %.3Le\n"
	.section	.rodata.str1.1
.LC27:
	.string	"bench"
.LC29:
	.string	"ieee"
.LC30:
	.string	"%s,%s,%s,%d,%.6f,%.9g,%+.6Le\n"
	.section	.rodata.str1.8
	.align 8
.LC31:
	.string	"%s,%s,%s,%d,%.6f,%.17g,%+.6Le\n"
	.section	.rodata.str1.1
.LC32:
	.string	"usage: %s check|bench\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB33:
	.cfi_startproc
	sub	rsp, 392
	.cfi_def_cfa_offset 400
	mov	QWORD PTR 344[rsp], rbx
	mov	QWORD PTR 384[rsp], r15
	.cfi_offset 3, -56
	.cfi_offset 15, -16
	mov	rbx, QWORD PTR fs:40
	mov	QWORD PTR 328[rsp], rbx
	mov	rbx, rsi
	cmp	edi, 1
	jle	.L57
	mov	QWORD PTR 352[rsp], rbp
	.cfi_offset 6, -48
	mov	rbp, QWORD PTR 8[rbx]
	lea	rsi, .LC7[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	test	eax, eax
	je	.L96
	lea	rsi, .LC27[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	je	.L97
	mov	rbp, QWORD PTR 352[rsp]
	.cfi_restore 6
.L57:
	mov	rdx, QWORD PTR [rbx]
	mov	rdi, QWORD PTR "stderr"[rip]
	xor	eax, eax
	mov	r15d, 2
	lea	rsi, .LC32[rip]
	call	"fprintf"@PLT
.L56:
	mov	rax, QWORD PTR 328[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L98
	mov	eax, r15d
	mov	rbx, QWORD PTR 344[rsp]
	mov	r15, QWORD PTR 384[rsp]
	add	rsp, 392
	.cfi_def_cfa_offset 8
	ret
.L97:
	.cfi_def_cfa_offset 400
	.cfi_offset 6, -48
	xor	edi, edi
	movdqa	xmm3, XMMWORD PTR .LC9[rip]
	mov	QWORD PTR 360[rsp], r12
	mov	ebx, 1
	mov	QWORD PTR 368[rsp], r13
	mov	QWORD PTR 376[rsp], r14
	mov	QWORD PTR [rsp], rdi
	mov	QWORD PTR 8[rsp], rdi
	movaps	XMMWORD PTR 16[rsp], xmm3
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.p2align 4
	.p2align 3
.L69:
	mov	edi, ebx
	add	ebx, 1
	call	"__floatsitf"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR [rsp]
	call	"__addtf3"@PLT
	movaps	XMMWORD PTR [rsp], xmm0
	cmp	ebx, 10000001
	jne	.L69
	lea	r12, "methods"[rip+256]
	lea	rbx, "methods"[rip]
	jmp	.L72
	.p2align 4,,10
	.p2align 3
.L100:
	call	rax
	movss	DWORD PTR "g_sink_f"[rip], xmm0
.L71:
	add	rbx, 32
	cmp	r12, rbx
	je	.L99
.L72:
	mov	rax, QWORD PTR 16[rbx]
	mov	edi, 1000000
	test	rax, rax
	jne	.L100
	call	[QWORD PTR 24[rbx]]
	movsd	QWORD PTR "g_sink_d"[rip], xmm0
	jmp	.L71
.L99:
	mov	DWORD PTR 48[rsp], r15d
	mov	ebp, 1
.L73:
	lea	rbx, "methods"[rip]
	jmp	.L76
	.p2align 4,,10
	.p2align 3
.L102:
	call	rax
	lea	rsi, 176[rsp]
	mov	edi, 1
	add	rbx, 32
	movss	DWORD PTR 32[rsp], xmm0
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	pxor	xmm2, xmm2
	cvtsi2sd	xmm0, QWORD PTR 184[rsp]
	mulsd	xmm0, QWORD PTR .LC28[rip]
	movss	xmm1, DWORD PTR 32[rsp]
	pxor	xmm7, xmm7
	cvtsi2sd	xmm2, QWORD PTR 176[rsp]
	mov	r14, QWORD PTR -24[rbx]
	mov	r15, QWORD PTR -32[rbx]
	cvtss2sd	xmm7, xmm1
	movss	DWORD PTR "g_sink_f"[rip], xmm1
	movsd	QWORD PTR 32[rsp], xmm7
	addsd	xmm0, xmm2
	movapd	xmm5, xmm0
	subsd	xmm5, QWORD PTR 16[rsp]
	movaps	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm5
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	sub	rsp, 16
	.cfi_def_cfa_offset 416
	mov	rcx, r14
	mov	r8d, ebp
	fstp	TBYTE PTR [rsp]
	movsd	xmm1, QWORD PTR 48[rsp]
	movsd	xmm0, QWORD PTR 32[rsp]
	lea	rsi, .LC29[rip]
	mov	rdx, r15
	lea	rdi, .LC30[rip]
	mov	eax, 2
	call	"printf"@PLT
	pop	rcx
	.cfi_def_cfa_offset 408
	pop	rsi
	.cfi_def_cfa_offset 400
	cmp	rbx, r12
	je	.L101
.L76:
	mov	edi, 1
	lea	rsi, 176[rsp]
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 184[rsp]
	mulsd	xmm0, QWORD PTR .LC28[rip]
	mov	rax, QWORD PTR 16[rbx]
	mov	edi, 10000000
	cvtsi2sd	xmm1, QWORD PTR 176[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	test	rax, rax
	jne	.L102
	call	[QWORD PTR 24[rbx]]
	lea	rsi, 176[rsp]
	mov	edi, 1
	add	rbx, 32
	movq	r15, xmm0
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 184[rsp]
	mov	r13, QWORD PTR -24[rbx]
	mov	r14, QWORD PTR -32[rbx]
	mov	QWORD PTR "g_sink_d"[rip], r15
	cvtsi2sd	xmm1, QWORD PTR 176[rsp]
	mulsd	xmm0, QWORD PTR .LC28[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR 16[rsp], xmm0
	movq	xmm0, r15
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	sub	rsp, 16
	.cfi_def_cfa_offset 416
	mov	rdx, r14
	mov	r8d, ebp
	fstp	TBYTE PTR [rsp]
	movq	xmm1, r15
	mov	rcx, r13
	mov	eax, 2
	movsd	xmm0, QWORD PTR 32[rsp]
	lea	rsi, .LC29[rip]
	lea	rdi, .LC31[rip]
	call	"printf"@PLT
	pop	rax
	.cfi_def_cfa_offset 408
	pop	rdx
	.cfi_def_cfa_offset 400
	cmp	rbx, r12
	jne	.L76
.L101:
	add	ebp, 1
	cmp	ebp, 6
	jne	.L73
	mov	r15d, DWORD PTR 48[rsp]
	mov	rbp, QWORD PTR 352[rsp]
	.cfi_restore 6
	mov	r12, QWORD PTR 360[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 368[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 376[rsp]
	.cfi_restore 14
	jmp	.L56
.L96:
	.cfi_offset 6, -48
	fldz
	mov	eax, 1
	fld1
	.p2align 5
	.p2align 4
	.p2align 3
.L59:
	mov	DWORD PTR [rsp], eax
	fild	DWORD PTR [rsp]
	add	eax, 1
	fdivr	st, st(1)
	faddp	st(2), st
	cmp	eax, 10000001
	jne	.L59
	fstp	st(0)
	xor	ebp, ebp
	fstp	TBYTE PTR 32[rsp]
	mov	ebx, 1
	movdqa	xmm3, XMMWORD PTR .LC9[rip]
	mov	QWORD PTR [rsp], rbp
	mov	QWORD PTR 8[rsp], rbp
	movaps	XMMWORD PTR 16[rsp], xmm3
	.p2align 4
	.p2align 3
.L60:
	mov	edi, ebx
	add	ebx, 1
	call	"__floatsitf"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR [rsp]
	call	"__addtf3"@PLT
	movaps	XMMWORD PTR [rsp], xmm0
	cmp	ebx, 10000001
	jne	.L60
	fld	TBYTE PTR 32[rsp]
	mov	esi, 128
	mov	eax, 1
	lea	rdi, 192[rsp]
	lea	rdx, .LC10[rip]
	fstp	TBYTE PTR 16[rsp]
	call	"quadmath_snprintf"@PLT
	fld	TBYTE PTR 16[rsp]
	push	r9
	.cfi_def_cfa_offset 408
	push	r9
	.cfi_def_cfa_offset 416
	fstp	TBYTE PTR [rsp]
	call	"__extendxftf2"@PLT
	pop	r10
	.cfi_def_cfa_offset 408
	pop	r11
	.cfi_def_cfa_offset 400
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR [rsp]
	call	"__subtf3"@PLT
	call	"__trunctfxf2"@PLT
	mov	esi, 10000000
	lea	rdi, .LC11[rip]
	xor	eax, eax
	fstp	TBYTE PTR 32[rsp]
	call	"printf"@PLT
	fld	TBYTE PTR 16[rsp]
	lea	rdi, .LC12[rip]
	xor	eax, eax
	push	rbx
	.cfi_def_cfa_offset 408
	push	rbx
	.cfi_def_cfa_offset 416
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	lea	rsi, 208[rsp]
	lea	rdi, .LC13[rip]
	xor	eax, eax
	call	"printf"@PLT
	fld	TBYTE PTR 32[rsp]
	sub	rsp, 32
	.cfi_def_cfa_offset 448
	xor	eax, eax
	lea	rdi, .LC14[rip]
	fld	TBYTE PTR 80[rsp]
	fdivr	st(1), st
	fxch	st(1)
	fld	st(0)
	fstp	TBYTE PTR 64[rsp]
	fstp	TBYTE PTR 16[rsp]
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	add	rsp, 48
	.cfi_def_cfa_offset 400
	pxor	xmm6, xmm6
	movss	xmm4, DWORD PTR .LC1[rip]
	mov	eax, 1
	.p2align 5
	.p2align 4
	.p2align 3
.L61:
	pxor	xmm1, xmm1
	movaps	xmm0, xmm4
	cvtsi2ss	xmm1, eax
	add	eax, 1
	divss	xmm0, xmm1
	addss	xmm6, xmm0
	cmp	eax, 10000001
	jne	.L61
	pxor	xmm5, xmm5
	mov	eax, 10000000
	.p2align 5
	.p2align 4
	.p2align 3
.L62:
	pxor	xmm1, xmm1
	movaps	xmm0, xmm4
	cvtsi2ss	xmm1, eax
	divss	xmm0, xmm1
	addss	xmm5, xmm0
	sub	eax, 1
	jne	.L62
	mov	esi, 5000000
	mov	edi, 1
	call	"pair_f"
	mov	esi, 10000000
	mov	edi, 5000001
	movaps	xmm7, xmm0
	call	"pair_f"
	pxor	xmm2, xmm2
	mov	eax, 1
	addss	xmm7, xmm0
	movaps	xmm1, xmm2
	movd	ebx, xmm7
	.p2align 6
	.p2align 4
	.p2align 3
.L63:
	pxor	xmm3, xmm3
	movaps	xmm0, xmm4
	cvtsi2ss	xmm3, eax
	add	eax, 1
	divss	xmm0, xmm3
	movaps	xmm3, xmm2
	subss	xmm0, xmm1
	addss	xmm2, xmm0
	movaps	xmm1, xmm2
	subss	xmm1, xmm3
	subss	xmm1, xmm0
	cmp	eax, 10000001
	jne	.L63
	movsd	xmm4, QWORD PTR .LC3[rip]
	pxor	xmm8, xmm8
	mov	eax, 1
	.p2align 5
	.p2align 4
	.p2align 3
.L64:
	pxor	xmm1, xmm1
	movapd	xmm0, xmm4
	cvtsi2sd	xmm1, eax
	divsd	xmm0, xmm1
	add	eax, 1
	addsd	xmm8, xmm0
	cmp	eax, 10000001
	jne	.L64
	pxor	xmm7, xmm7
	mov	eax, 10000000
	.p2align 5
	.p2align 4
	.p2align 3
.L65:
	pxor	xmm1, xmm1
	movapd	xmm0, xmm4
	cvtsi2sd	xmm1, eax
	divsd	xmm0, xmm1
	addsd	xmm7, xmm0
	sub	eax, 1
	jne	.L65
	mov	esi, 5000000
	mov	edi, 1
	movss	DWORD PTR 32[rsp], xmm2
	call	"pair_d"
	mov	esi, 10000000
	mov	edi, 5000001
	movapd	xmm9, xmm0
	call	"pair_d"
	pxor	xmm3, xmm3
	movss	xmm2, DWORD PTR 32[rsp]
	mov	eax, 1
	addsd	xmm9, xmm0
	movapd	xmm1, xmm3
	movq	rbp, xmm9
	.p2align 6
	.p2align 4
	.p2align 3
.L66:
	pxor	xmm9, xmm9
	movapd	xmm0, xmm4
	cvtsi2sd	xmm9, eax
	divsd	xmm0, xmm9
	movapd	xmm9, xmm3
	add	eax, 1
	subsd	xmm0, xmm1
	addsd	xmm3, xmm0
	movapd	xmm1, xmm3
	subsd	xmm1, xmm9
	subsd	xmm1, xmm0
	cmp	eax, 10000001
	jne	.L66
	movaps	xmm0, xmm6
	movss	DWORD PTR 32[rsp], xmm6
	movsd	QWORD PTR 160[rsp], xmm7
	movsd	QWORD PTR 96[rsp], xmm8
	movss	DWORD PTR 48[rsp], xmm2
	movsd	QWORD PTR 168[rsp], xmm3
	movss	DWORD PTR 80[rsp], xmm5
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pxor	xmm0, xmm0
	mov	eax, 1
	lea	rdi, .LC15[rip]
	cvtss2sd	xmm0, DWORD PTR 32[rsp]
	push	r8
	.cfi_def_cfa_offset 408
	push	r8
	.cfi_def_cfa_offset 416
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 80[rsp]
	call	"printf"@PLT
	movss	xmm5, DWORD PTR 96[rsp]
	movaps	xmm0, xmm5
	movss	DWORD PTR 48[rsp], xmm5
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pxor	xmm0, xmm0
	mov	eax, 1
	lea	rdi, .LC16[rip]
	cvtss2sd	xmm0, DWORD PTR 48[rsp]
	push	r9
	.cfi_def_cfa_offset 424
	push	r9
	.cfi_def_cfa_offset 432
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 176[rsp]
	call	"printf"@PLT
	movd	xmm0, ebx
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pop	r10
	.cfi_def_cfa_offset 424
	pop	r11
	.cfi_def_cfa_offset 416
	movd	xmm3, ebx
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	lea	rdi, .LC17[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, xmm3
	fstp	TBYTE PTR 144[rsp]
	call	"printf"@PLT
	movss	xmm2, DWORD PTR 64[rsp]
	movaps	xmm0, xmm2
	movss	DWORD PTR 48[rsp], xmm2
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pxor	xmm0, xmm0
	mov	eax, 1
	lea	rdi, .LC18[rip]
	cvtss2sd	xmm0, DWORD PTR 48[rsp]
	push	rbx
	.cfi_def_cfa_offset 424
	push	rbx
	.cfi_def_cfa_offset 432
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 80[rsp]
	call	"printf"@PLT
	movsd	xmm8, QWORD PTR 128[rsp]
	movapd	xmm0, xmm8
	movsd	QWORD PTR 64[rsp], xmm8
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pop	r15
	.cfi_def_cfa_offset 424
	pop	rax
	.cfi_def_cfa_offset 416
	lea	rdi, .LC19[rip]
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	movsd	xmm0, QWORD PTR 48[rsp]
	mov	eax, 1
	fstp	TBYTE PTR 128[rsp]
	call	"printf"@PLT
	movsd	xmm7, QWORD PTR 176[rsp]
	movapd	xmm0, xmm7
	movsd	QWORD PTR 48[rsp], xmm7
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	lea	rdi, .LC20[rip]
	push	rax
	.cfi_def_cfa_offset 424
	push	rax
	.cfi_def_cfa_offset 432
	movsd	xmm0, QWORD PTR 64[rsp]
	mov	eax, 1
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 128[rsp]
	call	"printf"@PLT
	movq	xmm0, rbp
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pop	rax
	.cfi_def_cfa_offset 424
	pop	rdx
	.cfi_def_cfa_offset 416
	movq	xmm0, rbp
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	lea	rdi, .LC21[rip]
	mov	eax, 1
	fstp	TBYTE PTR 96[rsp]
	call	"printf"@PLT
	movsd	xmm3, QWORD PTR 184[rsp]
	movapd	xmm0, xmm3
	movsd	QWORD PTR 48[rsp], xmm3
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	lea	rdi, .LC22[rip]
	mov	eax, 1
	fld	st(0)
	fstp	TBYTE PTR 16[rsp]
	push	rcx
	.cfi_def_cfa_offset 424
	push	rcx
	.cfi_def_cfa_offset 432
	movsd	xmm0, QWORD PTR 64[rsp]
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	pop	rsi
	.cfi_def_cfa_offset 424
	pop	rdi
	.cfi_def_cfa_offset 416
	xor	eax, eax
	fld	TBYTE PTR 80[rsp]
	lea	rdi, .LC23[rip]
	fld	TBYTE PTR 64[rsp]
	fdivp	st(1), st
	fabs
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	fld	TBYTE PTR 16[rsp]
	lea	rdi, .LC24[rip]
	xor	eax, eax
	fld	TBYTE PTR 128[rsp]
	fdivr	st(1), st
	fstp	TBYTE PTR 48[rsp]
	push	r8
	.cfi_def_cfa_offset 424
	push	r8
	.cfi_def_cfa_offset 432
	fabs
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	fld	TBYTE PTR 96[rsp]
	lea	rdi, .LC6[rip]
	fabs
	fld	TBYTE PTR 64[rsp]
	fabs
	fld	TBYTE PTR 176[rsp]
	add	rsp, 32
	.cfi_def_cfa_offset 400
	fabs
	fxch	st(2)
	fcomi	st, st(2)
	fstp	st(2)
	fld	TBYTE PTR 16[rsp]
	seta	r15b
	fabs
	fld	TBYTE PTR .LC25[rip]
	fcomip	st, st(1)
	fstp	st(0)
	fld	TBYTE PTR 128[rsp]
	seta	al
	and	r15d, eax
	fabs
	fxch	st(2)
	fcomi	st, st(2)
	fstp	st(2)
	fld	TBYTE PTR 48[rsp]
	seta	al
	and	r15d, eax
	fabs
	fld	DWORD PTR .LC26[rip]
	fdiv	st(3), st
	fxch	st(3)
	fcomip	st, st(1)
	fstp	st(0)
	fld	TBYTE PTR 96[rsp]
	seta	al
	and	r15d, eax
	fabs
	fxch	st(1)
	fcomi	st, st(1)
	fstp	st(1)
	fld	TBYTE PTR 80[rsp]
	seta	al
	and	r15d, eax
	fabs
	fxch	st(1)
	fcomi	st, st(1)
	fstp	st(1)
	fld	TBYTE PTR [rsp]
	seta	al
	and	r15d, eax
	fabs
	fxch	st(1)
	fdivrp	st(2), st
	fxch	st(1)
	fcomip	st, st(1)
	fstp	st(0)
	seta	al
	and	r15b, al
	lea	rax, .LC5[rip]
	cmovne	rdi, rax
	xor	r15d, 1
	movzx	r15d, r15b
	call	"puts"@PLT
	mov	rbp, QWORD PTR 352[rsp]
	.cfi_restore 6
	jmp	.L56
.L98:
	mov	QWORD PTR 352[rsp], rbp
	mov	QWORD PTR 360[rsp], r12
	mov	QWORD PTR 368[rsp], r13
	mov	QWORD PTR 376[rsp], r14
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	"__stack_chk_fail"@PLT
	.cfi_endproc
.LFE33:
	.size	"main", .-"main"
	.section	.rodata.str1.1
.LC35:
	.string	"float"
.LC36:
	.string	"forward"
.LC37:
	.string	"backward"
.LC38:
	.string	"pairwise"
.LC39:
	.string	"kahan"
.LC40:
	.string	"double"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	"methods", @object
	.size	"methods", 256
"methods":
	.quad	.LC35
	.quad	.LC36
	.quad	"sum_fwd_f"
	.quad	0
	.quad	.LC35
	.quad	.LC37
	.quad	"sum_bwd_f"
	.quad	0
	.quad	.LC35
	.quad	.LC38
	.quad	"sum_pair_f"
	.quad	0
	.quad	.LC35
	.quad	.LC39
	.quad	"sum_kahan_f"
	.quad	0
	.quad	.LC40
	.quad	.LC36
	.quad	0
	.quad	"sum_fwd_d"
	.quad	.LC40
	.quad	.LC37
	.quad	0
	.quad	"sum_bwd_d"
	.quad	.LC40
	.quad	.LC38
	.quad	0
	.quad	"sum_pair_d"
	.quad	.LC40
	.quad	.LC39
	.quad	0
	.quad	"sum_kahan_d"
	.local	"g_sink_d"
	.comm	"g_sink_d",8,8
	.local	"g_sink_f"
	.comm	"g_sink_f",4,4
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC1:
	.long	1065353216
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC3:
	.long	0
	.long	1072693248
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC9:
	.long	0
	.long	0
	.long	0
	.long	1073676288
	.align 16
.LC25:
	.long	984657113
	.long	-1877115657
	.long	16333
	.long	0
	.section	.rodata.cst4
	.align 4
.LC26:
	.long	1120403456
	.section	.rodata.cst8
	.align 8
.LC28:
	.long	-400107883
	.long	1041313291
	.globl	"__extenddftf2"
	.globl	"__extendsftf2"
	.globl	"__trunctfxf2"
	.globl	"__subtf3"
	.globl	"__extendxftf2"
	.globl	"__addtf3"
	.globl	"__divtf3"
	.globl	"__floatsitf"
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
