	.file	"sums.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	"sum_fwd_f", @function
"sum_fwd_f":
.LFB16:
	.cfi_startproc
	test	edi, edi
	jle	.L6
	lea	eax, -1[rdi]
	cmp	eax, 2
	jbe	.L7
	mov	edx, edi
	mov	ecx, 4
	pxor	xmm4, xmm4
	xor	eax, eax
	movdqa	xmm3, XMMWORD PTR .LC0[rip]
	movd	xmm5, ecx
	shr	edx, 2
	pshufd	xmm5, xmm5, 0
	.p2align 6
	.p2align 4
	.p2align 3
.L4:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, edx
	jne	.L4
	movaps	xmm1, xmm4
	sal	eax, 2
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	edi, eax
	je	.L1
	add	eax, 1
.L3:
	movss	xmm3, DWORD PTR .LC3[rip]
.L5:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, eax
	add	eax, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	edi, eax
	jge	.L5
	ret
	.p2align 4,,10
	.p2align 3
.L6:
	pxor	xmm0, xmm0
.L1:
	ret
.L7:
	mov	eax, 1
	pxor	xmm0, xmm0
	jmp	.L3
	.cfi_endproc
.LFE16:
	.size	"sum_fwd_f", .-"sum_fwd_f"
	.p2align 4
	.type	"sum_bwd_f", @function
"sum_bwd_f":
.LFB17:
	.cfi_startproc
	test	edi, edi
	jle	.L16
	cmp	edi, 3
	jle	.L17
	movd	xmm6, edi
	mov	edx, edi
	pcmpeqd	xmm5, xmm5
	xor	eax, eax
	pshufd	xmm3, xmm6, 0
	paddd	xmm3, XMMWORD PTR .LC5[rip]
	shr	edx, 2
	pxor	xmm4, xmm4
	pslld	xmm5, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L14:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, edx
	jne	.L14
	movaps	xmm1, xmm4
	sal	eax, 2
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	edi, eax
	je	.L11
	sub	edi, eax
.L13:
	movss	xmm3, DWORD PTR .LC3[rip]
.L15:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, edi
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	sub	edi, 1
	jne	.L15
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	pxor	xmm0, xmm0
.L11:
	ret
.L17:
	pxor	xmm0, xmm0
	jmp	.L13
	.cfi_endproc
.LFE17:
	.size	"sum_bwd_f", .-"sum_bwd_f"
	.p2align 4
	.type	"sum_kahan_f", @function
"sum_kahan_f":
.LFB20:
	.cfi_startproc
	test	edi, edi
	jle	.L25
	lea	eax, -1[rdi]
	cmp	eax, 2
	jbe	.L26
	mov	edx, edi
	mov	ecx, 4
	pxor	xmm4, xmm4
	xor	eax, eax
	movdqa	xmm3, XMMWORD PTR .LC0[rip]
	movd	xmm5, ecx
	shr	edx, 2
	pshufd	xmm5, xmm5, 0
	.p2align 6
	.p2align 4
	.p2align 3
.L23:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, edx
	jne	.L23
	movaps	xmm1, xmm4
	sal	eax, 2
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	edi, eax
	je	.L20
	add	eax, 1
.L22:
	movss	xmm3, DWORD PTR .LC3[rip]
.L24:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, eax
	add	eax, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	edi, eax
	jge	.L24
	ret
	.p2align 4,,10
	.p2align 3
.L25:
	pxor	xmm0, xmm0
.L20:
	ret
.L26:
	mov	eax, 1
	pxor	xmm0, xmm0
	jmp	.L22
	.cfi_endproc
.LFE20:
	.size	"sum_kahan_f", .-"sum_kahan_f"
	.p2align 4
	.type	"sum_fwd_d", @function
"sum_fwd_d":
.LFB21:
	.cfi_startproc
	test	edi, edi
	jle	.L34
	lea	eax, -1[rdi]
	cmp	eax, 2
	jbe	.L35
	movsd	xmm4, QWORD PTR .LC9[rip]
	mov	edx, edi
	xor	eax, eax
	pxor	xmm3, xmm3
	mov	ecx, 4
	movdqa	xmm0, XMMWORD PTR .LC0[rip]
	shr	edx, 2
	movd	xmm6, ecx
	unpcklpd	xmm4, xmm4
	pshufd	xmm6, xmm6, 0
	.p2align 6
	.p2align 4
	.p2align 3
.L32:
	movapd	xmm1, xmm4
	cvtdq2pd	xmm2, xmm0
	movapd	xmm5, xmm4
	add	eax, 1
	divpd	xmm1, xmm2
	pshufd	xmm2, xmm0, 238
	paddd	xmm0, xmm6
	cvtdq2pd	xmm2, xmm2
	divpd	xmm5, xmm2
	addpd	xmm1, xmm5
	addpd	xmm3, xmm1
	cmp	eax, edx
	jne	.L32
	movapd	xmm0, xmm3
	sal	eax, 2
	unpckhpd	xmm0, xmm3
	addpd	xmm0, xmm3
	cmp	edi, eax
	je	.L29
	add	eax, 1
.L31:
	movsd	xmm3, QWORD PTR .LC9[rip]
.L33:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, eax
	divsd	xmm1, xmm2
	add	eax, 1
	addsd	xmm0, xmm1
	cmp	edi, eax
	jge	.L33
	ret
	.p2align 4,,10
	.p2align 3
.L34:
	pxor	xmm0, xmm0
.L29:
	ret
.L35:
	mov	eax, 1
	pxor	xmm0, xmm0
	jmp	.L31
	.cfi_endproc
.LFE21:
	.size	"sum_fwd_d", .-"sum_fwd_d"
	.p2align 4
	.type	"sum_bwd_d", @function
"sum_bwd_d":
.LFB22:
	.cfi_startproc
	test	edi, edi
	jle	.L43
	cmp	edi, 3
	jle	.L44
	movsd	xmm4, QWORD PTR .LC9[rip]
	movd	xmm7, edi
	mov	edx, edi
	xor	eax, eax
	pcmpeqd	xmm6, xmm6
	pshufd	xmm0, xmm7, 0
	shr	edx, 2
	pxor	xmm3, xmm3
	paddd	xmm0, XMMWORD PTR .LC5[rip]
	pslld	xmm6, 2
	unpcklpd	xmm4, xmm4
	.p2align 6
	.p2align 4
	.p2align 3
.L41:
	movapd	xmm1, xmm4
	cvtdq2pd	xmm2, xmm0
	movapd	xmm5, xmm4
	add	eax, 1
	divpd	xmm1, xmm2
	pshufd	xmm2, xmm0, 238
	paddd	xmm0, xmm6
	cvtdq2pd	xmm2, xmm2
	divpd	xmm5, xmm2
	addpd	xmm1, xmm5
	addpd	xmm3, xmm1
	cmp	eax, edx
	jne	.L41
	movapd	xmm0, xmm3
	sal	eax, 2
	unpckhpd	xmm0, xmm3
	addpd	xmm0, xmm3
	cmp	edi, eax
	je	.L38
	sub	edi, eax
.L40:
	movsd	xmm3, QWORD PTR .LC9[rip]
.L42:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, edi
	divsd	xmm1, xmm2
	addsd	xmm0, xmm1
	sub	edi, 1
	jne	.L42
	ret
	.p2align 4,,10
	.p2align 3
.L43:
	pxor	xmm0, xmm0
.L38:
	ret
.L44:
	pxor	xmm0, xmm0
	jmp	.L40
	.cfi_endproc
.LFE22:
	.size	"sum_bwd_d", .-"sum_bwd_d"
	.p2align 4
	.type	"sum_kahan_d", @function
"sum_kahan_d":
.LFB25:
	.cfi_startproc
	test	edi, edi
	jle	.L52
	lea	eax, -1[rdi]
	cmp	eax, 2
	jbe	.L53
	movsd	xmm4, QWORD PTR .LC9[rip]
	mov	edx, edi
	xor	eax, eax
	pxor	xmm3, xmm3
	mov	ecx, 4
	movdqa	xmm0, XMMWORD PTR .LC0[rip]
	shr	edx, 2
	movd	xmm6, ecx
	unpcklpd	xmm4, xmm4
	pshufd	xmm6, xmm6, 0
	.p2align 6
	.p2align 4
	.p2align 3
.L50:
	movapd	xmm1, xmm4
	cvtdq2pd	xmm2, xmm0
	movapd	xmm5, xmm4
	add	eax, 1
	divpd	xmm1, xmm2
	pshufd	xmm2, xmm0, 238
	paddd	xmm0, xmm6
	cvtdq2pd	xmm2, xmm2
	divpd	xmm5, xmm2
	addpd	xmm1, xmm5
	addpd	xmm3, xmm1
	cmp	eax, edx
	jne	.L50
	movapd	xmm0, xmm3
	sal	eax, 2
	unpckhpd	xmm0, xmm3
	addpd	xmm0, xmm3
	cmp	edi, eax
	je	.L47
	add	eax, 1
.L49:
	movsd	xmm3, QWORD PTR .LC9[rip]
.L51:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, eax
	divsd	xmm1, xmm2
	add	eax, 1
	addsd	xmm0, xmm1
	cmp	edi, eax
	jge	.L51
	ret
	.p2align 4,,10
	.p2align 3
.L52:
	pxor	xmm0, xmm0
.L47:
	ret
.L53:
	mov	eax, 1
	pxor	xmm0, xmm0
	jmp	.L49
	.cfi_endproc
.LFE25:
	.size	"sum_kahan_d", .-"sum_kahan_d"
	.p2align 4
	.type	"pair_f", @function
"pair_f":
.LFB18:
	.cfi_startproc
	mov	eax, esi
	sub	rsp, 136
	.cfi_def_cfa_offset 144
	pxor	xmm1, xmm1
	sub	eax, edi
	mov	QWORD PTR 88[rsp], rbx
	.cfi_offset 3, -56
	mov	ebx, esi
	cmp	eax, 63
	jle	.L68
	mov	QWORD PTR 96[rsp], rbp
	.cfi_offset 6, -48
.L57:
	sar	eax
	pxor	xmm0, xmm0
	lea	ebp, [rax+rdi]
	cmp	eax, 63
	jle	.L74
	mov	QWORD PTR 104[rsp], r12
	mov	r8d, ebx
	mov	QWORD PTR 112[rsp], r13
	mov	QWORD PTR 120[rsp], r14
	mov	QWORD PTR 128[rsp], r15
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L63:
	sar	eax
	pxor	xmm2, xmm2
	mov	r9d, ebp
	lea	r12d, [rax+rdi]
	cmp	eax, 63
	jle	.L81
.L69:
	sar	eax
	pxor	xmm3, xmm3
	mov	r10d, r12d
	lea	r13d, [rax+rdi]
	cmp	eax, 63
	jle	.L88
.L76:
	sar	eax
	pxor	xmm5, xmm5
	lea	r14d, [rax+rdi]
	cmp	eax, 63
	jle	.L95
	movss	DWORD PTR 64[rsp], xmm2
	movss	DWORD PTR 68[rsp], xmm0
	movss	DWORD PTR 72[rsp], xmm3
	movss	DWORD PTR 76[rsp], xmm1
.L83:
	sar	eax
	pxor	xmm0, xmm0
	lea	r15d, [rax+rdi]
	cmp	eax, 63
	jle	.L102
	movss	DWORD PTR 60[rsp], xmm5
.L90:
	sar	eax
	pxor	xmm2, xmm2
	lea	ebx, [rax+rdi]
	cmp	eax, 63
	jle	.L109
	movss	DWORD PTR 56[rsp], xmm0
.L97:
	mov	ecx, 4
	sar	eax
	pxor	xmm3, xmm3
	movd	xmm4, ecx
	lea	ebp, [rax+rdi]
	pshufd	xmm4, xmm4, 0
	cmp	eax, 63
	jle	.L116
	mov	DWORD PTR 48[rsp], ebx
	movss	DWORD PTR 52[rsp], xmm2
.L104:
	sar	eax
	pxor	xmm1, xmm1
	lea	r12d, [rax+rdi]
	cmp	eax, 63
	jle	.L118
	mov	DWORD PTR 32[rsp], r9d
	mov	DWORD PTR 36[rsp], r10d
	mov	DWORD PTR 44[rsp], r8d
	movss	DWORD PTR 40[rsp], xmm3
	movaps	XMMWORD PTR 16[rsp], xmm4
.L111:
	sar	eax
	movss	DWORD PTR 12[rsp], xmm1
	lea	ebx, [rax+rdi]
	mov	esi, ebx
	call	"pair_f"
	movss	xmm1, DWORD PTR 12[rsp]
	lea	edi, 1[rbx]
	mov	eax, r12d
	sub	eax, edi
	addss	xmm1, xmm0
	cmp	eax, 63
	jg	.L111
	movss	xmm3, DWORD PTR 40[rsp]
	mov	r9d, DWORD PTR 32[rsp]
	lea	ecx, 1[r12]
	mov	r10d, DWORD PTR 36[rsp]
	movdqa	xmm4, XMMWORD PTR 16[rsp]
	addss	xmm3, xmm1
	mov	r8d, DWORD PTR 44[rsp]
	cmp	r12d, edi
	jl	.L119
.L118:
	mov	eax, r12d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L137
	lea	ecx, 1[r12]
	movd	xmm7, edi
	pxor	xmm6, xmm6
	xor	eax, eax
	mov	esi, ecx
	pshufd	xmm5, xmm7, 0
	paddd	xmm5, XMMWORD PTR .LC10[rip]
	sub	esi, edi
	mov	edx, esi
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L113:
	cvtdq2ps	xmm0, xmm5
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm5, xmm4
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm6, xmm2
	cmp	eax, edx
	jne	.L113
	movaps	xmm1, xmm6
	sal	eax, 2
	movhlps	xmm1, xmm6
	addps	xmm1, xmm6
	add	edi, eax
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	esi, eax
	je	.L114
.L115:
	pxor	xmm2, xmm2
	movss	xmm1, DWORD PTR .LC3[rip]
	cvtsi2ss	xmm2, edi
	add	edi, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	r12d, edi
	jge	.L115
.L114:
	addss	xmm3, xmm0
.L119:
	mov	eax, ebp
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L104
	movss	xmm2, DWORD PTR 52[rsp]
	mov	ebx, DWORD PTR 48[rsp]
	addss	xmm2, xmm3
	cmp	ebp, ecx
	jl	.L183
.L116:
	mov	eax, ebp
	sub	eax, edi
	cmp	eax, 2
	jbe	.L135
	lea	ecx, 1[rbp]
	movd	xmm7, edi
	mov	r11d, 4
	xor	eax, eax
	mov	esi, ecx
	pshufd	xmm4, xmm7, 0
	movd	xmm10, r11d
	pxor	xmm5, xmm5
	sub	esi, edi
	paddd	xmm4, XMMWORD PTR .LC10[rip]
	pshufd	xmm10, xmm10, 0
	mov	edx, esi
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L106:
	cvtdq2ps	xmm0, xmm4
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm4, xmm10
	mulps	xmm0, xmm1
	movaps	xmm3, xmm1
	addps	xmm3, xmm1
	mulps	xmm0, xmm1
	subps	xmm3, xmm0
	addps	xmm5, xmm3
	cmp	eax, edx
	jne	.L106
	movaps	xmm1, xmm5
	sal	eax, 2
	movhlps	xmm1, xmm5
	addps	xmm1, xmm5
	add	edi, eax
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	esi, eax
	je	.L107
.L105:
	movss	xmm8, DWORD PTR .LC3[rip]
.L108:
	pxor	xmm3, xmm3
	movaps	xmm1, xmm8
	cvtsi2ss	xmm3, edi
	add	edi, 1
	divss	xmm1, xmm3
	addss	xmm0, xmm1
	cmp	ebp, edi
	jge	.L108
.L107:
	addss	xmm2, xmm0
.L117:
	mov	eax, ebx
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L97
	movss	xmm0, DWORD PTR 56[rsp]
	addss	xmm0, xmm2
	cmp	ebx, ecx
	jl	.L184
.L109:
	mov	eax, ebx
	sub	eax, edi
	cmp	eax, 2
	jbe	.L133
	lea	ecx, 1[rbx]
	movd	xmm7, edi
	mov	r11d, 4
	xor	eax, eax
	mov	esi, ecx
	pshufd	xmm4, xmm7, 0
	movd	xmm10, r11d
	pxor	xmm5, xmm5
	sub	esi, edi
	paddd	xmm4, XMMWORD PTR .LC10[rip]
	pshufd	xmm10, xmm10, 0
	mov	edx, esi
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L99:
	cvtdq2ps	xmm1, xmm4
	rcpps	xmm2, xmm1
	add	eax, 1
	paddd	xmm4, xmm10
	mulps	xmm1, xmm2
	movaps	xmm3, xmm2
	addps	xmm3, xmm2
	mulps	xmm1, xmm2
	subps	xmm3, xmm1
	addps	xmm5, xmm3
	cmp	eax, edx
	jne	.L99
	movaps	xmm2, xmm5
	sal	eax, 2
	movhlps	xmm2, xmm5
	addps	xmm2, xmm5
	add	edi, eax
	movaps	xmm1, xmm2
	shufps	xmm1, xmm2, 85
	addps	xmm1, xmm2
	cmp	esi, eax
	je	.L100
.L98:
	movss	xmm8, DWORD PTR .LC3[rip]
.L101:
	pxor	xmm3, xmm3
	movaps	xmm2, xmm8
	cvtsi2ss	xmm3, edi
	add	edi, 1
	divss	xmm2, xmm3
	addss	xmm1, xmm2
	cmp	ebx, edi
	jge	.L101
.L100:
	addss	xmm0, xmm1
.L110:
	mov	eax, r15d
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L90
	movss	xmm5, DWORD PTR 60[rsp]
	addss	xmm5, xmm0
	cmp	r15d, ecx
	jl	.L185
.L102:
	mov	eax, r15d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L131
	lea	ecx, 1[r15]
	movd	xmm7, edi
	mov	ebx, 4
	xor	eax, eax
	mov	esi, ecx
	pshufd	xmm3, xmm7, 0
	movd	xmm10, ebx
	pxor	xmm4, xmm4
	sub	esi, edi
	paddd	xmm3, XMMWORD PTR .LC10[rip]
	pshufd	xmm10, xmm10, 0
	mov	edx, esi
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L92:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm10
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, edx
	jne	.L92
	movaps	xmm1, xmm4
	sal	eax, 2
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	add	edi, eax
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	esi, eax
	je	.L93
.L91:
	movss	xmm8, DWORD PTR .LC3[rip]
.L94:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm8
	cvtsi2ss	xmm2, edi
	add	edi, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	r15d, edi
	jge	.L94
.L93:
	addss	xmm5, xmm0
.L103:
	mov	eax, r14d
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L83
	movss	xmm3, DWORD PTR 72[rsp]
	movss	xmm2, DWORD PTR 64[rsp]
	lea	edx, 1[r14]
	movss	xmm0, DWORD PTR 68[rsp]
	movss	xmm1, DWORD PTR 76[rsp]
	addss	xmm3, xmm5
	cmp	r14d, ecx
	jl	.L96
.L95:
	mov	eax, r14d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L129
	lea	edx, 1[r14]
	movd	xmm7, edi
	mov	ebx, 4
	xor	eax, eax
	mov	esi, edx
	pshufd	xmm7, xmm7, 0
	movd	xmm9, ebx
	paddd	xmm7, XMMWORD PTR .LC10[rip]
	sub	esi, edi
	pxor	xmm8, xmm8
	pshufd	xmm9, xmm9, 0
	mov	ecx, esi
	shr	ecx, 2
.L85:
	cvtdq2ps	xmm4, xmm7
	rcpps	xmm5, xmm4
	add	eax, 1
	paddd	xmm7, xmm9
	mulps	xmm4, xmm5
	movaps	xmm6, xmm5
	addps	xmm6, xmm5
	mulps	xmm4, xmm5
	subps	xmm6, xmm4
	addps	xmm8, xmm6
	cmp	eax, ecx
	jne	.L85
	movaps	xmm4, xmm8
	sal	eax, 2
	movhlps	xmm4, xmm8
	addps	xmm4, xmm8
	add	edi, eax
	movaps	xmm5, xmm4
	shufps	xmm5, xmm4, 85
	addps	xmm5, xmm4
	cmp	esi, eax
	je	.L86
.L84:
	movss	xmm4, DWORD PTR .LC3[rip]
.L87:
	pxor	xmm7, xmm7
	movaps	xmm6, xmm4
	cvtsi2ss	xmm7, edi
	add	edi, 1
	divss	xmm6, xmm7
	addss	xmm5, xmm6
	cmp	edi, r14d
	jle	.L87
.L86:
	addss	xmm3, xmm5
.L96:
	mov	eax, r13d
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L76
	addss	xmm2, xmm3
	mov	r12d, r10d
	cmp	r13d, edx
	jl	.L186
.L88:
	mov	eax, r13d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L127
	lea	edx, 1[r13]
	movd	xmm7, edi
	mov	ebx, 4
	xor	ecx, ecx
	mov	esi, edx
	pshufd	xmm4, xmm7, 0
	pxor	xmm5, xmm5
	movd	xmm7, ebx
	sub	esi, edi
	paddd	xmm4, XMMWORD PTR .LC10[rip]
	pshufd	xmm7, xmm7, 0
	mov	eax, esi
	shr	eax, 2
.L78:
	cvtdq2ps	xmm3, xmm4
	rcpps	xmm6, xmm3
	add	ecx, 1
	paddd	xmm4, xmm7
	mulps	xmm3, xmm6
	movaps	xmm8, xmm6
	addps	xmm8, xmm6
	mulps	xmm3, xmm6
	movaps	xmm6, xmm8
	subps	xmm6, xmm3
	addps	xmm5, xmm6
	cmp	eax, ecx
	jne	.L78
	movaps	xmm4, xmm5
	sal	eax, 2
	movhlps	xmm4, xmm5
	addps	xmm4, xmm5
	add	edi, eax
	movaps	xmm3, xmm4
	shufps	xmm3, xmm4, 85
	addps	xmm3, xmm4
	cmp	eax, esi
	je	.L79
.L77:
	movss	xmm4, DWORD PTR .LC3[rip]
.L80:
	pxor	xmm6, xmm6
	movaps	xmm5, xmm4
	cvtsi2ss	xmm6, edi
	add	edi, 1
	divss	xmm5, xmm6
	addss	xmm3, xmm5
	cmp	r13d, edi
	jge	.L80
.L79:
	addss	xmm2, xmm3
.L89:
	mov	eax, r12d
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L69
	addss	xmm0, xmm2
	mov	ebp, r9d
	cmp	r12d, edx
	jl	.L187
.L81:
	mov	eax, r12d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L125
	lea	edx, 1[r12]
	movd	xmm7, edi
	mov	ebx, 4
	xor	eax, eax
	mov	ecx, edx
	pshufd	xmm3, xmm7, 0
	movd	xmm6, ebx
	pxor	xmm4, xmm4
	sub	ecx, edi
	paddd	xmm3, XMMWORD PTR .LC10[rip]
	pshufd	xmm6, xmm6, 0
	mov	esi, ecx
	shr	esi, 2
.L71:
	cvtdq2ps	xmm2, xmm3
	rcpps	xmm5, xmm2
	add	eax, 1
	paddd	xmm3, xmm6
	mulps	xmm2, xmm5
	movaps	xmm7, xmm5
	addps	xmm7, xmm5
	mulps	xmm2, xmm5
	subps	xmm7, xmm2
	addps	xmm4, xmm7
	cmp	eax, esi
	jne	.L71
	movaps	xmm3, xmm4
	sal	eax, 2
	movhlps	xmm3, xmm4
	addps	xmm3, xmm4
	add	edi, eax
	movaps	xmm2, xmm3
	shufps	xmm2, xmm3, 85
	addps	xmm2, xmm3
	cmp	eax, ecx
	je	.L72
.L70:
	movss	xmm3, DWORD PTR .LC3[rip]
.L73:
	pxor	xmm5, xmm5
	movaps	xmm4, xmm3
	cvtsi2ss	xmm5, edi
	add	edi, 1
	divss	xmm4, xmm5
	addss	xmm2, xmm4
	cmp	r12d, edi
	jge	.L73
.L72:
	addss	xmm0, xmm2
.L82:
	mov	eax, ebp
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L63
	addss	xmm1, xmm0
	mov	ebx, r8d
	cmp	ebp, edx
	jl	.L188
	mov	r12, QWORD PTR 104[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 112[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 120[rsp]
	.cfi_restore 14
	mov	r15, QWORD PTR 128[rsp]
	.cfi_restore 15
.L74:
	mov	eax, ebp
	sub	eax, edi
	cmp	eax, 2
	jbe	.L123
	lea	edx, 1[rbp]
	movd	xmm7, edi
	mov	QWORD PTR 120[rsp], r14
	.cfi_offset 14, -24
	xor	eax, eax
	mov	ecx, edx
	mov	r14d, 4
	pshufd	xmm2, xmm7, 0
	pxor	xmm3, xmm3
	sub	ecx, edi
	paddd	xmm2, XMMWORD PTR .LC10[rip]
	movd	xmm5, r14d
	mov	esi, ecx
	pshufd	xmm5, xmm5, 0
	shr	esi, 2
.L65:
	cvtdq2ps	xmm0, xmm2
	rcpps	xmm4, xmm0
	add	eax, 1
	paddd	xmm2, xmm5
	mulps	xmm0, xmm4
	movaps	xmm6, xmm4
	addps	xmm6, xmm4
	mulps	xmm0, xmm4
	subps	xmm6, xmm0
	addps	xmm3, xmm6
	cmp	eax, esi
	jne	.L65
	movaps	xmm2, xmm3
	sal	eax, 2
	movhlps	xmm2, xmm3
	addps	xmm2, xmm3
	movaps	xmm0, xmm2
	shufps	xmm0, xmm2, 85
	addps	xmm0, xmm2
	cmp	eax, ecx
	je	.L181
	mov	r14, QWORD PTR 120[rsp]
	.cfi_restore 14
	add	edi, eax
.L64:
	movss	xmm2, DWORD PTR .LC3[rip]
.L67:
	pxor	xmm4, xmm4
	movaps	xmm3, xmm2
	cvtsi2ss	xmm4, edi
	add	edi, 1
	divss	xmm3, xmm4
	addss	xmm0, xmm3
	cmp	ebp, edi
	jge	.L67
.L66:
	addss	xmm1, xmm0
.L75:
	mov	eax, ebx
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L57
	mov	rbp, QWORD PTR 96[rsp]
	.cfi_restore 6
.L68:
	cmp	ebx, edi
	jl	.L56
	mov	eax, ebx
	sub	eax, edi
	cmp	eax, 2
	jbe	.L121
	lea	edx, 1[rbx]
	movd	xmm7, edi
	mov	esi, 4
	xor	ecx, ecx
	sub	edx, edi
	pshufd	xmm2, xmm7, 0
	movd	xmm5, esi
	pxor	xmm3, xmm3
	mov	eax, edx
	paddd	xmm2, XMMWORD PTR .LC10[rip]
	pshufd	xmm5, xmm5, 0
	shr	eax, 2
.L60:
	cvtdq2ps	xmm0, xmm2
	rcpps	xmm4, xmm0
	add	ecx, 1
	paddd	xmm2, xmm5
	mulps	xmm0, xmm4
	movaps	xmm6, xmm4
	addps	xmm6, xmm4
	mulps	xmm0, xmm4
	subps	xmm6, xmm0
	addps	xmm3, xmm6
	cmp	eax, ecx
	jne	.L60
	movaps	xmm2, xmm3
	sal	eax, 2
	movhlps	xmm2, xmm3
	addps	xmm2, xmm3
	add	edi, eax
	movaps	xmm0, xmm2
	shufps	xmm0, xmm2, 85
	addps	xmm0, xmm2
	cmp	eax, edx
	je	.L61
.L59:
	movss	xmm2, DWORD PTR .LC3[rip]
.L62:
	pxor	xmm4, xmm4
	movaps	xmm3, xmm2
	cvtsi2ss	xmm4, edi
	add	edi, 1
	divss	xmm3, xmm4
	addss	xmm0, xmm3
	cmp	ebx, edi
	jge	.L62
.L61:
	addss	xmm1, xmm0
.L56:
	mov	rbx, QWORD PTR 88[rsp]
	movaps	xmm0, xmm1
	add	rsp, 136
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L137:
	.cfi_def_cfa_offset 144
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	pxor	xmm0, xmm0
	lea	ecx, 1[r12]
	jmp	.L115
.L183:
	lea	ecx, 1[rbp]
	jmp	.L117
.L135:
	pxor	xmm0, xmm0
	lea	ecx, 1[rbp]
	jmp	.L105
.L184:
	lea	ecx, 1[rbx]
	jmp	.L110
.L133:
	pxor	xmm1, xmm1
	lea	ecx, 1[rbx]
	jmp	.L98
.L131:
	pxor	xmm0, xmm0
	lea	ecx, 1[r15]
	jmp	.L91
.L185:
	lea	ecx, 1[r15]
	jmp	.L103
.L129:
	pxor	xmm5, xmm5
	lea	edx, 1[r14]
	jmp	.L84
.L181:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	mov	r14, QWORD PTR 120[rsp]
	.cfi_restore 14
	jmp	.L66
.L127:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	pxor	xmm3, xmm3
	lea	edx, 1[r13]
	jmp	.L77
.L186:
	lea	edx, 1[r13]
	jmp	.L89
.L125:
	pxor	xmm2, xmm2
	lea	edx, 1[r12]
	jmp	.L70
.L187:
	lea	edx, 1[r12]
	jmp	.L82
.L188:
	mov	r12, QWORD PTR 104[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 112[rsp]
	.cfi_restore 13
	lea	edx, 1[rbp]
	mov	r14, QWORD PTR 120[rsp]
	.cfi_restore 14
	mov	r15, QWORD PTR 128[rsp]
	.cfi_restore 15
	jmp	.L75
.L123:
	pxor	xmm0, xmm0
	lea	edx, 1[rbp]
	jmp	.L64
.L121:
	.cfi_restore 6
	pxor	xmm0, xmm0
	jmp	.L59
	.cfi_endproc
.LFE18:
	.size	"pair_f", .-"pair_f"
	.p2align 4
	.type	"sum_pair_f", @function
"sum_pair_f":
.LFB19:
	.cfi_startproc
	pxor	xmm11, xmm11
	test	edi, edi
	jg	.L208
	movaps	xmm0, xmm11
	ret
	.p2align 4,,10
	.p2align 3
.L208:
	sub	rsp, 24
	.cfi_def_cfa_offset 32
	lea	eax, -1[rdi]
	mov	QWORD PTR 16[rsp], rbp
	.cfi_offset 6, -16
	mov	ebp, edi
	cmp	eax, 63
	jle	.L199
	mov	QWORD PTR 8[rsp], rbx
	.cfi_offset 3, -24
	mov	edi, 1
.L192:
	sar	eax
	lea	ebx, [rax+rdi]
	mov	esi, ebx
	call	"pair_f"
	lea	edi, 1[rbx]
	mov	eax, ebp
	sub	eax, edi
	addss	xmm11, xmm0
	cmp	eax, 63
	jg	.L192
	mov	rbx, QWORD PTR 8[rsp]
	.cfi_restore 3
	cmp	ebp, edi
	jl	.L189
.L191:
	mov	eax, ebp
	sub	eax, edi
	cmp	eax, 2
	jbe	.L200
	cmp	ebp, edi
	jl	.L200
	lea	ecx, 1[rbp]
	movd	xmm6, edi
	pxor	xmm4, xmm4
	mov	eax, 1
	sub	ecx, edi
	cmp	ebp, edi
	mov	esi, 4
	pshufd	xmm3, xmm6, 0
	cmovl	ecx, eax
	paddd	xmm3, XMMWORD PTR .LC10[rip]
	movd	xmm5, esi
	xor	eax, eax
	pshufd	xmm5, xmm5, 0
	mov	edx, ecx
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L194:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, edx
	jne	.L194
	movaps	xmm1, xmm4
	sal	eax, 2
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	add	edi, eax
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	ecx, eax
	je	.L195
.L193:
	movss	xmm3, DWORD PTR .LC3[rip]
.L196:
	pxor	xmm2, xmm2
	movaps	xmm1, xmm3
	cvtsi2ss	xmm2, edi
	add	edi, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	ebp, edi
	jge	.L196
.L195:
	addss	xmm11, xmm0
.L189:
	mov	rbp, QWORD PTR 16[rsp]
	movaps	xmm0, xmm11
	add	rsp, 24
	.cfi_remember_state
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L199:
	.cfi_restore_state
	mov	edi, 1
	jmp	.L191
	.p2align 4,,10
	.p2align 3
.L200:
	pxor	xmm0, xmm0
	jmp	.L193
	.cfi_endproc
.LFE19:
	.size	"sum_pair_f", .-"sum_pair_f"
	.p2align 4
	.type	"pair_d", @function
"pair_d":
.LFB23:
	.cfi_startproc
	mov	eax, esi
	sub	rsp, 152
	.cfi_def_cfa_offset 160
	pxor	xmm1, xmm1
	sub	eax, edi
	mov	QWORD PTR 104[rsp], rbx
	.cfi_offset 3, -56
	mov	ebx, esi
	cmp	eax, 63
	jle	.L221
	movsd	xmm4, QWORD PTR .LC9[rip]
	mov	QWORD PTR 112[rsp], rbp
	unpcklpd	xmm4, xmm4
	.cfi_offset 6, -48
.L210:
	sar	eax
	pxor	xmm3, xmm3
	lea	ebp, [rax+rdi]
	cmp	eax, 63
	jle	.L227
	mov	QWORD PTR 120[rsp], r12
	mov	r8d, ebx
	.cfi_offset 12, -40
.L216:
	sar	eax
	pxor	xmm5, xmm5
	lea	r12d, [rax+rdi]
	cmp	eax, 63
	jle	.L234
	mov	QWORD PTR 128[rsp], r13
	mov	QWORD PTR 136[rsp], r14
	mov	QWORD PTR 144[rsp], r15
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L222:
	sar	eax
	pxor	xmm6, xmm6
	mov	r9d, r12d
	lea	r13d, [rax+rdi]
	cmp	eax, 63
	jle	.L241
.L229:
	sar	eax
	pxor	xmm7, xmm7
	lea	r14d, [rax+rdi]
	cmp	eax, 63
	jle	.L248
	mov	DWORD PTR 60[rsp], r13d
	movsd	QWORD PTR 64[rsp], xmm3
	movsd	QWORD PTR 72[rsp], xmm5
	movsd	QWORD PTR 80[rsp], xmm6
	movsd	QWORD PTR 88[rsp], xmm1
.L236:
	sar	eax
	pxor	xmm1, xmm1
	lea	r15d, [rax+rdi]
	cmp	eax, 63
	jle	.L255
	movsd	QWORD PTR 48[rsp], xmm7
.L243:
	sar	eax
	pxor	xmm2, xmm2
	lea	ebx, [rax+rdi]
	cmp	eax, 63
	jle	.L262
	mov	r11d, ebp
	movsd	QWORD PTR 40[rsp], xmm1
.L250:
	sar	eax
	pxor	xmm3, xmm3
	lea	r12d, [rax+rdi]
	cmp	eax, 63
	jle	.L269
	mov	DWORD PTR 56[rsp], ebx
	mov	ebp, 4
	movsd	QWORD PTR 32[rsp], xmm2
.L257:
	sar	eax
	pxor	xmm1, xmm1
	lea	r13d, [rax+rdi]
	cmp	eax, 63
	jle	.L271
	mov	DWORD PTR 12[rsp], r11d
	mov	DWORD PTR 24[rsp], r9d
	mov	DWORD PTR 28[rsp], r8d
	movsd	QWORD PTR 16[rsp], xmm3
.L264:
	sar	eax
	movsd	QWORD PTR [rsp], xmm1
	lea	ebx, [rax+rdi]
	mov	esi, ebx
	call	"pair_d"
	lea	edi, 1[rbx]
	mov	eax, r13d
	movsd	xmm1, QWORD PTR [rsp]
	sub	eax, edi
	movapd	xmm4, XMMWORD PTR .LC8[rip]
	cmp	eax, 63
	addsd	xmm1, xmm0
	jg	.L264
	movsd	xmm3, QWORD PTR 16[rsp]
	mov	r11d, DWORD PTR 12[rsp]
	lea	edx, 1[r13]
	mov	r9d, DWORD PTR 24[rsp]
	mov	r8d, DWORD PTR 28[rsp]
	addsd	xmm3, xmm1
	cmp	r13d, edi
	jl	.L272
.L271:
	mov	eax, r13d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L290
	lea	edx, 1[r13]
	movd	xmm5, edi
	movd	xmm7, ebp
	xor	eax, eax
	mov	ecx, edx
	pshufd	xmm0, xmm5, 0
	mov	ebx, r11d
	pxor	xmm5, xmm5
	sub	ecx, edi
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	pshufd	xmm7, xmm7, 0
	mov	esi, ecx
	shr	esi, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L266:
	movapd	xmm1, xmm4
	cvtdq2pd	xmm2, xmm0
	movapd	xmm6, xmm4
	add	eax, 1
	divpd	xmm1, xmm2
	pshufd	xmm2, xmm0, 238
	paddd	xmm0, xmm7
	cvtdq2pd	xmm2, xmm2
	divpd	xmm6, xmm2
	addpd	xmm1, xmm6
	addpd	xmm5, xmm1
	cmp	eax, esi
	jne	.L266
	movapd	xmm0, xmm5
	sal	eax, 2
	mov	r11d, ebx
	unpckhpd	xmm0, xmm5
	addpd	xmm0, xmm5
	cmp	ecx, eax
	je	.L267
	add	edi, eax
	mov	eax, ebx
.L268:
	movsd	xmm1, QWORD PTR .LC9[rip]
	pxor	xmm2, xmm2
	cvtsi2sd	xmm2, edi
	add	edi, 1
	divsd	xmm1, xmm2
	addsd	xmm0, xmm1
	cmp	r13d, edi
	jge	.L268
	mov	r11d, eax
.L267:
	addsd	xmm3, xmm0
.L272:
	mov	eax, r12d
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L257
	movsd	xmm2, QWORD PTR 32[rsp]
	mov	ebx, DWORD PTR 56[rsp]
	lea	ecx, 1[r12]
	addsd	xmm2, xmm3
	cmp	r12d, edx
	jl	.L270
.L269:
	mov	eax, r12d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L288
	lea	ecx, 1[r12]
	movd	xmm5, edi
	xor	eax, eax
	mov	ebp, r11d
	mov	esi, ecx
	movsd	xmm6, QWORD PTR .LC9[rip]
	pshufd	xmm0, xmm5, 0
	pxor	xmm5, xmm5
	sub	esi, edi
	mov	r10d, 4
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	mov	edx, esi
	movd	xmm11, r10d
	unpcklpd	xmm6, xmm6
	shr	edx, 2
	pshufd	xmm11, xmm11, 0
	.p2align 6
	.p2align 4
	.p2align 3
.L259:
	movapd	xmm1, xmm6
	cvtdq2pd	xmm3, xmm0
	movapd	xmm7, xmm6
	add	eax, 1
	divpd	xmm1, xmm3
	pshufd	xmm3, xmm0, 238
	paddd	xmm0, xmm11
	cvtdq2pd	xmm3, xmm3
	divpd	xmm7, xmm3
	addpd	xmm1, xmm7
	addpd	xmm5, xmm1
	cmp	eax, edx
	jne	.L259
	movapd	xmm0, xmm5
	sal	eax, 2
	mov	r11d, ebp
	unpckhpd	xmm0, xmm5
	add	edi, eax
	addpd	xmm0, xmm5
	cmp	esi, eax
	je	.L260
.L258:
	movsd	xmm9, QWORD PTR .LC9[rip]
	mov	ebp, r11d
.L261:
	pxor	xmm3, xmm3
	movapd	xmm1, xmm9
	cvtsi2sd	xmm3, edi
	divsd	xmm1, xmm3
	add	edi, 1
	addsd	xmm0, xmm1
	cmp	r12d, edi
	jge	.L261
	mov	r11d, ebp
.L260:
	addsd	xmm2, xmm0
.L270:
	mov	eax, ebx
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L250
	movsd	xmm1, QWORD PTR 40[rsp]
	mov	ebp, r11d
	addsd	xmm1, xmm2
	cmp	ebx, ecx
	jl	.L335
.L262:
	mov	eax, ebx
	sub	eax, edi
	cmp	eax, 2
	jbe	.L286
	lea	ecx, 1[rbx]
	movd	xmm5, edi
	mov	r11d, 4
	xor	eax, eax
	mov	esi, ecx
	pshufd	xmm0, xmm5, 0
	movd	xmm12, r11d
	movsd	xmm6, QWORD PTR .LC9[rip]
	sub	esi, edi
	pxor	xmm5, xmm5
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	pshufd	xmm12, xmm12, 0
	mov	edx, esi
	unpcklpd	xmm6, xmm6
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L252:
	movapd	xmm2, xmm6
	cvtdq2pd	xmm3, xmm0
	movapd	xmm7, xmm6
	add	eax, 1
	divpd	xmm2, xmm3
	pshufd	xmm3, xmm0, 238
	paddd	xmm0, xmm12
	cvtdq2pd	xmm3, xmm3
	divpd	xmm7, xmm3
	addpd	xmm2, xmm7
	addpd	xmm5, xmm2
	cmp	eax, edx
	jne	.L252
	movapd	xmm0, xmm5
	sal	eax, 2
	unpckhpd	xmm0, xmm5
	add	edi, eax
	addpd	xmm0, xmm5
	cmp	esi, eax
	je	.L253
.L251:
	movsd	xmm9, QWORD PTR .LC9[rip]
.L254:
	pxor	xmm3, xmm3
	movapd	xmm2, xmm9
	cvtsi2sd	xmm3, edi
	divsd	xmm2, xmm3
	add	edi, 1
	addsd	xmm0, xmm2
	cmp	ebx, edi
	jge	.L254
.L253:
	addsd	xmm1, xmm0
.L263:
	mov	eax, r15d
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L243
	movsd	xmm7, QWORD PTR 48[rsp]
	addsd	xmm7, xmm1
	cmp	r15d, ecx
	jl	.L336
.L255:
	mov	eax, r15d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L284
	lea	ecx, 1[r15]
	movd	xmm5, edi
	mov	ebx, 4
	xor	eax, eax
	mov	esi, ecx
	pshufd	xmm0, xmm5, 0
	movd	xmm12, ebx
	pxor	xmm3, xmm3
	movsd	xmm5, QWORD PTR .LC9[rip]
	sub	esi, edi
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	pshufd	xmm12, xmm12, 0
	mov	edx, esi
	shr	edx, 2
	unpcklpd	xmm5, xmm5
	.p2align 6
	.p2align 4
	.p2align 3
.L245:
	movapd	xmm1, xmm5
	cvtdq2pd	xmm2, xmm0
	movapd	xmm6, xmm5
	add	eax, 1
	divpd	xmm1, xmm2
	pshufd	xmm2, xmm0, 238
	paddd	xmm0, xmm12
	cvtdq2pd	xmm2, xmm2
	divpd	xmm6, xmm2
	addpd	xmm1, xmm6
	addpd	xmm3, xmm1
	cmp	eax, edx
	jne	.L245
	movapd	xmm0, xmm3
	sal	eax, 2
	unpckhpd	xmm0, xmm3
	add	edi, eax
	addpd	xmm0, xmm3
	cmp	esi, eax
	je	.L246
.L244:
	movsd	xmm9, QWORD PTR .LC9[rip]
.L247:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm9
	cvtsi2sd	xmm2, edi
	divsd	xmm1, xmm2
	add	edi, 1
	addsd	xmm0, xmm1
	cmp	r15d, edi
	jge	.L247
.L246:
	addsd	xmm7, xmm0
.L256:
	mov	eax, r14d
	mov	edi, ecx
	sub	eax, ecx
	cmp	eax, 63
	jg	.L236
	movsd	xmm6, QWORD PTR 80[rsp]
	mov	r13d, DWORD PTR 60[rsp]
	lea	edx, 1[r14]
	movsd	xmm3, QWORD PTR 64[rsp]
	movsd	xmm5, QWORD PTR 72[rsp]
	addsd	xmm6, xmm7
	movsd	xmm1, QWORD PTR 88[rsp]
	cmp	r14d, ecx
	jl	.L249
.L248:
	mov	eax, r14d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L282
	lea	edx, 1[r14]
	movd	xmm7, edi
	mov	ebx, 4
	xor	eax, eax
	mov	esi, edx
	pshufd	xmm0, xmm7, 0
	movd	xmm11, ebx
	movsd	xmm9, QWORD PTR .LC9[rip]
	sub	esi, edi
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	pxor	xmm8, xmm8
	pshufd	xmm11, xmm11, 0
	mov	ecx, esi
	unpcklpd	xmm9, xmm9
	shr	ecx, 2
.L238:
	movapd	xmm2, xmm9
	cvtdq2pd	xmm7, xmm0
	movapd	xmm10, xmm9
	add	eax, 1
	divpd	xmm2, xmm7
	pshufd	xmm7, xmm0, 238
	paddd	xmm0, xmm11
	cvtdq2pd	xmm7, xmm7
	divpd	xmm10, xmm7
	addpd	xmm2, xmm10
	addpd	xmm8, xmm2
	cmp	eax, ecx
	jne	.L238
	movapd	xmm0, xmm8
	sal	eax, 2
	unpckhpd	xmm0, xmm8
	add	edi, eax
	addpd	xmm0, xmm8
	cmp	esi, eax
	je	.L239
.L237:
	movsd	xmm2, QWORD PTR .LC9[rip]
.L240:
	pxor	xmm8, xmm8
	movapd	xmm7, xmm2
	cvtsi2sd	xmm8, edi
	divsd	xmm7, xmm8
	add	edi, 1
	addsd	xmm0, xmm7
	cmp	r14d, edi
	jge	.L240
.L239:
	addsd	xmm6, xmm0
.L249:
	mov	eax, r13d
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L229
	addsd	xmm5, xmm6
	mov	r12d, r9d
	cmp	r13d, edx
	jl	.L337
.L241:
	mov	eax, r13d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L280
	lea	edx, 1[r13]
	movd	xmm7, edi
	mov	ebx, 4
	xor	ecx, ecx
	mov	esi, edx
	pshufd	xmm0, xmm7, 0
	movd	xmm6, ebx
	pxor	xmm2, xmm2
	movsd	xmm9, QWORD PTR .LC9[rip]
	sub	esi, edi
	pshufd	xmm6, xmm6, 0
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	mov	eax, esi
	shr	eax, 2
	unpcklpd	xmm9, xmm9
.L231:
	movapd	xmm7, xmm9
	cvtdq2pd	xmm8, xmm0
	movapd	xmm10, xmm9
	add	ecx, 1
	divpd	xmm7, xmm8
	pshufd	xmm8, xmm0, 238
	paddd	xmm0, xmm6
	cvtdq2pd	xmm8, xmm8
	divpd	xmm10, xmm8
	addpd	xmm7, xmm10
	addpd	xmm2, xmm7
	cmp	eax, ecx
	jne	.L231
	movapd	xmm0, xmm2
	sal	eax, 2
	unpckhpd	xmm0, xmm2
	add	edi, eax
	addpd	xmm0, xmm2
	cmp	esi, eax
	je	.L232
.L230:
	movsd	xmm2, QWORD PTR .LC9[rip]
.L233:
	pxor	xmm7, xmm7
	movapd	xmm6, xmm2
	cvtsi2sd	xmm7, edi
	divsd	xmm6, xmm7
	add	edi, 1
	addsd	xmm0, xmm6
	cmp	edi, r13d
	jle	.L233
.L232:
	addsd	xmm5, xmm0
.L242:
	mov	eax, r12d
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L222
	addsd	xmm3, xmm5
	cmp	r12d, edx
	jl	.L338
	mov	r13, QWORD PTR 128[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 136[rsp]
	.cfi_restore 14
	mov	r15, QWORD PTR 144[rsp]
	.cfi_restore 15
.L234:
	mov	eax, r12d
	sub	eax, edi
	cmp	eax, 2
	jbe	.L278
	lea	edx, 1[r12]
	movd	xmm5, edi
	mov	ebx, 4
	xor	eax, eax
	mov	ecx, edx
	pshufd	xmm0, xmm5, 0
	pxor	xmm2, xmm2
	movsd	xmm8, QWORD PTR .LC9[rip]
	sub	ecx, edi
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	movd	xmm5, ebx
	mov	esi, ecx
	unpcklpd	xmm8, xmm8
	pshufd	xmm5, xmm5, 0
	shr	esi, 2
.L224:
	pshufd	xmm7, xmm0, 238
	movapd	xmm6, xmm8
	cvtdq2pd	xmm9, xmm0
	add	eax, 1
	cvtdq2pd	xmm7, xmm7
	divpd	xmm6, xmm7
	movapd	xmm7, xmm8
	paddd	xmm0, xmm5
	divpd	xmm7, xmm9
	addpd	xmm6, xmm7
	addpd	xmm2, xmm6
	cmp	eax, esi
	jne	.L224
	movapd	xmm0, xmm2
	sal	eax, 2
	unpckhpd	xmm0, xmm2
	add	edi, eax
	addpd	xmm0, xmm2
	cmp	eax, ecx
	je	.L225
.L223:
	movsd	xmm2, QWORD PTR .LC9[rip]
.L226:
	pxor	xmm6, xmm6
	movapd	xmm5, xmm2
	cvtsi2sd	xmm6, edi
	divsd	xmm5, xmm6
	add	edi, 1
	addsd	xmm0, xmm5
	cmp	r12d, edi
	jge	.L226
.L225:
	addsd	xmm3, xmm0
.L235:
	mov	eax, ebp
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L216
	addsd	xmm1, xmm3
	mov	ebx, r8d
	cmp	ebp, edx
	jl	.L339
	mov	r12, QWORD PTR 120[rsp]
	.cfi_restore 12
.L227:
	mov	eax, ebp
	sub	eax, edi
	cmp	eax, 2
	jbe	.L276
	lea	edx, 1[rbp]
	movd	xmm5, edi
	mov	r11d, 4
	xor	eax, eax
	mov	ecx, edx
	pshufd	xmm0, xmm5, 0
	movd	xmm3, r11d
	movsd	xmm7, QWORD PTR .LC9[rip]
	sub	ecx, edi
	pxor	xmm2, xmm2
	pshufd	xmm3, xmm3, 0
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	mov	esi, ecx
	unpcklpd	xmm7, xmm7
	shr	esi, 2
.L218:
	pshufd	xmm6, xmm0, 238
	movapd	xmm5, xmm7
	cvtdq2pd	xmm8, xmm0
	add	eax, 1
	cvtdq2pd	xmm6, xmm6
	divpd	xmm5, xmm6
	movapd	xmm6, xmm7
	paddd	xmm0, xmm3
	divpd	xmm6, xmm8
	addpd	xmm5, xmm6
	addpd	xmm2, xmm5
	cmp	eax, esi
	jne	.L218
	movapd	xmm0, xmm2
	sal	eax, 2
	unpckhpd	xmm0, xmm2
	add	edi, eax
	addpd	xmm0, xmm2
	cmp	eax, ecx
	je	.L219
.L217:
	movsd	xmm2, QWORD PTR .LC9[rip]
.L220:
	pxor	xmm5, xmm5
	movapd	xmm3, xmm2
	cvtsi2sd	xmm5, edi
	divsd	xmm3, xmm5
	add	edi, 1
	addsd	xmm0, xmm3
	cmp	ebp, edi
	jge	.L220
.L219:
	addsd	xmm1, xmm0
.L228:
	mov	eax, ebx
	mov	edi, edx
	sub	eax, edx
	cmp	eax, 63
	jg	.L210
	mov	rbp, QWORD PTR 112[rsp]
	.cfi_restore 6
.L221:
	cmp	ebx, edi
	jl	.L209
	mov	eax, ebx
	sub	eax, edi
	cmp	eax, 2
	jbe	.L274
	lea	edx, 1[rbx]
	movd	xmm5, edi
	mov	esi, 4
	xor	ecx, ecx
	sub	edx, edi
	movsd	xmm6, QWORD PTR .LC9[rip]
	movd	xmm3, esi
	pxor	xmm2, xmm2
	mov	eax, edx
	pshufd	xmm0, xmm5, 0
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	pshufd	xmm3, xmm3, 0
	shr	eax, 2
	unpcklpd	xmm6, xmm6
.L213:
	pshufd	xmm5, xmm0, 238
	movapd	xmm4, xmm6
	cvtdq2pd	xmm7, xmm0
	add	ecx, 1
	cvtdq2pd	xmm5, xmm5
	divpd	xmm4, xmm5
	movapd	xmm5, xmm6
	paddd	xmm0, xmm3
	divpd	xmm5, xmm7
	addpd	xmm4, xmm5
	addpd	xmm2, xmm4
	cmp	eax, ecx
	jne	.L213
	movapd	xmm0, xmm2
	sal	eax, 2
	unpckhpd	xmm0, xmm2
	add	edi, eax
	addpd	xmm0, xmm2
	cmp	eax, edx
	je	.L214
.L212:
	movsd	xmm2, QWORD PTR .LC9[rip]
.L215:
	pxor	xmm4, xmm4
	movapd	xmm3, xmm2
	cvtsi2sd	xmm4, edi
	divsd	xmm3, xmm4
	add	edi, 1
	addsd	xmm0, xmm3
	cmp	ebx, edi
	jge	.L215
.L214:
	addsd	xmm1, xmm0
.L209:
	mov	rbx, QWORD PTR 104[rsp]
	movapd	xmm0, xmm1
	add	rsp, 152
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L290:
	.cfi_def_cfa_offset 160
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	pxor	xmm0, xmm0
	lea	edx, 1[r13]
	mov	eax, r11d
	jmp	.L268
.L288:
	pxor	xmm0, xmm0
	lea	ecx, 1[r12]
	jmp	.L258
.L335:
	lea	ecx, 1[rbx]
	jmp	.L263
.L286:
	pxor	xmm0, xmm0
	lea	ecx, 1[rbx]
	jmp	.L251
.L284:
	pxor	xmm0, xmm0
	lea	ecx, 1[r15]
	jmp	.L244
.L336:
	lea	ecx, 1[r15]
	jmp	.L256
.L282:
	pxor	xmm0, xmm0
	lea	edx, 1[r14]
	jmp	.L237
.L278:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	pxor	xmm0, xmm0
	lea	edx, 1[r12]
	jmp	.L223
.L338:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	mov	r13, QWORD PTR 128[rsp]
	.cfi_remember_state
	.cfi_restore 13
	mov	r14, QWORD PTR 136[rsp]
	.cfi_restore 14
	lea	edx, 1[r12]
	mov	r15, QWORD PTR 144[rsp]
	.cfi_restore 15
	jmp	.L235
.L280:
	.cfi_restore_state
	pxor	xmm0, xmm0
	lea	edx, 1[r13]
	jmp	.L230
.L337:
	lea	edx, 1[r13]
	jmp	.L242
.L339:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	mov	r12, QWORD PTR 120[rsp]
	.cfi_restore 12
	lea	edx, 1[rbp]
	jmp	.L228
.L276:
	pxor	xmm0, xmm0
	lea	edx, 1[rbp]
	jmp	.L217
.L274:
	.cfi_restore 6
	pxor	xmm0, xmm0
	jmp	.L212
	.cfi_endproc
.LFE23:
	.size	"pair_d", .-"pair_d"
	.p2align 4
	.type	"sum_pair_d", @function
"sum_pair_d":
.LFB24:
	.cfi_startproc
	pxor	xmm13, xmm13
	test	edi, edi
	jg	.L359
	movapd	xmm0, xmm13
	ret
	.p2align 4,,10
	.p2align 3
.L359:
	sub	rsp, 24
	.cfi_def_cfa_offset 32
	lea	eax, -1[rdi]
	mov	QWORD PTR 16[rsp], rbp
	.cfi_offset 6, -16
	mov	ebp, edi
	cmp	eax, 63
	jle	.L350
	mov	QWORD PTR 8[rsp], rbx
	.cfi_offset 3, -24
	mov	edi, 1
.L343:
	sar	eax
	lea	ebx, [rax+rdi]
	mov	esi, ebx
	call	"pair_d"
	lea	edi, 1[rbx]
	mov	eax, ebp
	sub	eax, edi
	addsd	xmm13, xmm0
	cmp	eax, 63
	jg	.L343
	mov	rbx, QWORD PTR 8[rsp]
	.cfi_restore 3
	cmp	ebp, edi
	jl	.L340
.L342:
	mov	eax, ebp
	sub	eax, edi
	cmp	eax, 2
	jbe	.L351
	cmp	ebp, edi
	jl	.L351
	lea	ecx, 1[rbp]
	movd	xmm7, edi
	pxor	xmm3, xmm3
	mov	eax, 1
	sub	ecx, edi
	cmp	ebp, edi
	mov	esi, 4
	movsd	xmm4, QWORD PTR .LC9[rip]
	cmovl	ecx, eax
	pshufd	xmm0, xmm7, 0
	movd	xmm6, esi
	xor	eax, eax
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	unpcklpd	xmm4, xmm4
	pshufd	xmm6, xmm6, 0
	mov	edx, ecx
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L345:
	movapd	xmm1, xmm4
	cvtdq2pd	xmm2, xmm0
	movapd	xmm5, xmm4
	add	eax, 1
	divpd	xmm1, xmm2
	pshufd	xmm2, xmm0, 238
	paddd	xmm0, xmm6
	cvtdq2pd	xmm2, xmm2
	divpd	xmm5, xmm2
	addpd	xmm1, xmm5
	addpd	xmm3, xmm1
	cmp	eax, edx
	jne	.L345
	movapd	xmm0, xmm3
	sal	eax, 2
	unpckhpd	xmm0, xmm3
	add	edi, eax
	addpd	xmm0, xmm3
	cmp	ecx, eax
	je	.L346
.L344:
	movsd	xmm3, QWORD PTR .LC9[rip]
.L347:
	pxor	xmm2, xmm2
	movapd	xmm1, xmm3
	cvtsi2sd	xmm2, edi
	divsd	xmm1, xmm2
	add	edi, 1
	addsd	xmm0, xmm1
	cmp	ebp, edi
	jge	.L347
.L346:
	addsd	xmm13, xmm0
.L340:
	mov	rbp, QWORD PTR 16[rsp]
	movapd	xmm0, xmm13
	add	rsp, 24
	.cfi_remember_state
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L350:
	.cfi_restore_state
	mov	edi, 1
	jmp	.L342
	.p2align 4,,10
	.p2align 3
.L351:
	pxor	xmm0, xmm0
	jmp	.L344
	.cfi_endproc
.LFE24:
	.size	"sum_pair_d", .-"sum_pair_d"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC13:
	.string	"PASS"
.LC14:
	.string	"FAIL"
.LC15:
	.string	"check"
.LC18:
	.string	"%.36Qe"
.LC19:
	.string	"# sums: n=%d\n"
.LC20:
	.string	"ref_ld = %.21Lg\n"
.LC21:
	.string	"ref_q  = %s\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC22:
	.base64	"cmVmX2xkIC0gcmVmX3EgPSAlKy4zTGUgKNC+0YLQvS4gJSsuM0xlKQoA"
	.align 8
.LC23:
	.string	"float  forward  %.9g  rel %+.6Le\n"
	.align 8
.LC24:
	.string	"float  backward %.9g  rel %+.6Le\n"
	.align 8
.LC25:
	.string	"float  pairwise %.9g  rel %+.6Le\n"
	.align 8
.LC26:
	.string	"float  kahan    %.9g  rel %+.6Le\n"
	.align 8
.LC27:
	.string	"double forward  %.17g  rel %+.6Le\n"
	.align 8
.LC28:
	.string	"double backward %.17g  rel %+.6Le\n"
	.align 8
.LC29:
	.string	"double pairwise %.17g  rel %+.6Le\n"
	.align 8
.LC30:
	.string	"double kahan    %.17g  rel %+.6Le\n"
	.align 8
.LC31:
	.string	"ratio |forward/kahan| float  = %.3Le\n"
	.align 8
.LC32:
	.string	"ratio |forward/kahan| double = %.3Le\n"
	.section	.rodata.str1.1
.LC35:
	.string	"bench"
.LC37:
	.string	"fast"
.LC38:
	.string	"%s,%s,%s,%d,%.6f,%.9g,%+.6Le\n"
	.section	.rodata.str1.8
	.align 8
.LC39:
	.string	"%s,%s,%s,%d,%.6f,%.17g,%+.6Le\n"
	.section	.rodata.str1.1
.LC40:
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
	jle	.L361
	mov	QWORD PTR 352[rsp], rbp
	.cfi_offset 6, -48
	mov	rbp, QWORD PTR 8[rbx]
	lea	rsi, .LC15[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	test	eax, eax
	je	.L424
	lea	rsi, .LC35[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	je	.L425
	mov	rbp, QWORD PTR 352[rsp]
	.cfi_restore 6
.L361:
	mov	rdx, QWORD PTR [rbx]
	mov	rdi, QWORD PTR "stderr"[rip]
	xor	eax, eax
	mov	r15d, 2
	lea	rsi, .LC40[rip]
	call	"fprintf"@PLT
.L360:
	mov	rax, QWORD PTR 328[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L426
	mov	eax, r15d
	mov	rbx, QWORD PTR 344[rsp]
	mov	r15, QWORD PTR 384[rsp]
	add	rsp, 392
	.cfi_def_cfa_offset 8
	ret
.L425:
	.cfi_def_cfa_offset 400
	.cfi_offset 6, -48
	xor	edi, edi
	movdqa	xmm4, XMMWORD PTR .LC17[rip]
	mov	QWORD PTR 360[rsp], r12
	mov	ebx, 1
	mov	QWORD PTR 368[rsp], r13
	mov	QWORD PTR 376[rsp], r14
	mov	QWORD PTR 16[rsp], rdi
	mov	QWORD PTR 24[rsp], rdi
	movaps	XMMWORD PTR 32[rsp], xmm4
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.p2align 4
	.p2align 3
.L387:
	mov	edi, ebx
	add	ebx, 1
	call	"__floatsitf"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR 32[rsp]
	call	"__divtf3"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR 16[rsp]
	call	"__addtf3"@PLT
	movaps	XMMWORD PTR 16[rsp], xmm0
	cmp	ebx, 10000001
	jne	.L387
	lea	r12, "methods"[rip+256]
	lea	rbx, "methods"[rip]
	jmp	.L390
	.p2align 4,,10
	.p2align 3
.L428:
	call	rax
	movss	DWORD PTR "g_sink_f"[rip], xmm0
.L389:
	add	rbx, 32
	cmp	rbx, r12
	je	.L427
.L390:
	mov	rax, QWORD PTR 16[rbx]
	mov	edi, 1000000
	test	rax, rax
	jne	.L428
	call	[QWORD PTR 24[rbx]]
	movsd	QWORD PTR "g_sink_d"[rip], xmm0
	jmp	.L389
.L427:
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	movdqa	xmm0, XMMWORD PTR 32[rsp]
	mov	ebp, 1
	call	"__divtf3"@PLT
	mov	DWORD PTR 64[rsp], r15d
	movaps	XMMWORD PTR 48[rsp], xmm0
.L391:
	lea	rbx, "methods"[rip]
	jmp	.L394
	.p2align 4,,10
	.p2align 3
.L430:
	call	rax
	lea	rsi, 176[rsp]
	mov	edi, 1
	add	rbx, 32
	movss	DWORD PTR 32[rsp], xmm0
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	pxor	xmm2, xmm2
	cvtsi2sd	xmm0, QWORD PTR 184[rsp]
	mulsd	xmm0, QWORD PTR .LC36[rip]
	movss	xmm1, DWORD PTR 32[rsp]
	pxor	xmm5, xmm5
	cvtsi2sd	xmm2, QWORD PTR 176[rsp]
	mov	r14, QWORD PTR -24[rbx]
	mov	r15, QWORD PTR -32[rbx]
	cvtss2sd	xmm5, xmm1
	movss	DWORD PTR "g_sink_f"[rip], xmm1
	movsd	QWORD PTR 32[rsp], xmm5
	addsd	xmm0, xmm2
	movapd	xmm7, xmm0
	subsd	xmm7, QWORD PTR [rsp]
	movaps	xmm0, xmm1
	movsd	QWORD PTR [rsp], xmm7
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 48[rsp]
	call	"__multf3"@PLT
	call	"__trunctfxf2"@PLT
	sub	rsp, 16
	.cfi_def_cfa_offset 416
	mov	rcx, r14
	mov	r8d, ebp
	fstp	TBYTE PTR [rsp]
	movsd	xmm1, QWORD PTR 48[rsp]
	movsd	xmm0, QWORD PTR 16[rsp]
	lea	rsi, .LC37[rip]
	mov	rdx, r15
	lea	rdi, .LC38[rip]
	mov	eax, 2
	call	"printf"@PLT
	pop	rcx
	.cfi_def_cfa_offset 408
	pop	rsi
	.cfi_def_cfa_offset 400
	cmp	rbx, r12
	je	.L429
.L394:
	mov	edi, 1
	lea	rsi, 176[rsp]
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 184[rsp]
	mulsd	xmm0, QWORD PTR .LC36[rip]
	mov	rax, QWORD PTR 16[rbx]
	mov	edi, 10000000
	cvtsi2sd	xmm1, QWORD PTR 176[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR [rsp], xmm0
	test	rax, rax
	jne	.L430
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
	mulsd	xmm0, QWORD PTR .LC36[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR [rsp]
	movsd	QWORD PTR [rsp], xmm0
	movq	xmm0, r15
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 48[rsp]
	call	"__multf3"@PLT
	call	"__trunctfxf2"@PLT
	sub	rsp, 16
	.cfi_def_cfa_offset 416
	mov	rdx, r14
	mov	r8d, ebp
	fstp	TBYTE PTR [rsp]
	movq	xmm1, r15
	mov	rcx, r13
	mov	eax, 2
	movsd	xmm0, QWORD PTR 16[rsp]
	lea	rsi, .LC37[rip]
	lea	rdi, .LC39[rip]
	call	"printf"@PLT
	pop	rax
	.cfi_def_cfa_offset 408
	pop	rdx
	.cfi_def_cfa_offset 400
	cmp	rbx, r12
	jne	.L394
.L429:
	add	ebp, 1
	cmp	ebp, 6
	jne	.L391
	mov	r15d, DWORD PTR 64[rsp]
	mov	rbp, QWORD PTR 352[rsp]
	.cfi_restore 6
	mov	r12, QWORD PTR 360[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 368[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 376[rsp]
	.cfi_restore 14
	jmp	.L360
.L424:
	.cfi_offset 6, -48
	mov	QWORD PTR 360[rsp], r12
	fldz
	mov	eax, 1
	mov	QWORD PTR 368[rsp], r13
	fld1
	mov	QWORD PTR 376[rsp], r14
	.p2align 5
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.p2align 4
	.p2align 3
.L363:
	mov	DWORD PTR [rsp], eax
	fild	DWORD PTR [rsp]
	add	eax, 1
	fdivr	st, st(1)
	faddp	st(2), st
	cmp	eax, 10000001
	jne	.L363
	fstp	st(0)
	xor	ebp, ebp
	fstp	TBYTE PTR 16[rsp]
	mov	ebx, 1
	movdqa	xmm4, XMMWORD PTR .LC17[rip]
	mov	QWORD PTR [rsp], rbp
	mov	QWORD PTR 8[rsp], rbp
	movaps	XMMWORD PTR 32[rsp], xmm4
	.p2align 4
	.p2align 3
.L364:
	mov	edi, ebx
	add	ebx, 1
	call	"__floatsitf"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR 32[rsp]
	call	"__divtf3"@PLT
	movdqa	xmm1, xmm0
	movdqa	xmm0, XMMWORD PTR [rsp]
	call	"__addtf3"@PLT
	movaps	XMMWORD PTR [rsp], xmm0
	cmp	ebx, 10000001
	jne	.L364
	lea	rdi, 192[rsp]
	mov	esi, 128
	mov	eax, 1
	lea	rdx, .LC18[rip]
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
	lea	rdi, .LC19[rip]
	xor	eax, eax
	fstp	TBYTE PTR 32[rsp]
	call	"printf"@PLT
	fld	TBYTE PTR 16[rsp]
	lea	rdi, .LC20[rip]
	xor	eax, eax
	push	rbx
	.cfi_def_cfa_offset 408
	push	rbx
	.cfi_def_cfa_offset 416
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	lea	rsi, 208[rsp]
	lea	rdi, .LC21[rip]
	xor	eax, eax
	call	"printf"@PLT
	fld	TBYTE PTR 32[rsp]
	sub	rsp, 32
	.cfi_def_cfa_offset 448
	xor	eax, eax
	lea	rdi, .LC22[rip]
	fld	TBYTE PTR 80[rsp]
	fdivr	st(1), st
	fxch	st(1)
	fld	st(0)
	fstp	TBYTE PTR 96[rsp]
	fstp	TBYTE PTR 16[rsp]
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	add	rsp, 48
	.cfi_def_cfa_offset 400
	xor	eax, eax
	pxor	xmm4, xmm4
	movdqa	xmm14, XMMWORD PTR .LC0[rip]
	movdqa	xmm5, XMMWORD PTR .LC4[rip]
	movdqa	xmm3, xmm14
	.p2align 6
	.p2align 4
	.p2align 3
.L365:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, 2500000
	jne	.L365
	movaps	xmm1, xmm4
	movdqa	xmm5, XMMWORD PTR .LC6[rip]
	xor	eax, eax
	movdqa	xmm11, XMMWORD PTR .LC12[rip]
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	pxor	xmm4, xmm4
	movdqa	xmm3, xmm11
	movaps	xmm15, xmm1
	shufps	xmm15, xmm1, 85
	addps	xmm15, xmm1
	movd	r12d, xmm15
	.p2align 6
	.p2align 4
	.p2align 3
.L366:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, 2500000
	jne	.L366
	movaps	xmm1, xmm4
	pxor	xmm12, xmm12
	mov	eax, 9999999
	mov	edi, 1
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	mov	ebp, 10000000
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	movd	r15d, xmm0
.L374:
	sar	eax
	lea	ebx, [rax+rdi]
	mov	esi, ebx
	call	"pair_f"
	lea	edi, 1[rbx]
	mov	eax, ebp
	addss	xmm12, xmm0
	sub	eax, edi
	cmp	edi, 9999936
	jle	.L374
	cmp	edi, 10000000
	jg	.L396
	sub	ebx, 9999997
	cmp	ebx, 2
	jbe	.L397
	mov	ecx, 10000001
	movd	xmm6, edi
	pxor	xmm4, xmm4
	xor	eax, eax
	sub	ecx, edi
	pshufd	xmm3, xmm6, 0
	movdqa	xmm5, XMMWORD PTR .LC4[rip]
	paddd	xmm3, XMMWORD PTR .LC10[rip]
	mov	edx, ecx
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L370:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, edx
	jne	.L370
	movaps	xmm1, xmm4
	sal	eax, 2
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	cmp	eax, ecx
	je	.L368
	add	edi, eax
.L371:
	pxor	xmm2, xmm2
	movss	xmm1, DWORD PTR .LC3[rip]
	cvtsi2ss	xmm2, edi
	add	edi, 1
	divss	xmm1, xmm2
	addss	xmm0, xmm1
	cmp	edi, 10000001
	jne	.L371
.L368:
	addss	xmm12, xmm0
	pxor	xmm4, xmm4
	movdqa	xmm3, xmm14
	xor	eax, eax
	movdqa	xmm5, XMMWORD PTR .LC4[rip]
	movd	r14d, xmm12
	.p2align 6
	.p2align 4
	.p2align 3
.L372:
	cvtdq2ps	xmm0, xmm3
	rcpps	xmm1, xmm0
	add	eax, 1
	paddd	xmm3, xmm5
	mulps	xmm0, xmm1
	movaps	xmm2, xmm1
	addps	xmm2, xmm1
	mulps	xmm0, xmm1
	subps	xmm2, xmm0
	addps	xmm4, xmm2
	cmp	eax, 2500000
	jne	.L372
	movaps	xmm1, xmm4
	movdqa	xmm5, XMMWORD PTR .LC4[rip]
	xor	eax, eax
	pxor	xmm3, xmm3
	movsd	xmm13, QWORD PTR .LC9[rip]
	movhlps	xmm1, xmm4
	addps	xmm1, xmm4
	unpcklpd	xmm13, xmm13
	movaps	xmm0, xmm1
	shufps	xmm0, xmm1, 85
	addps	xmm0, xmm1
	movd	r13d, xmm0
	movdqa	xmm0, xmm14
	.p2align 6
	.p2align 4
	.p2align 3
.L375:
	pshufd	xmm2, xmm0, 238
	movapd	xmm1, xmm13
	cvtdq2pd	xmm4, xmm0
	add	eax, 1
	cvtdq2pd	xmm2, xmm2
	divpd	xmm1, xmm2
	movapd	xmm2, xmm13
	paddd	xmm0, xmm5
	divpd	xmm2, xmm4
	addpd	xmm1, xmm2
	addpd	xmm3, xmm1
	cmp	eax, 2500000
	jne	.L375
	movapd	xmm0, xmm3
	movdqa	xmm4, XMMWORD PTR .LC6[rip]
	xor	eax, eax
	pxor	xmm2, xmm2
	unpckhpd	xmm0, xmm3
	addpd	xmm0, xmm3
	movlpd	QWORD PTR 16[rsp], xmm0
	.p2align 6
	.p2align 4
	.p2align 3
.L376:
	pshufd	xmm1, xmm11, 238
	movapd	xmm0, xmm13
	cvtdq2pd	xmm3, xmm11
	add	eax, 1
	cvtdq2pd	xmm1, xmm1
	divpd	xmm0, xmm1
	movapd	xmm1, xmm13
	paddd	xmm11, xmm4
	divpd	xmm1, xmm3
	addpd	xmm0, xmm1
	addpd	xmm2, xmm0
	cmp	eax, 2500000
	jne	.L376
	movapd	xmm0, xmm2
	pxor	xmm15, xmm15
	mov	eax, 9999999
	mov	edi, 1
	unpckhpd	xmm0, xmm2
	addpd	xmm0, xmm2
	movlpd	QWORD PTR 32[rsp], xmm0
.L384:
	sar	eax
	lea	ebp, [rax+rdi]
	mov	esi, ebp
	call	"pair_d"
	lea	edi, 1[rbp]
	mov	eax, 10000000
	addsd	xmm15, xmm0
	sub	eax, edi
	cmp	edi, 9999936
	jle	.L384
	cmp	edi, 10000000
	jg	.L398
	sub	ebp, 9999997
	cmp	ebp, 2
	jbe	.L399
	mov	ecx, 10000001
	movd	xmm4, edi
	pxor	xmm3, xmm3
	xor	eax, eax
	sub	ecx, edi
	pshufd	xmm0, xmm4, 0
	movdqa	xmm5, XMMWORD PTR .LC4[rip]
	paddd	xmm0, XMMWORD PTR .LC10[rip]
	mov	edx, ecx
	shr	edx, 2
	.p2align 6
	.p2align 4
	.p2align 3
.L380:
	pshufd	xmm2, xmm0, 238
	movapd	xmm1, xmm13
	cvtdq2pd	xmm4, xmm0
	add	eax, 1
	cvtdq2pd	xmm2, xmm2
	divpd	xmm1, xmm2
	movapd	xmm2, xmm13
	paddd	xmm0, xmm5
	divpd	xmm2, xmm4
	addpd	xmm1, xmm2
	addpd	xmm3, xmm1
	cmp	eax, edx
	jne	.L380
	movapd	xmm0, xmm3
	sal	eax, 2
	unpckhpd	xmm0, xmm3
	addpd	xmm0, xmm3
	cmp	eax, ecx
	je	.L378
	add	edi, eax
.L381:
	movsd	xmm1, QWORD PTR .LC9[rip]
	pxor	xmm3, xmm3
	cvtsi2sd	xmm3, edi
	add	edi, 1
	divsd	xmm1, xmm3
	addsd	xmm0, xmm1
	cmp	edi, 10000001
	jne	.L381
.L378:
	addsd	xmm15, xmm0
	movdqa	xmm4, XMMWORD PTR .LC4[rip]
	xor	eax, eax
	pxor	xmm2, xmm2
	movq	rbx, xmm15
	.p2align 6
	.p2align 4
	.p2align 3
.L382:
	pshufd	xmm1, xmm14, 238
	movapd	xmm0, xmm13
	cvtdq2pd	xmm3, xmm14
	add	eax, 1
	cvtdq2pd	xmm1, xmm1
	divpd	xmm0, xmm1
	movapd	xmm1, xmm13
	paddd	xmm14, xmm4
	divpd	xmm1, xmm3
	addpd	xmm0, xmm1
	addpd	xmm2, xmm0
	cmp	eax, 2500000
	jne	.L382
	movapd	xmm0, xmm2
	unpckhpd	xmm0, xmm2
	addpd	xmm0, xmm2
	movq	rbp, xmm0
	movd	xmm0, r12d
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR [rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	movd	xmm4, r12d
	pxor	xmm0, xmm0
	lea	rdi, .LC23[rip]
	push	r8
	.cfi_remember_state
	.cfi_def_cfa_offset 408
	mov	eax, 1
	cvtss2sd	xmm0, xmm4
	push	r8
	.cfi_def_cfa_offset 416
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 80[rsp]
	call	"printf"@PLT
	movd	xmm0, r15d
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	movd	xmm7, r15d
	pxor	xmm0, xmm0
	lea	rdi, .LC24[rip]
	push	r9
	.cfi_def_cfa_offset 424
	mov	eax, 1
	cvtss2sd	xmm0, xmm7
	push	r9
	.cfi_def_cfa_offset 432
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 192[rsp]
	call	"printf"@PLT
	movd	xmm0, r14d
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
	movd	xmm4, r14d
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	lea	rdi, .LC25[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, xmm4
	fstp	TBYTE PTR 160[rsp]
	call	"printf"@PLT
	movd	xmm0, r13d
	call	"__extendsftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	push	r12
	.cfi_def_cfa_offset 424
	movd	xmm6, r13d
	pxor	xmm0, xmm0
	push	r12
	.cfi_def_cfa_offset 432
	lea	rdi, .LC26[rip]
	mov	eax, 1
	cvtss2sd	xmm0, xmm6
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 160[rsp]
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR 48[rsp]
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 32[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	pop	r13
	.cfi_def_cfa_offset 424
	pop	r14
	.cfi_def_cfa_offset 416
	lea	rdi, .LC27[rip]
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	movsd	xmm0, QWORD PTR 32[rsp]
	mov	eax, 1
	fstp	TBYTE PTR 128[rsp]
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR 48[rsp]
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	push	r15
	.cfi_def_cfa_offset 424
	mov	eax, 1
	lea	rdi, .LC28[rip]
	push	r15
	.cfi_def_cfa_offset 432
	movsd	xmm0, QWORD PTR 64[rsp]
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	fstp	TBYTE PTR 128[rsp]
	call	"printf"@PLT
	movq	xmm0, rbx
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
	movq	xmm0, rbx
	fld	st(0)
	fstp	TBYTE PTR [rsp]
	lea	rdi, .LC29[rip]
	mov	eax, 1
	fstp	TBYTE PTR 96[rsp]
	call	"printf"@PLT
	movq	xmm0, rbp
	call	"__extenddftf2"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__subtf3"@PLT
	movdqa	xmm1, XMMWORD PTR 16[rsp]
	call	"__divtf3"@PLT
	call	"__trunctfxf2"@PLT
	movq	xmm0, rbp
	mov	eax, 1
	lea	rdi, .LC30[rip]
	fld	st(0)
	fstp	TBYTE PTR 16[rsp]
	push	rcx
	.cfi_def_cfa_offset 424
	push	rcx
	.cfi_def_cfa_offset 432
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	pop	rsi
	.cfi_def_cfa_offset 424
	pop	rdi
	.cfi_def_cfa_offset 416
	xor	eax, eax
	fld	TBYTE PTR 80[rsp]
	lea	rdi, .LC31[rip]
	fld	TBYTE PTR 144[rsp]
	fdiv	st(1), st
	fstp	TBYTE PTR 48[rsp]
	fabs
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	fld	TBYTE PTR 16[rsp]
	lea	rdi, .LC32[rip]
	xor	eax, eax
	fld	TBYTE PTR 128[rsp]
	fdivr	st(1), st
	fstp	TBYTE PTR 32[rsp]
	push	r8
	.cfi_def_cfa_offset 424
	push	r8
	.cfi_def_cfa_offset 432
	fabs
	fstp	TBYTE PTR [rsp]
	call	"printf"@PLT
	fld	TBYTE PTR 96[rsp]
	lea	rdi, .LC14[rip]
	fabs
	fld	TBYTE PTR 48[rsp]
	fabs
	fld	TBYTE PTR 192[rsp]
	add	rsp, 32
	.cfi_def_cfa_offset 400
	fabs
	fxch	st(2)
	fcomi	st, st(2)
	fstp	st(2)
	fld	TBYTE PTR 48[rsp]
	seta	r15b
	fabs
	fld	TBYTE PTR .LC33[rip]
	fcomip	st, st(1)
	fstp	st(0)
	fld	TBYTE PTR 144[rsp]
	seta	al
	and	r15d, eax
	fabs
	fxch	st(2)
	fcomi	st, st(2)
	fstp	st(2)
	fld	TBYTE PTR 32[rsp]
	seta	al
	and	r15d, eax
	fabs
	fld	TBYTE PTR .LC34[rip]
	fmul	st(3), st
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
	fmulp	st(2), st
	fxch	st(1)
	fcomip	st, st(1)
	fstp	st(0)
	seta	al
	and	r15b, al
	lea	rax, .LC13[rip]
	cmovne	rdi, rax
	xor	r15d, 1
	movzx	r15d, r15b
	call	"puts"@PLT
	mov	rbp, QWORD PTR 352[rsp]
	.cfi_restore 6
	mov	r12, QWORD PTR 360[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 368[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 376[rsp]
	.cfi_restore 14
	jmp	.L360
.L396:
	.cfi_restore_state
	pxor	xmm0, xmm0
	jmp	.L368
.L398:
	pxor	xmm0, xmm0
	jmp	.L378
.L397:
	pxor	xmm0, xmm0
	jmp	.L371
.L399:
	pxor	xmm0, xmm0
	jmp	.L381
.L426:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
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
.LC43:
	.string	"float"
.LC44:
	.string	"forward"
.LC45:
	.string	"backward"
.LC46:
	.string	"pairwise"
.LC47:
	.string	"kahan"
.LC48:
	.string	"double"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	"methods", @object
	.size	"methods", 256
"methods":
	.quad	.LC43
	.quad	.LC44
	.quad	"sum_fwd_f"
	.quad	0
	.quad	.LC43
	.quad	.LC45
	.quad	"sum_bwd_f"
	.quad	0
	.quad	.LC43
	.quad	.LC46
	.quad	"sum_pair_f"
	.quad	0
	.quad	.LC43
	.quad	.LC47
	.quad	"sum_kahan_f"
	.quad	0
	.quad	.LC48
	.quad	.LC44
	.quad	0
	.quad	"sum_fwd_d"
	.quad	.LC48
	.quad	.LC45
	.quad	0
	.quad	"sum_bwd_d"
	.quad	.LC48
	.quad	.LC46
	.quad	0
	.quad	"sum_pair_d"
	.quad	.LC48
	.quad	.LC47
	.quad	0
	.quad	"sum_kahan_d"
	.local	"g_sink_d"
	.comm	"g_sink_d",8,8
	.local	"g_sink_f"
	.comm	"g_sink_f",4,4
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.long	1
	.long	2
	.long	3
	.long	4
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC3:
	.long	1065353216
	.section	.rodata.cst16
	.align 16
.LC4:
	.long	4
	.long	4
	.long	4
	.long	4
	.align 16
.LC5:
	.long	0
	.long	-1
	.long	-2
	.long	-3
	.align 16
.LC6:
	.long	-4
	.long	-4
	.long	-4
	.long	-4
	.align 16
.LC8:
	.long	0
	.long	1072693248
	.long	0
	.long	1072693248
	.set	.LC9,.LC8
	.align 16
.LC10:
	.long	0
	.long	1
	.long	2
	.long	3
	.align 16
.LC12:
	.long	10000000
	.long	9999999
	.long	9999998
	.long	9999997
	.align 16
.LC17:
	.long	0
	.long	0
	.long	0
	.long	1073676288
	.align 16
.LC33:
	.long	984657113
	.long	-1877115657
	.long	16333
	.long	0
	.align 16
.LC34:
	.long	1889785610
	.long	-1546188227
	.long	16376
	.long	0
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC36:
	.long	-400107883
	.long	1041313291
	.globl	"__multf3"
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
