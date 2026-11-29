	.file	"subnormal.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	"now_sec", @function
"now_sec":
.LFB537:
	.cfi_startproc
	sub	rsp, 40
	.cfi_def_cfa_offset 48
	mov	edi, 1
	mov	rsi, QWORD PTR fs:40
	mov	QWORD PTR 24[rsp], rsi
	mov	rsi, rsp
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 8[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC0[rip]
	cvtsi2sd	xmm1, QWORD PTR [rsp]
	addsd	xmm0, xmm1
	mov	rax, QWORD PTR 24[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L5
	add	rsp, 40
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L5:
	.cfi_restore_state
	call	"__stack_chk_fail"@PLT
	.cfi_endproc
.LFE537:
	.size	"now_sec", .-"now_sec"
	.p2align 4
	.globl	"dead_loop"
	.type	"dead_loop", @function
"dead_loop":
.LFB540:
	.cfi_startproc
	ret
	.cfi_endproc
.LFE540:
	.size	"dead_loop", .-"dead_loop"
	.p2align 4
	.globl	"live_loop"
	.type	"live_loop", @function
"live_loop":
.LFB541:
	.cfi_startproc
	test	edi, edi
	jle	.L10
	movss	xmm0, DWORD PTR .LC1[rip]
	movss	xmm1, DWORD PTR .LC2[rip]
	xor	eax, eax
	test	dil, 1
	je	.L9
	movaps	xmm0, xmm1
	mov	eax, 1
	cmp	edi, 1
	je	.L8
	.p2align 4
	.p2align 4
	.p2align 3
.L9:
	mulss	xmm0, xmm1
	add	eax, 2
	mulss	xmm0, xmm1
	cmp	edi, eax
	jne	.L9
.L8:
	movss	DWORD PTR "g_sink"[rip], xmm0
	ret
	.p2align 4,,10
	.p2align 3
.L10:
	movss	xmm0, DWORD PTR .LC1[rip]
	movss	DWORD PTR "g_sink"[rip], xmm0
	ret
	.cfi_endproc
.LFE541:
	.size	"live_loop", .-"live_loop"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC4:
	.base64	"0L3QvtGA0LzQsNC70YzQvdC+0LUA"
.LC5:
	.base64	"0L3QtSDQvdC+0YDQvNCw0LvRjNC90L7QtQA="
.LC6:
	.string	"PASS"
.LC7:
	.string	"FAIL"
.LC8:
	.string	"ftz"
.LC9:
	.string	"base"
.LC10:
	.string	"check"
.LC16:
	.base64	"0YHRg9Cx0L3QvtGA0LzQsNC70YzQvdC+0LUA"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC17:
	.string	"base  keep 1e-38 -> %.9g (%s)\n"
	.align 8
.LC18:
	.string	"base  keep 1.0   -> %.9g (%s)\n"
	.section	.rodata.str1.1
.LC19:
	.string	"base  decay 0.5  -> %.9g\n"
.LC20:
	.string	"ftz+daz keep     -> %.9g\n"
.LC21:
	.string	"sweep"
.LC22:
	.string	"config,block,start,seconds"
.LC23:
	.string	"subnormal"
.LC24:
	.string	"%s,%d,%s,%.6f\n"
.LC25:
	.string	"dead"
	.section	.rodata.str1.8
	.align 8
.LC26:
	.base64	"ZGVhZF9sb29wKCVkKSA9ICUuNmYgcyAo0YLQtdC70L4g0LLRi9Cx0YDQvtGI0LXQvdC+KQoA"
	.align 8
.LC27:
	.base64	"bGl2ZV9sb29wKCVkKSA9ICUuNmYgcyAo0LfQsNC/0LjRgdGMINCyIHZvbGF0aWxlKQoA"
	.section	.rodata.str1.1
.LC28:
	.string	"g_sink = %.9g\n"
.LC29:
	.string	"bench"
.LC30:
	.string	"default"
.LC31:
	.string	"ftz+daz"
.LC32:
	.string	"daz"
.LC33:
	.string	"unknown config: %s\n"
.LC34:
	.string	"# config=%s mxcsr=0x%08x\n"
.LC35:
	.string	"normal"
.LC36:
	.string	"%s,%s,%s,%d,%.6f,%.9g,%.9g\n"
	.section	.rodata.str1.8
	.align 8
.LC37:
	.string	"usage: %s check|dead|sweep|bench <base|default|ftz+daz|ftz|daz>\n"
	.align 8
.LC38:
	.base64	"0L3QtSDRgdGD0LHQvdC+0YDQvNCw0LvRjNC90L7QtQA="
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB547:
	.cfi_startproc
	sub	rsp, 216
	.cfi_def_cfa_offset 224
	mov	QWORD PTR 176[rsp], rbp
	mov	QWORD PTR 208[rsp], r15
	.cfi_offset 6, -48
	.cfi_offset 15, -16
	mov	rbp, QWORD PTR fs:40
	mov	QWORD PTR 152[rsp], rbp
	mov	rbp, rsi
	cmp	edi, 1
	jle	.L18
	mov	QWORD PTR 168[rsp], rbx
	.cfi_offset 3, -56
	mov	rbx, QWORD PTR 8[rbp]
	lea	rsi, .LC10[rip]
	mov	QWORD PTR 184[rsp], r12
	.cfi_offset 12, -40
	mov	r12d, edi
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L121
	lea	rsi, .LC21[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	je	.L122
	lea	rsi, .LC25[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	je	.L123
	lea	rsi, .LC29[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	jne	.L120
	mov	QWORD PTR 192[rsp], r13
	mov	QWORD PTR 200[rsp], r14
	stmxcsr	DWORD PTR 68[rsp]
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	mov	r13d, DWORD PTR 68[rsp]
	cmp	r12d, 2
	je	.L45
	mov	rbx, QWORD PTR 16[rbp]
	lea	rsi, .LC30[rip]
	mov	ebp, r13d
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L46
	lea	rsi, .LC9[rip]
	mov	rdi, rbx
	and	ebp, -32833
	call	"strcmp"@PLT
	test	eax, eax
	je	.L46
	lea	rsi, .LC31[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L124
	lea	rsi, .LC8[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L125
	lea	rsi, .LC32[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	jne	.L49
	or	ebp, 64
	jmp	.L46
.L120:
	.cfi_restore 13
	.cfi_restore 14
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_restore 3
	mov	r12, QWORD PTR 184[rsp]
	.cfi_restore 12
.L18:
	mov	rdx, QWORD PTR 0[rbp]
	mov	rdi, QWORD PTR "stderr"[rip]
	xor	eax, eax
	mov	r15d, 2
	lea	rsi, .LC37[rip]
	call	"fprintf"@PLT
.L17:
	mov	rax, QWORD PTR 152[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L126
	mov	eax, r15d
	mov	rbp, QWORD PTR 176[rsp]
	mov	r15, QWORD PTR 208[rsp]
	add	rsp, 216
	.cfi_def_cfa_offset 8
	ret
.L121:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	stmxcsr	DWORD PTR 92[rsp]
	mov	ecx, DWORD PTR 92[rsp]
	mov	edx, 97657
	movss	xmm1, DWORD PTR .LC2[rip]
.L20:
	movss	xmm0, DWORD PTR .LC3[rip]
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L21:
	mulss	xmm0, xmm1
	mulss	xmm0, xmm1
	sub	eax, 2
	jne	.L21
	movss	DWORD PTR "g_sink"[rip], xmm0
	sub	rdx, 1
	jne	.L20
	mov	edx, 97657
.L22:
	movss	xmm2, DWORD PTR .LC1[rip]
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L23:
	mulss	xmm2, xmm1
	mulss	xmm2, xmm1
	sub	eax, 2
	jne	.L23
	movss	DWORD PTR "g_sink"[rip], xmm2
	sub	rdx, 1
	jne	.L22
	movss	xmm5, DWORD PTR .LC3[rip]
	movss	xmm4, DWORD PTR .LC11[rip]
	mov	eax, 100000000
.L24:
	mulss	xmm5, xmm4
	mulss	xmm5, xmm4
	sub	rax, 2
	jne	.L24
	mov	eax, ecx
	movss	DWORD PTR "g_sink"[rip], xmm5
	or	eax, 32832
	mov	DWORD PTR 88[rsp], eax
	ldmxcsr	DWORD PTR 88[rsp]
	mov	edx, 97657
.L25:
	movss	xmm3, DWORD PTR .LC3[rip]
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L26:
	mulss	xmm3, xmm1
	mulss	xmm3, xmm1
	sub	eax, 2
	jne	.L26
	movss	DWORD PTR "g_sink"[rip], xmm3
	sub	rdx, 1
	jne	.L25
	mov	DWORD PTR 84[rsp], ecx
	ldmxcsr	DWORD PTR 84[rsp]
	movaps	xmm1, xmm0
	movaps	xmm7, xmm2
	andps	xmm1, XMMWORD PTR .LC12[rip]
	comiss	xmm1, DWORD PTR .LC13[rip]
	pxor	xmm1, xmm1
	movss	DWORD PTR 32[rsp], xmm3
	movss	xmm4, DWORD PTR "g_sink"[rip]
	andps	xmm7, XMMWORD PTR .LC12[rip]
	movss	DWORD PTR 16[rsp], xmm5
	movss	DWORD PTR 8[rsp], xmm2
	setb	al
	comiss	xmm0, xmm1
	movss	DWORD PTR [rsp], xmm7
	cvtss2sd	xmm0, xmm0
	setne	dl
	and	eax, edx
	comiss	xmm5, xmm1
	sete	bl
	comiss	xmm3, xmm1
	sete	dl
	and	ebx, edx
	comiss	xmm4, DWORD PTR .LC15[rip]
	setne	dl
	and	ebx, edx
	comiss	xmm7, DWORD PTR .LC13[rip]
	setnb	dl
	and	ebx, edx
	and	ebx, eax
	test	al, al
	jne	.L127
	lea	rsi, .LC38[rip]
	lea	rdi, .LC17[rip]
	mov	eax, 1
	call	"printf"@PLT
	movss	xmm0, DWORD PTR .LC13[rip]
	comiss	xmm0, DWORD PTR [rsp]
	movss	xmm2, DWORD PTR 8[rsp]
	movss	xmm5, DWORD PTR 16[rsp]
	movss	xmm3, DWORD PTR 32[rsp]
	jbe	.L128
	lea	rsi, .LC5[rip]
	lea	rdi, .LC18[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, xmm2
	movss	DWORD PTR 8[rsp], xmm3
	movss	DWORD PTR [rsp], xmm5
	call	"printf"@PLT
	lea	rdi, .LC19[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, DWORD PTR [rsp]
	call	"printf"@PLT
	pxor	xmm0, xmm0
	lea	rdi, .LC20[rip]
	mov	eax, 1
	cvtss2sd	xmm0, DWORD PTR 8[rsp]
	call	"printf"@PLT
	lea	rdi, .LC7[rip]
	jmp	.L30
.L45:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	mov	ebp, r13d
	lea	rbx, .LC9[rip]
	and	ebp, -32833
.L46:
	mov	DWORD PTR 64[rsp], ebp
	ldmxcsr	DWORD PTR 64[rsp]
	stmxcsr	DWORD PTR 60[rsp]
	xor	eax, eax
	mov	ecx, DWORD PTR 60[rsp]
	mov	rdi, QWORD PTR "stderr"[rip]
	mov	rdx, rbx
	lea	rsi, .LC34[rip]
	call	"fprintf"@PLT
	movss	xmm4, DWORD PTR .LC11[rip]
	movss	xmm1, DWORD PTR .LC2[rip]
	xor	ecx, ecx
	movabs	rax, 4575657221415560174
	mov	QWORD PTR 120[rsp], rax
	lea	rax, .LC23[rip]
	mov	QWORD PTR 128[rsp], rax
	lea	rax, .LC35[rip]
	mov	QWORD PTR 136[rsp], rax
.L57:
	mov	eax, ecx
	mov	edx, 4883
	movss	xmm2, DWORD PTR 120[rsp+rax*4]
.L51:
	movaps	xmm0, xmm2
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L52:
	mulss	xmm0, xmm1
	mulss	xmm0, xmm1
	sub	eax, 2
	jne	.L52
	movss	DWORD PTR "g_sink"[rip], xmm0
	sub	rdx, 1
	jne	.L51
	sub	ecx, 1
	je	.L113
	mov	ecx, 1
	jmp	.L57
.L113:
	mov	ecx, 1
	xor	edx, edx
.L55:
	mov	eax, edx
	movss	xmm0, DWORD PTR 120[rsp+rax*4]
	mov	eax, 5000000
.L54:
	mulss	xmm0, xmm4
	mulss	xmm0, xmm4
	sub	rax, 2
	jne	.L54
	sub	edx, 1
	movss	DWORD PTR "g_sink"[rip], xmm0
	je	.L129
	mov	edx, ecx
	jmp	.L55
.L129:
	sub	ecx, 1
	jne	.L113
	mov	DWORD PTR 40[rsp], r13d
	movsd	xmm7, QWORD PTR .LC0[rip]
	lea	r14, 96[rsp]
	mov	r12d, 1
	mov	DWORD PTR 44[rsp], r15d
	movsd	QWORD PTR [rsp], xmm7
.L58:
	mov	eax, r12d
	xor	r13d, r13d
	and	eax, 1
	mov	DWORD PTR 36[rsp], eax
.L67:
	xor	r15d, r15d
.L64:
	mov	rsi, r14
	mov	edi, 1
	mov	ebp, DWORD PTR 36[rsp]
	movss	DWORD PTR 32[rsp], xmm4
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	pxor	xmm7, xmm7
	mulsd	xmm0, QWORD PTR [rsp]
	xor	ebp, r15d
	test	r13, r13
	cvtsi2sd	xmm7, QWORD PTR 96[rsp]
	movss	xmm4, DWORD PTR 32[rsp]
	movss	xmm3, DWORD PTR .LC2[rip]
	movsd	QWORD PTR 8[rsp], xmm7
	movsd	QWORD PTR 16[rsp], xmm0
	je	.L130
	movss	xmm1, DWORD PTR 120[rsp+rbp*4]
	mov	eax, 100000000
	.p2align 4
	.p2align 4
	.p2align 3
.L63:
	mulss	xmm1, xmm4
	mulss	xmm1, xmm4
	sub	rax, 2
	jne	.L63
	movss	DWORD PTR "g_sink"[rip], xmm1
.L62:
	mov	rsi, r14
	mov	edi, 1
	movss	DWORD PTR 24[rsp], xmm4
	movss	DWORD PTR 32[rsp], xmm1
	call	"clock_gettime"@PLT
	pxor	xmm2, xmm2
	pxor	xmm0, xmm0
	mov	r8d, r12d
	cvtsi2sd	xmm2, QWORD PTR 104[rsp]
	mulsd	xmm2, QWORD PTR [rsp]
	cvtsi2sd	xmm0, QWORD PTR 96[rsp]
	subsd	xmm0, QWORD PTR 16[rsp]
	subsd	xmm2, QWORD PTR 8[rsp]
	lea	rax, "profile_name"[rip]
	pxor	xmm1, xmm1
	mov	rsi, rbx
	mov	rdx, QWORD PTR [rax+r13*8]
	mov	rcx, QWORD PTR 128[rsp+rbp*8]
	lea	rdi, .LC36[rip]
	mov	eax, 3
	cvtss2sd	xmm1, DWORD PTR 32[rsp]
	addsd	xmm0, xmm2
	pxor	xmm2, xmm2
	cvtss2sd	xmm2, DWORD PTR "g_sink"[rip]
	call	"printf"@PLT
	cmp	r15d, 1
	movss	xmm4, DWORD PTR 24[rsp]
	jne	.L80
	cmp	r13, 1
	je	.L65
	mov	r13d, 1
	jmp	.L67
.L80:
	mov	r15d, 1
	jmp	.L64
.L130:
	movss	xmm0, DWORD PTR 120[rsp+rbp*4]
	mov	edx, 97657
.L60:
	movaps	xmm1, xmm0
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L61:
	mulss	xmm1, xmm3
	mulss	xmm1, xmm3
	sub	eax, 2
	jne	.L61
	movss	DWORD PTR "g_sink"[rip], xmm1
	sub	rdx, 1
	jne	.L60
	jmp	.L62
.L65:
	add	r12d, 1
	cmp	r12d, 6
	jne	.L58
	mov	r13d, DWORD PTR 40[rsp]
	mov	r15d, DWORD PTR 44[rsp]
	mov	DWORD PTR 56[rsp], r13d
	ldmxcsr	DWORD PTR 56[rsp]
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_restore 3
	mov	r12, QWORD PTR 184[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 192[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
	jmp	.L17
.L123:
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	call	"now_sec"
	movsd	QWORD PTR [rsp], xmm0
	call	"now_sec"
	movapd	xmm5, xmm0
	subsd	xmm5, QWORD PTR [rsp]
	movq	rbp, xmm5
	call	"now_sec"
	mov	edi, 1000000000
	movsd	QWORD PTR [rsp], xmm0
	call	"live_loop"
	call	"now_sec"
	mov	esi, 1000000000
	mov	eax, 1
	lea	rdi, .LC26[rip]
	movq	rbx, xmm0
	movq	xmm0, rbp
	call	"printf"@PLT
	movq	xmm6, rbx
	subsd	xmm6, QWORD PTR [rsp]
	mov	esi, 1000000000
	lea	rdi, .LC27[rip]
	mov	eax, 1
	movapd	xmm0, xmm6
	call	"printf"@PLT
	pxor	xmm0, xmm0
	mov	eax, 1
	lea	rdi, .LC28[rip]
	cvtss2sd	xmm0, DWORD PTR "g_sink"[rip]
	call	"printf"@PLT
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_remember_state
	.cfi_restore 3
	mov	r12, QWORD PTR 184[rsp]
	.cfi_restore 12
	jmp	.L17
.L122:
	.cfi_restore_state
	movabs	rax, 4398046511360
	mov	QWORD PTR 192[rsp], r13
	movabs	rdx, 281474976714752
	mov	QWORD PTR 128[rsp], rax
	mov	QWORD PTR 200[rsp], r14
	mov	QWORD PTR 136[rsp], rdx
	stmxcsr	DWORD PTR 80[rsp]
	lea	rdi, .LC22[rip]
	mov	r12d, DWORD PTR 80[rsp]
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	"puts"@PLT
	lea	rsi, .LC9[rip]
	mov	ecx, r15d
	movsd	xmm7, QWORD PTR .LC0[rip]
	mov	r13d, r12d
	mov	QWORD PTR 24[rsp], rsi
	mov	edx, r12d
	lea	r14, 96[rsp]
	and	r13d, -32833
	movss	xmm1, DWORD PTR .LC2[rip]
	movsd	QWORD PTR [rsp], xmm7
	xor	r12d, r12d
	mov	eax, r13d
	mov	r15d, r13d
.L43:
	mov	DWORD PTR 76[rsp], eax
	ldmxcsr	DWORD PTR 76[rsp]
	xor	eax, eax
	mov	DWORD PTR 36[rsp], r15d
	mov	DWORD PTR 40[rsp], r12d
.L33:
	mov	DWORD PTR 44[rsp], edx
	mov	r12d, 3
	mov	ebp, eax
	mov	DWORD PTR 48[rsp], eax
	mov	DWORD PTR 52[rsp], ecx
	movss	DWORD PTR 32[rsp], xmm1
.L41:
	xor	ebx, ebx
.L39:
	movabs	rax, 4575657221415560174
	mov	r13d, ebx
	mov	rsi, r14
	mov	edi, 1
	mov	QWORD PTR 112[rsp], rax
	movss	xmm0, DWORD PTR 112[rsp+r13*4]
	mov	r15d, DWORD PTR 128[rsp+rbp*4]
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	pxor	xmm6, xmm6
	mulsd	xmm0, QWORD PTR [rsp]
	cvtsi2sd	xmm6, QWORD PTR 96[rsp]
	movsxd	rcx, r15d
	movsd	QWORD PTR 8[rsp], xmm6
	movsd	QWORD PTR 16[rsp], xmm0
	movss	xmm0, DWORD PTR 112[rsp+r13*4]
	test	r15d, r15d
	jle	.L116
	movss	xmm1, DWORD PTR 32[rsp]
	xor	edx, edx
	.p2align 4
	.p2align 3
.L37:
	xor	eax, eax
	test	r15b, 1
	je	.L35
	mulss	xmm0, xmm1
	mov	eax, 1
	cmp	r15d, 1
	je	.L115
	.p2align 4
	.p2align 4
	.p2align 3
.L35:
	mulss	xmm0, xmm1
	add	eax, 2
	mulss	xmm0, xmm1
	cmp	r15d, eax
	jne	.L35
.L115:
	add	rdx, rcx
	movss	DWORD PTR "g_sink"[rip], xmm0
	cmp	rdx, 99999999
	jg	.L36
	movss	xmm0, DWORD PTR 112[rsp+r13*4]
	jmp	.L37
.L36:
	mov	rsi, r14
	mov	edi, 1
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	pxor	xmm2, xmm2
	mulsd	xmm0, QWORD PTR [rsp]
	cvtsi2sd	xmm2, QWORD PTR 96[rsp]
	subsd	xmm2, QWORD PTR 16[rsp]
	subsd	xmm0, QWORD PTR 8[rsp]
	addsd	xmm0, xmm2
	test	ebx, ebx
	je	.L131
	mov	rsi, QWORD PTR 24[rsp]
	mov	edx, r15d
	lea	rcx, .LC35[rip]
	lea	rdi, .LC24[rip]
	mov	eax, 1
	call	"printf"@PLT
	sub	r12d, 1
	jne	.L41
	mov	eax, DWORD PTR 48[rsp]
	mov	edx, DWORD PTR 44[rsp]
	mov	ecx, DWORD PTR 52[rsp]
	movss	xmm1, DWORD PTR 32[rsp]
	add	eax, 1
	cmp	eax, 4
	jne	.L33
	mov	r15d, DWORD PTR 36[rsp]
	cmp	DWORD PTR 40[rsp], 1
	jne	.L132
	mov	DWORD PTR 72[rsp], edx
	mov	r15d, ecx
	ldmxcsr	DWORD PTR 72[rsp]
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_remember_state
	.cfi_restore 3
	mov	r12, QWORD PTR 184[rsp]
	.cfi_restore 12
	mov	r13, QWORD PTR 192[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
	jmp	.L17
	.p2align 4,,10
	.p2align 3
.L131:
	.cfi_restore_state
	mov	rsi, QWORD PTR 24[rsp]
	mov	edx, r15d
	lea	rcx, .LC23[rip]
	lea	rdi, .LC24[rip]
	mov	eax, 1
	mov	ebx, 1
	call	"printf"@PLT
	jmp	.L39
.L132:
	mov	eax, r15d
	lea	rsi, .LC8[rip]
	mov	r12d, ebx
	mov	QWORD PTR 24[rsp], rsi
	or	ah, -128
	jmp	.L43
.L124:
	mov	ebp, r13d
	or	ebp, 32832
	jmp	.L46
.L126:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	mov	QWORD PTR 168[rsp], rbx
	mov	QWORD PTR 184[rsp], r12
	mov	QWORD PTR 192[rsp], r13
	mov	QWORD PTR 200[rsp], r14
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	"__stack_chk_fail"@PLT
.L116:
	mov	rbp, r13
.L34:
	movss	DWORD PTR "g_sink"[rip], xmm0
	movss	xmm0, DWORD PTR 112[rsp+rbp*4]
	jmp	.L34
.L128:
	.cfi_restore 13
	.cfi_restore 14
	lea	rsi, .LC4[rip]
.L29:
	lea	rdi, .LC18[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	movss	DWORD PTR 8[rsp], xmm3
	cvtss2sd	xmm0, xmm2
	movss	DWORD PTR [rsp], xmm5
	call	"printf"@PLT
	lea	rdi, .LC19[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, DWORD PTR [rsp]
	call	"printf"@PLT
	pxor	xmm0, xmm0
	lea	rdi, .LC20[rip]
	mov	eax, 1
	cvtss2sd	xmm0, DWORD PTR 8[rsp]
	call	"printf"@PLT
	test	bl, bl
	lea	rdi, .LC6[rip]
	lea	rax, .LC7[rip]
	cmove	rdi, rax
.L30:
	call	"puts"@PLT
	xor	ebx, 1
	mov	r12, QWORD PTR 184[rsp]
	.cfi_remember_state
	.cfi_restore 12
	movzx	r15d, bl
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_restore 3
	jmp	.L17
.L127:
	.cfi_restore_state
	lea	rsi, .LC16[rip]
	lea	rdi, .LC17[rip]
	mov	eax, 1
	call	"printf"@PLT
	movss	xmm0, DWORD PTR .LC13[rip]
	comiss	xmm0, DWORD PTR [rsp]
	lea	rsi, .LC5[rip]
	lea	rax, .LC4[rip]
	movss	xmm3, DWORD PTR 32[rsp]
	movss	xmm5, DWORD PTR 16[rsp]
	movss	xmm2, DWORD PTR 8[rsp]
	cmovbe	rsi, rax
	jmp	.L29
.L125:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	or	ebp, 32768
	jmp	.L46
.L49:
	mov	rdi, QWORD PTR "stderr"[rip]
	mov	rdx, rbx
	lea	rsi, .LC33[rip]
	xor	eax, eax
	call	"fprintf"@PLT
	mov	edi, 2
	call	"exit"@PLT
	.cfi_endproc
.LFE547:
	.size	"main", .-"main"
	.section	.rodata.str1.1
.LC39:
	.string	"keep"
.LC40:
	.string	"decay"
	.section	.data.rel.ro.local,"aw"
	.align 16
	.type	"profile_name", @object
	.size	"profile_name", 16
"profile_name":
	.quad	.LC39
	.quad	.LC40
	.local	"g_sink"
	.comm	"g_sink",4,4
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	-400107883
	.long	1041313291
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC1:
	.long	1065353216
	.align 4
.LC2:
	.long	1065353199
	.align 4
.LC3:
	.long	7136238
	.align 4
.LC11:
	.long	1056964608
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC12:
	.long	2147483647
	.long	0
	.long	0
	.long	0
	.section	.rodata.cst4
	.align 4
.LC13:
	.long	8388608
	.align 4
.LC15:
	.long	1178657792
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
