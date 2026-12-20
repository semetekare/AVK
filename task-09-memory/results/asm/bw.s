	.file	"bw.c"
	.text
	.p2align 4
	.type	sum_words, @function
sum_words:
.LFB9:
	.cfi_startproc
	cmpq	$3, %rsi
	jbe	.L7
	leaq	-4(%rsi), %rdx
	vpxor	%xmm0, %xmm0, %xmm0
	cmpq	$3, %rdx
	jbe	.L8
	movq	%rdx, %r9
	movq	%rdi, %rax
	shrq	$2, %r9
	incq	%r9
	movq	%r9, %r8
	shrq	%r8
	movq	%r8, %rcx
	salq	$6, %rcx
	addq	%rdi, %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.L4:
	vpaddq	(%rax), %zmm0, %zmm0
	addq	$64, %rax
	cmpq	%rcx, %rax
	jne	.L4
	vmovdqa	%ymm0, %ymm1
	addq	%r8, %r8
	vextracti64x4	$0x1, %zmm0, %ymm0
	vpaddq	%ymm0, %ymm1, %ymm1
	cmpq	%r9, %r8
	je	.L5
.L3:
	salq	$5, %r8
	vpaddq	(%rdi,%r8), %ymm1, %ymm1
.L5:
	vextracti64x2	$1, %ymm1, %xmm2
	vpextrq	$1, %xmm1, %rcx
	vmovq	%xmm1, %rax
	valignq	$3, %ymm1, %ymm1, %ymm1
	vmovq	%xmm2, %r8
	andq	$-4, %rdx
	addq	%r8, %rcx
	vmovq	%xmm1, %r10
	addq	$4, %rdx
	addq	%r10, %rcx
	vzeroupper
.L2:
	cmpq	%rsi, %rdx
	jnb	.L6
	leaq	1(%rdx), %r9
	addq	(%rdi,%rdx,8), %rax
	leaq	0(,%rdx,8), %r8
	cmpq	%rsi, %r9
	jnb	.L6
	addq	$2, %rdx
	addq	8(%rdi,%r8), %rax
	cmpq	%rsi, %rdx
	jnb	.L6
	addq	16(%rdi,%r8), %rax
.L6:
	addq	%rcx, %rax
	ret
	.p2align 4
	.p2align 3
.L7:
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	xorl	%eax, %eax
	jmp	.L2
.L8:
	vmovdqa	%ymm0, %ymm1
	xorl	%r8d, %r8d
	jmp	.L3
	.cfi_endproc
.LFE9:
	.size	sum_words, .-sum_words
	.p2align 4
	.type	sum_bytes, @function
sum_bytes:
.LFB10:
	.cfi_startproc
	movq	%rsi, %r8
	cmpq	$3, %rsi
	jbe	.L17
	leaq	-4(%rsi), %rsi
	movq	%rsi, %rax
	shrq	$2, %rax
	leaq	1(%rax), %rcx
	cmpq	$59, %rsi
	jbe	.L18
	movq	%rcx, %r9
	vpxor	%xmm4, %xmm4, %xmm4
	movq	%rdi, %rax
	shrq	$4, %r9
	vmovdqa64	%zmm4, %zmm5
	vmovdqa64	%zmm4, %zmm6
	movq	%r9, %rdx
	vmovdqa64	%zmm4, %zmm7
	vmovdqa64	%zmm4, %zmm8
	salq	$6, %rdx
	vmovdqa64	%zmm4, %zmm9
	vmovdqa64	%zmm4, %zmm10
	addq	%rdi, %rdx
	vmovdqa64	%zmm4, %zmm11
	.p2align 4
	.p2align 3
.L14:
	vmovdqu8	(%rax), %zmm0
	addq	$64, %rax
	vpmovzxbw	%ymm0, %zmm1
	vextracti64x4	$0x1, %zmm0, %ymm0
	vpmovzxbw	%ymm0, %zmm0
	vpmovzxwd	%ymm1, %zmm3
	vextracti64x4	$0x1, %zmm1, %ymm1
	vpmovzxwd	%ymm1, %zmm1
	vpmovzxwd	%ymm0, %zmm2
	vpmovzxdq	%ymm3, %zmm12
	vextracti32x8	$0x1, %zmm3, %ymm3
	vpmovzxdq	%ymm3, %zmm3
	vextracti64x4	$0x1, %zmm0, %ymm0
	vpmovzxwd	%ymm0, %zmm0
	vpaddq	%zmm12, %zmm4, %zmm4
	vpaddq	%zmm3, %zmm11, %zmm11
	vpmovzxdq	%ymm1, %zmm3
	vextracti32x8	$0x1, %zmm1, %ymm1
	vpmovzxdq	%ymm1, %zmm1
	vpaddq	%zmm3, %zmm10, %zmm10
	vpaddq	%zmm1, %zmm9, %zmm9
	vpmovzxdq	%ymm2, %zmm1
	vextracti32x8	$0x1, %zmm2, %ymm2
	vpmovzxdq	%ymm2, %zmm2
	vpaddq	%zmm1, %zmm8, %zmm8
	vpmovzxdq	%ymm0, %zmm1
	vextracti32x8	$0x1, %zmm0, %ymm0
	vpmovzxdq	%ymm0, %zmm0
	vpaddq	%zmm2, %zmm7, %zmm7
	vpaddq	%zmm1, %zmm6, %zmm6
	vpaddq	%zmm0, %zmm5, %zmm5
	cmpq	%rdx, %rax
	jne	.L14
	vpaddq	%zmm11, %zmm4, %zmm0
	vpaddq	%zmm10, %zmm0, %zmm0
	vpaddq	%zmm9, %zmm0, %zmm0
	vpaddq	%zmm8, %zmm0, %zmm0
	vpaddq	%zmm7, %zmm0, %zmm0
	vpaddq	%zmm6, %zmm0, %zmm0
	vpaddq	%zmm5, %zmm0, %zmm0
	vmovdqa	%ymm0, %ymm1
	salq	$4, %r9
	vextracti64x4	$0x1, %zmm0, %ymm0
	vpaddq	%ymm0, %ymm1, %ymm0
	vextracti64x2	$1, %ymm0, %xmm1
	vmovq	%xmm0, %rax
	vpextrq	$1, %xmm0, %rdx
	valignq	$3, %ymm0, %ymm0, %ymm0
	cmpq	%r9, %rcx
	je	.L15
.L13:
	vmovq	%rax, %xmm6
	movq	%rcx, %rax
	vpunpcklqdq	%xmm0, %xmm1, %xmm1
	subq	%r9, %rax
	vpinsrq	$1, %rdx, %xmm6, %xmm0
	movl	$16, %edx
	cmpq	%rdx, %rax
	vinserti64x2	$0x1, %xmm1, %ymm0, %ymm0
	cmova	%rdx, %rax
	vmovdqa	%ymm0, %ymm0
	vpbroadcastb	%eax, %zmm1
	vmovdqa64	%zmm0, %zmm7
	vpcmpub	$6, .LC0(%rip), %zmm1, %k1
	vmovdqu8	(%rdi,%r9,4), %zmm2{%k1}{z}
	kshiftrq	$8, %k1, %k2
	vpmovzxbw	%ymm2, %zmm3
	vextracti64x4	$0x1, %zmm2, %ymm2
	vpmovzxbw	%ymm2, %zmm2
	vpmovzxwd	%ymm3, %zmm1
	vextracti64x4	$0x1, %zmm3, %ymm3
	vpmovzxwd	%ymm3, %zmm3
	vpmovzxwd	%ymm2, %zmm4
	vpmovzxdq	%ymm1, %zmm5
	vextracti64x4	$0x1, %zmm2, %ymm2
	vpmovzxwd	%ymm2, %zmm2
	vpaddq	%zmm0, %zmm5, %zmm7{%k1}
	vextracti32x8	$0x1, %zmm1, %ymm0
	vpmovzxdq	%ymm0, %zmm1{%k2}{z}
	kshiftrq	$16, %k1, %k2
	vpmovzxdq	%ymm3, %zmm8{%k2}{z}
	vextracti32x8	$0x1, %zmm3, %ymm3
	kshiftrq	$24, %k1, %k2
	vpmovzxdq	%ymm3, %zmm6{%k2}{z}
	kshiftrq	$32, %k1, %k2
	vpmovzxdq	%ymm4, %zmm5{%k2}{z}
	kshiftrq	$40, %k1, %k2
	vpaddq	%zmm8, %zmm1, %zmm1
	vextracti32x8	$0x1, %zmm4, %ymm4
	vpmovzxdq	%ymm4, %zmm3{%k2}{z}
	kshiftrq	$48, %k1, %k2
	vpaddq	%zmm7, %zmm1, %zmm1
	vpmovzxdq	%ymm2, %zmm0{%k2}{z}
	vpaddq	%zmm6, %zmm1, %zmm1
	kshiftrq	$56, %k1, %k1
	vextracti32x8	$0x1, %zmm2, %ymm2
	vpaddq	%zmm5, %zmm1, %zmm1
	vpaddq	%zmm3, %zmm1, %zmm1
	vpaddq	%zmm0, %zmm1, %zmm1
	vpmovzxdq	%ymm2, %zmm0{%k1}{z}
	vpaddq	%zmm0, %zmm1, %zmm1
	vmovdqa	%ymm1, %ymm0
	vextracti64x4	$0x1, %zmm1, %ymm1
	vpaddq	%ymm1, %ymm0, %ymm0
	vextracti64x2	$1, %ymm0, %xmm1
	vmovq	%xmm0, %rax
	vpextrq	$1, %xmm0, %rdx
	valignq	$3, %ymm0, %ymm0, %ymm0
.L15:
	andq	$-4, %rsi
	leaq	4(%rsi), %rcx
	vmovq	%xmm0, %rsi
	addq	%rsi, %rdx
	vmovq	%xmm1, %rsi
	addq	%rsi, %rdx
	cmpq	%r8, %rcx
	jnb	.L21
	vzeroupper
.L12:
	movzbl	(%rdi,%rcx), %esi
	addq	%rsi, %rax
	leaq	1(%rcx), %rsi
	cmpq	%r8, %rsi
	jnb	.L16
	movzbl	1(%rdi,%rcx), %esi
	addq	$2, %rcx
	addq	%rsi, %rax
	cmpq	%r8, %rcx
	jnb	.L16
	movzbl	(%rdi,%rcx), %ecx
	addq	%rcx, %rax
.L16:
	addq	%rdx, %rax
	ret
	.p2align 4
	.p2align 3
.L21:
	vzeroupper
	addq	%rdx, %rax
	ret
	.p2align 4
	.p2align 3
.L17:
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	jmp	.L12
.L18:
	xorl	%r9d, %r9d
	vpxor	%xmm0, %xmm0, %xmm0
	vpxor	%xmm1, %xmm1, %xmm1
	xorl	%edx, %edx
	xorl	%eax, %eax
	jmp	.L13
	.cfi_endproc
.LFE10:
	.size	sum_bytes, .-sum_bytes
	.p2align 4
	.type	fill_words, @function
fill_words:
.LFB11:
	.cfi_startproc
	movq	%rdi, %r8
	testq	%rsi, %rsi
	je	.L31
	movabsq	$-7046029254386353131, %rax
	imulq	%rax, %rdx
	leaq	-1(%rsi), %rax
	vpbroadcastq	%rdx, %zmm1
	cmpq	$6, %rax
	jbe	.L26
	vmovdqa64	.LC1(%rip), %zmm4
	movq	%rsi, %rdi
	movl	$8, %edx
	movq	%r8, %rax
	shrq	$3, %rdi
	vpbroadcastq	%rdx, %zmm3
	movq	%rdi, %rcx
	salq	$6, %rcx
	addq	%r8, %rcx
	vmovdqa64	%zmm4, %zmm0
	.p2align 5
	.p2align 4
	.p2align 3
.L25:
	vpaddq	%zmm0, %zmm1, %zmm2
	addq	$64, %rax
	vpaddq	%zmm3, %zmm0, %zmm0
	vmovdqu64	%zmm2, -64(%rax)
	cmpq	%rax, %rcx
	jne	.L25
	leaq	0(,%rdi,8), %rax
	cmpq	%rax, %rsi
	je	.L32
.L24:
	vpbroadcastq	%rax, %zmm0
	subq	%rax, %rsi
	vpaddq	%zmm4, %zmm1, %zmm1
	vpaddq	%zmm0, %zmm1, %zmm1
	vpbroadcastq	%rsi, %zmm0
	vpcmpuq	$6, %zmm4, %zmm0, %k1
	vmovdqu64	%zmm1, (%r8,%rax,8){%k1}
.L32:
	vzeroupper
.L31:
	ret
.L26:
	vmovdqa64	.LC1(%rip), %zmm4
	xorl	%eax, %eax
	jmp	.L24
	.cfi_endproc
.LFE11:
	.size	fill_words, .-fill_words
	.p2align 4
	.type	fill_bytes, @function
fill_bytes:
.LFB12:
	.cfi_startproc
	movl	$-125, %eax
	imull	%edx, %eax
	addl	$17, %eax
	vpbroadcastb	%eax, %zmm6
	leaq	-1(%rsi), %rax
	cmpq	$62, %rax
	jbe	.L37
	vmovdqa64	.LC1(%rip), %zmm17
	movl	$8, %edx
	vmovdqa32	.LC3(%rip), %zmm3
	movq	%rsi, %rcx
	andq	$-64, %rcx
	movq	%rdi, %rax
	vmovdqa64	.LC6(%rip), %zmm5
	vmovdqa64	.LC11(%rip), %zmm8
	leaq	(%rdi,%rcx), %r8
	vpbroadcastq	%rdx, %zmm16
	movl	$16, %edx
	vpbroadcastq	%rdx, %zmm15
	movl	$24, %edx
	vpbroadcastq	%rdx, %zmm14
	movl	$32, %edx
	vpbroadcastq	%rdx, %zmm13
	movl	$40, %edx
	vpbroadcastq	%rdx, %zmm12
	movl	$48, %edx
	vpbroadcastq	%rdx, %zmm11
	movl	$56, %edx
	vpbroadcastq	%rdx, %zmm10
	movl	$64, %edx
	vmovdqa64	%zmm17, %zmm0
	vpbroadcastq	%rdx, %zmm9
	.p2align 4
	.p2align 3
.L35:
	vmovdqa32	%zmm0, %zmm1
	vpaddq	%zmm16, %zmm0, %zmm2
	vpaddq	%zmm14, %zmm0, %zmm4
	addq	$64, %rax
	vpaddq	%zmm10, %zmm0, %zmm7
	vpermt2d	%zmm2, %zmm3, %zmm1
	vpaddq	%zmm15, %zmm0, %zmm2
	vpermt2d	%zmm4, %zmm3, %zmm2
	vpaddq	%zmm12, %zmm0, %zmm4
	vpermt2w	%zmm2, %zmm5, %zmm1
	vpaddq	%zmm13, %zmm0, %zmm2
	vpermt2d	%zmm4, %zmm3, %zmm2
	vpaddq	%zmm11, %zmm0, %zmm4
	vpermt2d	%zmm7, %zmm3, %zmm4
	vpaddq	%zmm9, %zmm0, %zmm0
	vpermt2w	%zmm4, %zmm5, %zmm2
	vpermt2b	%zmm2, %zmm8, %zmm1
	vpaddb	%zmm6, %zmm1, %zmm1
	vmovdqu8	%zmm1, -64(%rax)
	cmpq	%r8, %rax
	jne	.L35
	cmpq	%rcx, %rsi
	je	.L39
.L34:
	vpbroadcastq	%rcx, %zmm0
	vpaddq	.LC13(%rip), %zmm0, %zmm1
	vpaddq	.LC15(%rip), %zmm0, %zmm2
	subq	%rcx, %rsi
	movq	%rsi, %rax
	movl	$64, %esi
	xorl	%edx, %edx
	xorl	%r8d, %r8d
	cmpq	%rax, %rsi
	sbbq	%rdx, %r8
	vpaddq	%zmm17, %zmm0, %zmm17
	cmovc	%rsi, %rax
	vpermt2d	%zmm1, %zmm3, %zmm17
	vpaddq	.LC14(%rip), %zmm0, %zmm1
	vpermt2d	%zmm2, %zmm3, %zmm1
	vpaddq	.LC17(%rip), %zmm0, %zmm2
	vpermt2w	%zmm1, %zmm5, %zmm17
	vpaddq	.LC16(%rip), %zmm0, %zmm1
	vpermt2d	%zmm2, %zmm3, %zmm1
	vpaddq	.LC18(%rip), %zmm0, %zmm2
	vpaddq	.LC19(%rip), %zmm0, %zmm0
	vpermi2d	%zmm0, %zmm2, %zmm3
	vpbroadcastb	%eax, %zmm0
	vpermi2w	%zmm3, %zmm1, %zmm5
	vpermi2b	%zmm5, %zmm17, %zmm8
	vpaddb	%zmm6, %zmm8, %zmm8
	vpcmpub	$6, .LC20(%rip), %zmm0, %k1
	vmovdqu8	%zmm8, (%rdi,%rcx){%k1}
.L39:
	vzeroupper
	ret
	.p2align 4
	.p2align 3
.L37:
	vmovdqa64	.LC1(%rip), %zmm17
	vmovdqa32	.LC3(%rip), %zmm3
	xorl	%ecx, %ecx
	vmovdqa64	.LC6(%rip), %zmm5
	vmovdqa64	.LC11(%rip), %zmm8
	jmp	.L34
	.cfi_endproc
.LFE12:
	.size	fill_bytes, .-fill_bytes
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC22:
	.string	"usage: %s bytes read|write|read-byte|write-byte [reps] [passes]\n"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC23:
	.string	"-byte"
.LC24:
	.string	"bad arguments\n"
.LC25:
	.string	"malloc failed\n"
.LC32:
	.string	"%zu,%s,%ld,%d,%.2f,%llu,%llu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB13:
	.cfi_startproc
	leaq	8(%rsp), %r10
	.cfi_def_cfa 10, 0
	andq	$-64, %rsp
	pushq	-8(%r10)
	pushq	%rbp
	movq	%rsp, %rbp
	.cfi_escape 0x10,0x6,0x2,0x76,0
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%r10
	.cfi_escape 0xf,0x3,0x76,0x58,0x6
	.cfi_escape 0x10,0xf,0x2,0x76,0x78
	.cfi_escape 0x10,0xe,0x2,0x76,0x70
	.cfi_escape 0x10,0xd,0x2,0x76,0x68
	.cfi_escape 0x10,0xc,0x2,0x76,0x60
	pushq	%rbx
	.cfi_escape 0x10,0x3,0x2,0x76,0x50
	movq	%rsi, %rbx
	addq	$-128, %rsp
	movq	%fs:40, %rax
	movq	%rax, -56(%rbp)
	xorl	%eax, %eax
	cmpl	$2, %edi
	jle	.L91
	movl	%edi, %r12d
	movq	8(%rsi), %rdi
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	strtoull@PLT
	movq	16(%rbx), %rdi
	leaq	.LC23(%rip), %rsi
	movq	%rax, %r15
	movzbl	(%rdi), %eax
	movq	%rdi, -144(%rbp)
	movb	%al, -126(%rbp)
	call	strstr@PLT
	movq	%rax, -136(%rbp)
	cmpl	$3, %r12d
	jne	.L92
	movl	$5, -124(%rbp)
	xorl	%r13d, %r13d
.L43:
	testq	%r15, %r15
	je	.L44
	movl	-124(%rbp), %edi
	testl	%edi, %edi
	jle	.L44
	testb	$7, %r15b
	je	.L45
	cmpq	$0, -136(%rbp)
	je	.L44
.L45:
	movq	%r15, %rdi
	call	malloc@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.L93
	cmpb	$119, -126(%rbp)
	leaq	-1(%r15), %rax
	sete	%r12b
	cmpq	$0, -136(%rbp)
	setne	%r14b
	cmpq	$62, %rax
	jbe	.L71
	vmovdqa64	.LC1(%rip), %zmm2
	vmovdqa32	.LC3(%rip), %zmm3
	movq	%r15, %rcx
	movq	%rbx, %rax
	andq	$-64, %rcx
	vmovdqa64	.LC6(%rip), %zmm5
	vmovdqa64	.LC11(%rip), %zmm8
	leaq	(%rbx,%rcx), %rdx
	vmovdqa64	.LC26(%rip), %zmm6
	vmovdqa64	.LC27(%rip), %zmm9
	vmovdqa64	.LC2(%rip), %zmm18
	vmovdqa64	.LC4(%rip), %zmm17
	vmovdqa64	.LC5(%rip), %zmm16
	vmovdqa64	.LC7(%rip), %zmm15
	vmovdqa64	.LC8(%rip), %zmm14
	vmovdqa64	.LC9(%rip), %zmm13
	vmovdqa64	.LC10(%rip), %zmm12
	vmovdqa32	.LC33(%rip), %zmm11
	vmovdqa64	.LC12(%rip), %zmm10
	vmovdqa64	%zmm2, %zmm0
	.p2align 4
	.p2align 3
.L49:
	vpaddq	%zmm18, %zmm0, %zmm1
	vpaddq	%zmm12, %zmm0, %zmm7
	addq	$64, %rax
	vmovdqa32	%zmm0, %zmm4
	vpermt2d	%zmm1, %zmm3, %zmm4
	vpaddq	%zmm17, %zmm0, %zmm1
	vmovdqa64	%zmm4, %zmm19
	vpaddq	%zmm16, %zmm0, %zmm4
	vpermt2d	%zmm4, %zmm3, %zmm1
	vpaddq	%zmm14, %zmm0, %zmm4
	vpermt2w	%zmm1, %zmm5, %zmm19
	vpaddq	%zmm15, %zmm0, %zmm1
	vpermt2d	%zmm4, %zmm3, %zmm1
	vpaddq	%zmm13, %zmm0, %zmm4
	vpermt2d	%zmm7, %zmm3, %zmm4
	vmovdqa64	%zmm19, %zmm7
	vpermt2w	%zmm4, %zmm5, %zmm1
	vpaddq	%zmm10, %zmm0, %zmm0
	vpermt2b	%zmm1, %zmm8, %zmm7
	vgf2p8affineqb	$0, %zmm6, %zmm7, %zmm1
	vpaddb	%zmm7, %zmm1, %zmm1
	vgf2p8affineqb	$0, %zmm9, %zmm1, %zmm1
	vpaddb	%zmm7, %zmm1, %zmm1
	vpaddb	%zmm11, %zmm1, %zmm1
	vmovdqu8	%zmm1, -64(%rax)
	cmpq	%rax, %rdx
	jne	.L49
	cmpq	%r15, %rcx
	je	.L50
.L48:
	vpbroadcastq	%rcx, %zmm0
	vpaddq	.LC15(%rip), %zmm0, %zmm4
	movq	%r15, %rax
	movl	$64, %esi
	subq	%rcx, %rax
	xorl	%edx, %edx
	xorl	%edi, %edi
	cmpq	%rax, %rsi
	sbbq	%rdx, %rdi
	vpaddq	%zmm2, %zmm0, %zmm1
	vpaddq	.LC13(%rip), %zmm0, %zmm2
	cmovc	%rsi, %rax
	vpermt2d	%zmm2, %zmm3, %zmm1
	vpaddq	.LC14(%rip), %zmm0, %zmm2
	vpermt2d	%zmm4, %zmm3, %zmm2
	vpaddq	.LC17(%rip), %zmm0, %zmm4
	vpermt2w	%zmm2, %zmm5, %zmm1
	vpaddq	.LC16(%rip), %zmm0, %zmm2
	vpermt2d	%zmm4, %zmm3, %zmm2
	vpaddq	.LC18(%rip), %zmm0, %zmm4
	vpaddq	.LC19(%rip), %zmm0, %zmm0
	vpermi2d	%zmm0, %zmm4, %zmm3
	vpermi2w	%zmm3, %zmm2, %zmm5
	vpermi2b	%zmm5, %zmm1, %zmm8
	vpbroadcastb	%eax, %zmm1
	vgf2p8affineqb	$0, %zmm6, %zmm8, %zmm0
	vpcmpub	$6, .LC20(%rip), %zmm1, %k1
	vpaddb	%zmm8, %zmm0, %zmm0
	vgf2p8affineqb	$0, %zmm9, %zmm0, %zmm0
	vpaddb	%zmm8, %zmm0, %zmm0
	vpaddb	.LC33(%rip), %zmm0, %zmm0
	vmovdqu8	%zmm0, (%rbx,%rcx){%k1}
.L50:
	xorl	%esi, %esi
	movl	$1, %edi
	movq	%rsi, -88(%rbp)
	leaq	-80(%rbp), %rsi
	vzeroupper
	call	clock_gettime@PLT
	movq	-80(%rbp), %rax
	andb	%r14b, %r12b
	movb	%r12b, -125(%rbp)
	movq	%rax, -104(%rbp)
	movq	-72(%rbp), %rax
	movq	%rax, -112(%rbp)
	jne	.L94
	movq	%r15, %rsi
	cmpb	$119, -126(%rbp)
	je	.L95
	cmpq	$0, -136(%rbp)
	je	.L54
	movq	%rbx, %rdi
	call	sum_bytes
	xorq	%rax, -88(%rbp)
.L52:
	leaq	-80(%rbp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testq	%r13, %r13
	jle	.L89
	vmovsd	.LC29(%rip), %xmm2
.L55:
	movl	$4000000, %r12d
	cmpq	%r12, %r13
	cmovle	%r13, %r12
.L56:
	vmovsd	.LC21(%rip), %xmm6
	movq	%r15, %r14
	xorl	%r13d, %r13d
	vmovsd	%xmm2, -112(%rbp)
	shrq	$3, %r14
	vmovsd	%xmm6, -104(%rbp)
	.p2align 4
	.p2align 3
.L67:
	leaq	-80(%rbp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	vxorpd	%xmm6, %xmm6, %xmm6
	vcvtsi2sdq	-72(%rbp), %xmm6, %xmm0
	vmulsd	-112(%rbp), %xmm0, %xmm0
	vcvtsi2sdq	-80(%rbp), %xmm6, %xmm1
	vaddsd	%xmm1, %xmm0, %xmm5
	vmovsd	%xmm5, -120(%rbp)
	cmpb	$0, -125(%rbp)
	jne	.L96
	cmpb	$119, -126(%rbp)
	je	.L97
	cmpq	$0, -136(%rbp)
	je	.L62
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L63:
	movq	%r15, %rsi
	movq	%rbx, %rdi
	incq	%r10
	call	sum_bytes
	xorq	%rax, -88(%rbp)
	cmpq	%r10, %r12
	jne	.L63
.L59:
	leaq	-80(%rbp), %rsi
	movl	$1, %edi
	incq	%r13
	call	clock_gettime@PLT
	vxorpd	%xmm7, %xmm7, %xmm7
	vcvtsi2sdq	-72(%rbp), %xmm7, %xmm0
	vmulsd	-112(%rbp), %xmm0, %xmm0
	vcvtsi2sdq	-80(%rbp), %xmm7, %xmm1
	vmovsd	-104(%rbp), %xmm2
	vaddsd	%xmm1, %xmm0, %xmm0
	vsubsd	-120(%rbp), %xmm0, %xmm0
	vminsd	%xmm2, %xmm0, %xmm16
	vmovsd	%xmm16, -104(%rbp)
	cmpl	%r13d, -124(%rbp)
	jg	.L67
	movq	%r15, %rsi
	movq	%rbx, %rdi
	call	sum_bytes
	vxorpd	%xmm3, %xmm3, %xmm3
	movq	%r12, %rcx
	movq	%r15, %rsi
	vcvtsi2sdq	%r12, %xmm3, %xmm0
	vcvtusi2sdq	%r15, %xmm3, %xmm1
	movq	%rax, %r9
	pushq	%rax
	pushq	-88(%rbp)
	movq	-144(%rbp), %rdx
	movl	-124(%rbp), %r8d
	leaq	.LC32(%rip), %rdi
	movl	$1, %eax
	vmulsd	%xmm0, %xmm1, %xmm0
	vdivsd	%xmm16, %xmm0, %xmm0
	vdivsd	.LC31(%rip), %xmm0, %xmm0
	call	printf@PLT
	movq	%rbx, %rdi
	call	free@PLT
	popq	%rdx
	popq	%rcx
	xorl	%eax, %eax
.L40:
	movq	-56(%rbp), %rdx
	subq	%fs:40, %rdx
	jne	.L98
	leaq	-48(%rbp), %rsp
	popq	%rbx
	popq	%r10
	.cfi_remember_state
	.cfi_def_cfa 10, 0
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	leaq	-8(%r10), %rsp
	.cfi_def_cfa 7, 8
	ret
.L92:
	.cfi_restore_state
	movq	24(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	call	strtol@PLT
	movl	%eax, -124(%rbp)
	cmpl	$4, %r12d
	je	.L43
	movq	32(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, %r13
	jmp	.L43
	.p2align 4
	.p2align 3
.L96:
	movq	%r13, %r10
	leaq	(%r12,%r13), %r9
	.p2align 4
	.p2align 3
.L58:
	movq	%r10, %rdx
	movq	%r15, %rsi
	movq	%rbx, %rdi
	incq	%r10
	call	fill_bytes
	cmpq	%r9, %r10
	jne	.L58
	jmp	.L59
	.p2align 4
	.p2align 3
.L62:
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.L64:
	movq	%r14, %rsi
	movq	%rbx, %rdi
	incq	%r11
	call	sum_words
	xorq	%rax, -88(%rbp)
	cmpq	%r11, %r12
	jne	.L64
	jmp	.L59
.L97:
	movq	%r15, %r10
	movq	%r13, %r11
	leaq	(%r12,%r13), %r9
	shrq	$3, %r10
	.p2align 4
	.p2align 3
.L61:
	movq	%r11, %rdx
	movq	%r10, %rsi
	movq	%rbx, %rdi
	incq	%r11
	call	fill_words
	cmpq	%r11, %r9
	jne	.L61
	jmp	.L59
.L89:
	vmovsd	.LC29(%rip), %xmm2
	vxorpd	%xmm3, %xmm3, %xmm3
	vcvtsi2sdq	-72(%rbp), %xmm3, %xmm0
	vcvtsi2sdq	-80(%rbp), %xmm3, %xmm1
	movl	$1, %r12d
	vmulsd	%xmm2, %xmm0, %xmm0
	vaddsd	%xmm1, %xmm0, %xmm0
	vcvtsi2sdq	-112(%rbp), %xmm3, %xmm1
	vmulsd	%xmm2, %xmm1, %xmm1
	vcvtsi2sdq	-104(%rbp), %xmm3, %xmm3
	vaddsd	%xmm3, %xmm1, %xmm1
	vsubsd	%xmm1, %xmm0, %xmm0
	vmovsd	.LC30(%rip), %xmm1
	vmaxsd	%xmm2, %xmm0, %xmm0
	vdivsd	%xmm0, %xmm1, %xmm1
	vcvttsd2siq	%xmm1, %r13
	testq	%r13, %r13
	je	.L56
	jmp	.L55
.L91:
	movq	(%rsi), %rdx
	movq	stderr(%rip), %rdi
	leaq	.LC22(%rip), %rsi
	call	fprintf@PLT
.L42:
	movl	$2, %eax
	jmp	.L40
.L94:
	movl	$1, %edx
	movq	%r15, %rsi
	movq	%rbx, %rdi
	call	fill_bytes
	jmp	.L52
.L44:
	movq	stderr(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC24(%rip), %rdi
	call	fwrite@PLT
	jmp	.L42
.L54:
	shrq	$3, %rsi
	movq	%rbx, %rdi
	call	sum_words
	xorq	%rax, -88(%rbp)
	jmp	.L52
.L95:
	shrq	$3, %rsi
	movl	$1, %edx
	movq	%rbx, %rdi
	call	fill_words
	jmp	.L52
.L71:
	vmovdqa64	.LC1(%rip), %zmm2
	vmovdqa32	.LC3(%rip), %zmm3
	xorl	%ecx, %ecx
	vmovdqa64	.LC6(%rip), %zmm5
	vmovdqa64	.LC11(%rip), %zmm8
	vmovdqa64	.LC26(%rip), %zmm6
	vmovdqa64	.LC27(%rip), %zmm9
	jmp	.L48
.L93:
	movq	stderr(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC25(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %eax
	jmp	.L40
.L98:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE13:
	.size	main, .-main
	.section	.rodata
	.align 64
.LC0:
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	2
	.byte	2
	.byte	2
	.byte	2
	.byte	3
	.byte	3
	.byte	3
	.byte	3
	.byte	4
	.byte	4
	.byte	4
	.byte	4
	.byte	5
	.byte	5
	.byte	5
	.byte	5
	.byte	6
	.byte	6
	.byte	6
	.byte	6
	.byte	7
	.byte	7
	.byte	7
	.byte	7
	.byte	8
	.byte	8
	.byte	8
	.byte	8
	.byte	9
	.byte	9
	.byte	9
	.byte	9
	.byte	10
	.byte	10
	.byte	10
	.byte	10
	.byte	11
	.byte	11
	.byte	11
	.byte	11
	.byte	12
	.byte	12
	.byte	12
	.byte	12
	.byte	13
	.byte	13
	.byte	13
	.byte	13
	.byte	14
	.byte	14
	.byte	14
	.byte	14
	.byte	15
	.byte	15
	.byte	15
	.byte	15
	.align 64
.LC1:
	.quad	0
	.quad	1
	.quad	2
	.quad	3
	.quad	4
	.quad	5
	.quad	6
	.quad	7
	.align 64
.LC2:
	.quad	8
	.quad	8
	.quad	8
	.quad	8
	.quad	8
	.quad	8
	.quad	8
	.quad	8
	.align 64
.LC3:
	.long	0
	.long	2
	.long	4
	.long	6
	.long	8
	.long	10
	.long	12
	.long	14
	.long	16
	.long	18
	.long	20
	.long	22
	.long	24
	.long	26
	.long	28
	.long	30
	.align 64
.LC4:
	.quad	16
	.quad	16
	.quad	16
	.quad	16
	.quad	16
	.quad	16
	.quad	16
	.quad	16
	.align 64
.LC5:
	.quad	24
	.quad	24
	.quad	24
	.quad	24
	.quad	24
	.quad	24
	.quad	24
	.quad	24
	.align 64
.LC6:
	.value	0
	.value	2
	.value	4
	.value	6
	.value	8
	.value	10
	.value	12
	.value	14
	.value	16
	.value	18
	.value	20
	.value	22
	.value	24
	.value	26
	.value	28
	.value	30
	.value	32
	.value	34
	.value	36
	.value	38
	.value	40
	.value	42
	.value	44
	.value	46
	.value	48
	.value	50
	.value	52
	.value	54
	.value	56
	.value	58
	.value	60
	.value	62
	.align 64
.LC7:
	.quad	32
	.quad	32
	.quad	32
	.quad	32
	.quad	32
	.quad	32
	.quad	32
	.quad	32
	.align 64
.LC8:
	.quad	40
	.quad	40
	.quad	40
	.quad	40
	.quad	40
	.quad	40
	.quad	40
	.quad	40
	.align 64
.LC9:
	.quad	48
	.quad	48
	.quad	48
	.quad	48
	.quad	48
	.quad	48
	.quad	48
	.quad	48
	.align 64
.LC10:
	.quad	56
	.quad	56
	.quad	56
	.quad	56
	.quad	56
	.quad	56
	.quad	56
	.quad	56
	.align 64
.LC11:
	.byte	0
	.byte	2
	.byte	4
	.byte	6
	.byte	8
	.byte	10
	.byte	12
	.byte	14
	.byte	16
	.byte	18
	.byte	20
	.byte	22
	.byte	24
	.byte	26
	.byte	28
	.byte	30
	.byte	32
	.byte	34
	.byte	36
	.byte	38
	.byte	40
	.byte	42
	.byte	44
	.byte	46
	.byte	48
	.byte	50
	.byte	52
	.byte	54
	.byte	56
	.byte	58
	.byte	60
	.byte	62
	.byte	64
	.byte	66
	.byte	68
	.byte	70
	.byte	72
	.byte	74
	.byte	76
	.byte	78
	.byte	80
	.byte	82
	.byte	84
	.byte	86
	.byte	88
	.byte	90
	.byte	92
	.byte	94
	.byte	96
	.byte	98
	.byte	100
	.byte	102
	.byte	104
	.byte	106
	.byte	108
	.byte	110
	.byte	112
	.byte	114
	.byte	116
	.byte	118
	.byte	120
	.byte	122
	.byte	124
	.byte	126
	.align 64
.LC12:
	.quad	64
	.quad	64
	.quad	64
	.quad	64
	.quad	64
	.quad	64
	.quad	64
	.quad	64
	.align 64
.LC13:
	.quad	8
	.quad	9
	.quad	10
	.quad	11
	.quad	12
	.quad	13
	.quad	14
	.quad	15
	.align 64
.LC14:
	.quad	16
	.quad	17
	.quad	18
	.quad	19
	.quad	20
	.quad	21
	.quad	22
	.quad	23
	.align 64
.LC15:
	.quad	24
	.quad	25
	.quad	26
	.quad	27
	.quad	28
	.quad	29
	.quad	30
	.quad	31
	.align 64
.LC16:
	.quad	32
	.quad	33
	.quad	34
	.quad	35
	.quad	36
	.quad	37
	.quad	38
	.quad	39
	.align 64
.LC17:
	.quad	40
	.quad	41
	.quad	42
	.quad	43
	.quad	44
	.quad	45
	.quad	46
	.quad	47
	.align 64
.LC18:
	.quad	48
	.quad	49
	.quad	50
	.quad	51
	.quad	52
	.quad	53
	.quad	54
	.quad	55
	.align 64
.LC19:
	.quad	56
	.quad	57
	.quad	58
	.quad	59
	.quad	60
	.quad	61
	.quad	62
	.quad	63
	.align 64
.LC20:
	.byte	0
	.byte	1
	.byte	2
	.byte	3
	.byte	4
	.byte	5
	.byte	6
	.byte	7
	.byte	8
	.byte	9
	.byte	10
	.byte	11
	.byte	12
	.byte	13
	.byte	14
	.byte	15
	.byte	16
	.byte	17
	.byte	18
	.byte	19
	.byte	20
	.byte	21
	.byte	22
	.byte	23
	.byte	24
	.byte	25
	.byte	26
	.byte	27
	.byte	28
	.byte	29
	.byte	30
	.byte	31
	.byte	32
	.byte	33
	.byte	34
	.byte	35
	.byte	36
	.byte	37
	.byte	38
	.byte	39
	.byte	40
	.byte	41
	.byte	42
	.byte	43
	.byte	44
	.byte	45
	.byte	46
	.byte	47
	.byte	48
	.byte	49
	.byte	50
	.byte	51
	.byte	52
	.byte	53
	.byte	54
	.byte	55
	.byte	56
	.byte	57
	.byte	58
	.byte	59
	.byte	60
	.byte	61
	.byte	62
	.byte	63
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC21:
	.long	966823146
	.long	1177108057
	.section	.rodata
	.align 64
.LC26:
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.align 64
.LC27:
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.byte	32
	.byte	16
	.byte	8
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	0
	.section	.rodata.cst8
	.align 8
.LC29:
	.long	-400107883
	.long	1041313291
	.align 8
.LC30:
	.long	-1717986918
	.long	1069128089
	.align 8
.LC31:
	.long	0
	.long	1104006501
	.section	.rodata
	.align 64
.LC33:
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.long	185273099
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
