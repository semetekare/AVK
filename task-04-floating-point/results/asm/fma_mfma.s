	.file	"fma.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	"fma_expr_f"
	.type	"fma_expr_f", @function
"fma_expr_f":
.LFB11:
	.cfi_startproc
	vfmadd132ss	xmm0, xmm2, xmm1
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
	vfmadd132sd	xmm0, xmm2, xmm1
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
.LC22:
	.string	"__FP_FAST_FMAF = %d\n"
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
	lea	rdi, .LC6[rip]
	mov	DWORD PTR 36[rsp], 0x3f800001
	mov	DWORD PTR 40[rsp], 0x3f7ffffe
	mov	DWORD PTR 44[rsp], 0xbf800000
	mov	QWORD PTR 56[rsp], rax
	mov	rax, QWORD PTR .LC4[rip]
	mov	QWORD PTR 64[rsp], rax
	mov	rax, QWORD PTR .LC5[rip]
	mov	QWORD PTR 72[rsp], rax
	vmovss	xmm2, DWORD PTR 44[rsp]
	mov	eax, 3
	vmovss	xmm1, DWORD PTR 40[rsp]
	vmovss	xmm0, DWORD PTR 36[rsp]
	call	"fma_expr_f"
	vmovsd	xmm2, QWORD PTR 72[rsp]
	vmovsd	xmm1, QWORD PTR 64[rsp]
	vmovss	DWORD PTR 28[rsp], xmm0
	vmovsd	xmm0, QWORD PTR 56[rsp]
	call	"fma_expr_d"
	vmovss	xmm3, DWORD PTR 40[rsp]
	vmovss	xmm7, DWORD PTR 44[rsp]
	vfmadd132ss	xmm3, xmm7, DWORD PTR 36[rsp]
	vmovsd	xmm5, QWORD PTR 64[rsp]
	vmovsd	QWORD PTR 16[rsp], xmm0
	vxorps	xmm0, xmm0, xmm0
	vmovsd	xmm7, QWORD PTR 72[rsp]
	vfmadd132sd	xmm5, xmm7, QWORD PTR 56[rsp]
	vmovss	xmm2, DWORD PTR 44[rsp]
	vmovss	xmm1, DWORD PTR 40[rsp]
	vcvtss2sd	xmm0, xmm0, DWORD PTR 36[rsp]
	vcvtss2sd	xmm2, xmm2, xmm2
	vcvtss2sd	xmm1, xmm1, xmm1
	vmovss	DWORD PTR 24[rsp], xmm3
	vmovsd	QWORD PTR 8[rsp], xmm5
	call	"printf"@PLT
	vmovss	xmm4, DWORD PTR 28[rsp]
	mov	eax, 1
	lea	rdi, .LC7[rip]
	vmovd	esi, xmm4
	vcvtss2sd	xmm0, xmm4, xmm4
	call	"printf"@PLT
	vmovss	xmm3, DWORD PTR 24[rsp]
	mov	eax, 1
	lea	rdi, .LC8[rip]
	vmovd	esi, xmm3
	vcvtss2sd	xmm0, xmm3, xmm3
	call	"printf"@PLT
	mov	esi, -1468006400
	mov	eax, 1
	vmovsd	xmm0, QWORD PTR .LC9[rip]
	lea	rdi, .LC10[rip]
	call	"printf"@PLT
	vmovsd	xmm2, QWORD PTR 72[rsp]
	vmovsd	xmm1, QWORD PTR 64[rsp]
	lea	rdi, .LC11[rip]
	vmovsd	xmm0, QWORD PTR 56[rsp]
	mov	eax, 3
	call	"printf"@PLT
	mov	rsi, QWORD PTR 16[rsp]
	vmovsd	xmm0, QWORD PTR 16[rsp]
	lea	rdi, .LC12[rip]
	mov	eax, 1
	call	"printf"@PLT
	mov	rsi, QWORD PTR 8[rsp]
	vmovsd	xmm0, QWORD PTR 8[rsp]
	lea	rdi, .LC13[rip]
	mov	eax, 1
	call	"printf"@PLT
	vmovsd	xmm0, QWORD PTR .LC14[rip]
	mov	eax, 1
	movabs	rsi, -5084563979301289984
	lea	rdi, .LC15[rip]
	call	"printf"@PLT
	mov	DWORD PTR 48[rsp], 0x7fc00000
	xor	esi, esi
	mov	eax, 1
	mov	DWORD PTR 52[rsp], 0x7f800000
	vmovss	xmm0, DWORD PTR 48[rsp]
	lea	rdi, .LC18[rip]
	vucomiss	xmm0, DWORD PTR 48[rsp]
	setp	sil
	cmovne	esi, eax
	xor	eax, eax
	call	"printf"@PLT
	vxorps	xmm1, xmm1, xmm1
	xor	esi, esi
	mov	eax, 0
	vmovss	xmm0, DWORD PTR 52[rsp]
	vsubss	xmm0, xmm0, DWORD PTR 52[rsp]
	lea	rdi, .LC20[rip]
	vucomiss	xmm0, xmm1
	setnp	sil
	cmovne	esi, eax
	call	"printf"@PLT
	vmovss	xmm0, DWORD PTR 48[rsp]
	xor	esi, esi
	lea	rdi, .LC21[rip]
	vucomiss	xmm0, xmm0
	setp	sil
	xor	eax, eax
	call	"printf"@PLT
	mov	esi, 1
	lea	rdi, .LC22[rip]
	xor	eax, eax
	call	"printf"@PLT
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
