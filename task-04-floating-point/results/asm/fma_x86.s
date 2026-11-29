	.file	"fma.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"fma_expr_f"
	.type	"fma_expr_f", @function
"fma_expr_f":
.LFB11:
	.cfi_startproc
	mulss	xmm0, xmm1
	addss	xmm0, xmm2
	ret
	.cfi_endproc
.LFE11:
	.size	"fma_expr_f", .-"fma_expr_f"
	.p2align 4
	.globl	"fma_expr_d"
	.type	"fma_expr_d", @function
"fma_expr_d":
.LFB12:
	.cfi_startproc
	mulsd	xmm0, xmm1
	addsd	xmm0, xmm2
	ret
	.cfi_endproc
.LFE12:
	.size	"fma_expr_d", .-"fma_expr_d"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC6:
	.string	"float  a=%a b=%a c=%a\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC7:
	.string	"float  expr = %a  bits=0x%08x\n"
	.align 8
.LC8:
	.string	"float  fmaf = %a  bits=0x%08x\n"
	.align 8
.LC10:
	.string	"float  exact -2^-46 = %a  bits=0x%08x\n"
	.section	.rodata.str1.1
.LC11:
	.string	"double a=%a b=%a c=%a\n"
	.section	.rodata.str1.8
	.align 8
.LC12:
	.string	"double expr = %a  bits=0x%016llx\n"
	.align 8
.LC13:
	.string	"double fma  = %a  bits=0x%016llx\n"
	.align 8
.LC15:
	.string	"double exact -2^-104 = %a  bits=0x%016llx\n"
	.section	.rodata.str1.1
.LC18:
	.string	"nan != nan: %d\n"
.LC20:
	.string	"inf - inf == 0: %d\n"
.LC21:
	.string	"isnan(nan): %d\n"
	.section	.rodata.str1.8
	.align 8
.LC22:
	.base64	"X19GUF9GQVNUX0ZNQUYg0L3QtSDQvtC/0YDQtdC00LXQu9GR0L0A"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB15:
	.cfi_startproc
	sub	rsp, 88
	.cfi_def_cfa_offset 96
	mov	rax, QWORD PTR .LC3[rip]
	mov	DWORD PTR 36[rsp], 0x3f800001
	mov	DWORD PTR 40[rsp], 0x3f7ffffe
	mov	DWORD PTR 44[rsp], 0xbf800000
	mov	QWORD PTR 56[rsp], rax
	mov	rax, QWORD PTR .LC4[rip]
	mov	QWORD PTR 64[rsp], rax
	mov	rax, QWORD PTR .LC5[rip]
	mov	QWORD PTR 72[rsp], rax
	movss	xmm2, DWORD PTR 44[rsp]
	movss	xmm1, DWORD PTR 40[rsp]
	movss	xmm0, DWORD PTR 36[rsp]
	call	"fma_expr_f"
	movsd	xmm2, QWORD PTR 72[rsp]
	movsd	xmm1, QWORD PTR 64[rsp]
	movss	DWORD PTR 28[rsp], xmm0
	movsd	xmm0, QWORD PTR 56[rsp]
	call	"fma_expr_d"
	movss	xmm2, DWORD PTR 44[rsp]
	movsd	QWORD PTR 16[rsp], xmm0
	movss	xmm0, DWORD PTR 40[rsp]
	movss	xmm1, DWORD PTR 36[rsp]
	call	"fmaf"@PLT
	movsd	xmm2, QWORD PTR 72[rsp]
	movss	DWORD PTR 24[rsp], xmm0
	movsd	xmm0, QWORD PTR 64[rsp]
	movsd	xmm1, QWORD PTR 56[rsp]
	call	"fma"@PLT
	movss	xmm2, DWORD PTR 44[rsp]
	movss	xmm1, DWORD PTR 40[rsp]
	lea	rdi, .LC6[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	mov	eax, 3
	pxor	xmm0, xmm0
	cvtss2sd	xmm2, xmm2
	cvtss2sd	xmm1, xmm1
	cvtss2sd	xmm0, DWORD PTR 36[rsp]
	call	"printf"@PLT
	movss	xmm4, DWORD PTR 28[rsp]
	lea	rdi, .LC7[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	movd	esi, xmm4
	cvtss2sd	xmm0, xmm4
	call	"printf"@PLT
	movss	xmm3, DWORD PTR 24[rsp]
	pxor	xmm0, xmm0
	lea	rdi, .LC8[rip]
	mov	eax, 1
	movd	esi, xmm3
	cvtss2sd	xmm0, xmm3
	call	"printf"@PLT
	mov	esi, -1468006400
	mov	eax, 1
	movsd	xmm0, QWORD PTR .LC9[rip]
	lea	rdi, .LC10[rip]
	call	"printf"@PLT
	movsd	xmm2, QWORD PTR 72[rsp]
	movsd	xmm1, QWORD PTR 64[rsp]
	lea	rdi, .LC11[rip]
	movsd	xmm0, QWORD PTR 56[rsp]
	mov	eax, 3
	call	"printf"@PLT
	mov	rsi, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 16[rsp]
	lea	rdi, .LC12[rip]
	mov	eax, 1
	call	"printf"@PLT
	mov	rsi, QWORD PTR 8[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rdi, .LC13[rip]
	mov	eax, 1
	call	"printf"@PLT
	movsd	xmm0, QWORD PTR .LC14[rip]
	mov	eax, 1
	movabs	rsi, -5084563979301289984
	lea	rdi, .LC15[rip]
	call	"printf"@PLT
	mov	DWORD PTR 48[rsp], 0x7fc00000
	xor	esi, esi
	mov	eax, 1
	mov	DWORD PTR 52[rsp], 0x7f800000
	movss	xmm0, DWORD PTR 48[rsp]
	lea	rdi, .LC18[rip]
	ucomiss	xmm0, DWORD PTR 48[rsp]
	setp	sil
	cmovne	esi, eax
	xor	eax, eax
	call	"printf"@PLT
	pxor	xmm1, xmm1
	xor	esi, esi
	mov	eax, 0
	movss	xmm0, DWORD PTR 52[rsp]
	subss	xmm0, DWORD PTR 52[rsp]
	lea	rdi, .LC20[rip]
	ucomiss	xmm0, xmm1
	setnp	sil
	cmovne	esi, eax
	call	"printf"@PLT
	movss	xmm0, DWORD PTR 48[rsp]
	xor	esi, esi
	lea	rdi, .LC21[rip]
	ucomiss	xmm0, xmm0
	setp	sil
	xor	eax, eax
	call	"printf"@PLT
	lea	rdi, .LC22[rip]
	call	"puts"@PLT
	xor	eax, eax
	add	rsp, 88
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE15:
	.size	"main", .-"main"
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC3:
	.long	1
	.long	1072693248
	.align 8
.LC4:
	.long	-2
	.long	1072693247
	.align 8
.LC5:
	.long	0
	.long	-1074790400
	.align 8
.LC9:
	.long	0
	.long	-1123024896
	.align 8
.LC14:
	.long	0
	.long	-1183842304
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
