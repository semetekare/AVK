	.file	"fp_examples.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"f2c"
	.type	"f2c", @function
"f2c":
.LFB11:
	.cfi_startproc
	movss	DWORD PTR -4[rsp], xmm0
	fld	DWORD PTR -4[rsp]
	fsub	DWORD PTR .LC0[rip]
	fmul	DWORD PTR .LC1[rip]
	fstp	DWORD PTR -4[rsp]
	movss	xmm0, DWORD PTR -4[rsp]
	ret
	.cfi_endproc
.LFE11:
	.size	"f2c", .-"f2c"
	.p2align 4
	.globl	"sqrt_demo"
	.type	"sqrt_demo", @function
"sqrt_demo":
.LFB12:
	.cfi_startproc
	mov	DWORD PTR -4[rsp], edi
	fild	DWORD PTR -4[rsp]
	fldz
	fxch	st(1)
	fcomi	st, st(1)
	fstp	st(1)
	jb	.L4
	fsqrt
.L4:
	fst	DWORD PTR [rsi]
	fstp	DWORD PTR -4[rsp]
	cvttss2si	eax, DWORD PTR -4[rsp]
	mov	DWORD PTR [rdx], eax
	ret
	.cfi_endproc
.LFE12:
	.size	"sqrt_demo", .-"sqrt_demo"
	.p2align 4
	.globl	"e_const"
	.type	"e_const", @function
"e_const":
.LFB13:
	.cfi_startproc
	movsd	QWORD PTR -8[rsp], xmm0
	fld	QWORD PTR -8[rsp]
	fld1
	fcomi	st, st(1)
	jb	.L14
	mov	eax, 1
	fld1
	jmp	.L10
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L15:
	fxch	st(1)
.L10:
	mov	DWORD PTR -8[rsp], eax
	fild	DWORD PTR -8[rsp]
	add	eax, 1
	fdivp	st(2), st
	fadd	st, st(1)
	fxch	st(1)
	fcomi	st, st(2)
	jnb	.L15
	fstp	st(0)
	fstp	st(1)
	fstp	QWORD PTR -8[rsp]
	movsd	xmm0, QWORD PTR -8[rsp]
	ret
	.p2align 4,,10
	.p2align 3
.L14:
	fstp	st(0)
	fstp	st(0)
	fld1
	fstp	QWORD PTR -8[rsp]
	movsd	xmm0, QWORD PTR -8[rsp]
	ret
	.cfi_endproc
.LFE13:
	.size	"e_const", .-"e_const"
	.p2align 4
	.globl	"add_ld"
	.type	"add_ld", @function
"add_ld":
.LFB14:
	.cfi_startproc
	fld	TBYTE PTR 8[rsp]
	fld	TBYTE PTR 24[rsp]
	faddp	st(1), st
	ret
	.cfi_endproc
.LFE14:
	.size	"add_ld", .-"add_ld"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC5:
	.string	"f2c(32)  = %.9g\n"
.LC7:
	.string	"f2c(212) = %.9g\n"
.LC9:
	.string	"f2c(-40) = %.9g\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC11:
	.string	"sqrt_demo(%d): dst = %.9g, idst = %d\n"
	.align 8
.LC15:
	.string	"e_const(%.0e) = %.17g (M_E = %.17g)\n"
	.section	.rodata.str1.1
.LC16:
	.string	"add_ld(1, 2) = %.21Lg\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB15:
	.cfi_startproc
	push	rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	lea	rdi, .LC5[rip]
	push	rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	sub	rsp, 72
	.cfi_def_cfa_offset 96
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 56[rsp], rax
	xor	eax, eax
	mov	QWORD PTR [rsp], 0x000000000
	movsd	xmm0, QWORD PTR [rsp]
	mov	eax, 1
	lea	rbx, 16[rsp]
	lea	rbp, 28[rsp]
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR .LC18[rip]
	mov	eax, 1
	lea	rdi, .LC7[rip]
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR .LC19[rip]
	mov	eax, 1
	lea	rdi, .LC9[rip]
	call	"printf"@PLT
	mov	DWORD PTR 24[rsp], -1
	movabs	rax, 8589934692
	mov	QWORD PTR 16[rsp], rax
.L20:
	mov	esi, DWORD PTR [rbx]
	mov	DWORD PTR [rsp], esi
	fild	DWORD PTR [rsp]
	fldz
	fxch	st(1)
	fcomi	st, st(1)
	fstp	st(1)
	jb	.L18
	fsqrt
.L18:
	fst	DWORD PTR [rsp]
	cvttss2si	edx, DWORD PTR [rsp]
	lea	rdi, .LC11[rip]
	add	rbx, 4
	fstp	QWORD PTR [rsp]
	movsd	xmm0, QWORD PTR [rsp]
	mov	eax, 1
	call	"printf"@PLT
	cmp	rbx, rbp
	jne	.L20
	mov	rax, QWORD PTR .LC13[rip]
	movapd	xmm0, XMMWORD PTR .LC12[rip]
	lea	rbx, 32[rsp]
	fld1
	lea	rbp, 56[rsp]
	mov	QWORD PTR 48[rsp], rax
	movaps	XMMWORD PTR 32[rsp], xmm0
.L24:
	fld	QWORD PTR [rbx]
	fld	st(1)
	fcomi	st, st(1)
	jb	.L35
	mov	eax, 1
	.p2align 5
	.p2align 4
	.p2align 3
.L23:
	mov	DWORD PTR [rsp], eax
	fild	DWORD PTR [rsp]
	add	eax, 1
	fdivp	st(1), st
	fadd	st(2), st
	fcomi	st, st(1)
	jnb	.L23
	fstp	st(0)
	fxch	st(1)
	jmp	.L21
.L35:
	fstp	st(0)
	fxch	st(1)
	.p2align 4
	.p2align 3
.L21:
	fstp	QWORD PTR [rsp]
	movsd	xmm1, QWORD PTR [rsp]
	mov	eax, 3
	movsd	xmm2, QWORD PTR .LC14[rip]
	fstp	QWORD PTR [rsp]
	movsd	xmm0, QWORD PTR [rsp]
	lea	rdi, .LC15[rip]
	add	rbx, 8
	call	"printf"@PLT
	cmp	rbx, rbp
	fld1
	jne	.L24
	fstp	st(0)
	fld	DWORD PTR .LC17[rip]
	lea	rdi, .LC16[rip]
	xor	eax, eax
	fstp	TBYTE PTR [rsp]
	push	QWORD PTR 8[rsp]
	.cfi_def_cfa_offset 104
	push	QWORD PTR 8[rsp]
	.cfi_def_cfa_offset 112
	call	"printf"@PLT
	pop	rax
	.cfi_def_cfa_offset 104
	pop	rdx
	.cfi_def_cfa_offset 96
	mov	rax, QWORD PTR 56[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L34
	add	rsp, 72
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	xor	eax, eax
	pop	rbx
	.cfi_def_cfa_offset 16
	pop	rbp
	.cfi_def_cfa_offset 8
	ret
.L34:
	.cfi_restore_state
	call	"__stack_chk_fail"@PLT
	.cfi_endproc
.LFE15:
	.size	"main", .-"main"
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC0:
	.long	1107296256
	.align 4
.LC1:
	.long	1057896676
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC12:
	.long	-1598689907
	.long	1051772663
	.long	-2127697391
	.long	1030854553
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC13:
	.long	-1747416644
	.long	1016910514
	.align 8
.LC14:
	.long	-1961601175
	.long	1074118410
	.section	.rodata.cst4
	.align 4
.LC17:
	.long	1077936128
	.section	.rodata.cst8
	.align 8
.LC18:
	.long	536870912
	.long	1079574528
	.align 8
.LC19:
	.long	0
	.long	-1069285376
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
