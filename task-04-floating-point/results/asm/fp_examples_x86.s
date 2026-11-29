	.file	"fp_examples.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"f2c"
	.type	"f2c", @function
"f2c":
.LFB11:
	.cfi_startproc
	subss	xmm0, DWORD PTR .LC0[rip]
	mulss	xmm0, DWORD PTR .LC1[rip]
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
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2ss	xmm0, edi
	comiss	xmm0, xmm1
	jb	.L4
	sqrtss	xmm0, xmm0
.L4:
	cvttss2si	eax, xmm0
	movss	DWORD PTR [rsi], xmm0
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
	movapd	xmm3, xmm0
	movsd	xmm0, QWORD PTR .LC3[rip]
	mov	eax, 1
	comisd	xmm0, xmm3
	movapd	xmm1, xmm0
	jb	.L7
	.p2align 5
	.p2align 4
	.p2align 3
.L10:
	pxor	xmm2, xmm2
	cvtsi2sd	xmm2, eax
	divsd	xmm0, xmm2
	add	eax, 1
	comisd	xmm0, xmm3
	addsd	xmm1, xmm0
	jnb	.L10
.L7:
	movapd	xmm0, xmm1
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
.LC8:
	.string	"f2c(212) = %.9g\n"
.LC10:
	.string	"f2c(-40) = %.9g\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC12:
	.string	"sqrt_demo(%d): dst = %.9g, idst = %d\n"
	.align 8
.LC16:
	.string	"e_const(%.0e) = %.17g (M_E = %.17g)\n"
	.section	.rodata.str1.1
.LC17:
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
	pxor	xmm0, xmm0
	lea	rdi, .LC5[rip]
	push	rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	sub	rsp, 72
	.cfi_def_cfa_offset 96
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 56[rsp], rax
	xor	eax, eax
	mov	eax, 1
	lea	rbx, 16[rsp]
	lea	rbp, 28[rsp]
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR .LC7[rip]
	mov	eax, 1
	lea	rdi, .LC8[rip]
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR .LC9[rip]
	mov	eax, 1
	lea	rdi, .LC10[rip]
	call	"printf"@PLT
	mov	DWORD PTR 24[rsp], -1
	movabs	rax, 8589934692
	mov	QWORD PTR 16[rsp], rax
.L19:
	mov	esi, DWORD PTR [rbx]
	pxor	xmm0, xmm0
	pxor	xmm5, xmm5
	cvtsi2ss	xmm0, esi
	comiss	xmm0, xmm5
	jb	.L17
	sqrtss	xmm0, xmm0
.L17:
	cvttss2si	edx, xmm0
	lea	rdi, .LC12[rip]
	add	rbx, 4
	cvtss2sd	xmm0, xmm0
	mov	eax, 1
	call	"printf"@PLT
	cmp	rbx, rbp
	jne	.L19
	mov	rax, QWORD PTR .LC14[rip]
	lea	rbx, 32[rsp]
	lea	rbp, 56[rsp]
	movapd	xmm0, XMMWORD PTR .LC13[rip]
	movsd	xmm4, QWORD PTR .LC3[rip]
	mov	QWORD PTR 48[rsp], rax
	movaps	XMMWORD PTR 32[rsp], xmm0
.L23:
	movsd	xmm3, QWORD PTR [rbx]
	movapd	xmm1, xmm4
	movapd	xmm0, xmm4
	mov	eax, 1
	comisd	xmm4, xmm3
	jb	.L20
	.p2align 5
	.p2align 4
	.p2align 3
.L22:
	pxor	xmm2, xmm2
	cvtsi2sd	xmm2, eax
	divsd	xmm0, xmm2
	add	eax, 1
	comisd	xmm0, xmm3
	addsd	xmm1, xmm0
	jnb	.L22
.L20:
	movsd	xmm2, QWORD PTR .LC15[rip]
	movapd	xmm0, xmm3
	lea	rdi, .LC16[rip]
	mov	eax, 3
	add	rbx, 8
	call	"printf"@PLT
	cmp	rbx, rbp
	movsd	xmm4, QWORD PTR .LC3[rip]
	jne	.L23
	fld	DWORD PTR .LC18[rip]
	lea	rdi, .LC17[rip]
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
	jne	.L33
	add	rsp, 72
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	xor	eax, eax
	pop	rbx
	.cfi_def_cfa_offset 16
	pop	rbp
	.cfi_def_cfa_offset 8
	ret
.L33:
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
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC3:
	.long	0
	.long	1072693248
	.align 8
.LC7:
	.long	536870912
	.long	1079574528
	.align 8
.LC9:
	.long	0
	.long	-1069285376
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC13:
	.long	-1598689907
	.long	1051772663
	.long	-2127697391
	.long	1030854553
	.section	.rodata.cst8
	.align 8
.LC14:
	.long	-1747416644
	.long	1016910514
	.align 8
.LC15:
	.long	-1961601175
	.long	1074118410
	.section	.rodata.cst4
	.align 4
.LC18:
	.long	1077936128
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
