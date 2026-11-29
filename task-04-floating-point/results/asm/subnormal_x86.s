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
	.base64	"0YHRg9Cx0L3QvtGA0LzQsNC70YzQvdC+0LUA"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.base64	"0L3QtSDRgdGD0LHQvdC+0YDQvNCw0LvRjNC90L7QtQA="
	.section	.rodata.str1.1
.LC6:
	.base64	"0L3QvtGA0LzQsNC70YzQvdC+0LUA"
.LC7:
	.base64	"0L3QtSDQvdC+0YDQvNCw0LvRjNC90L7QtQA="
.LC8:
	.string	"PASS"
.LC9:
	.string	"FAIL"
.LC10:
	.string	"ftz"
.LC11:
	.string	"base"
.LC12:
	.string	"check"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"base  keep 1e-38 -> %.9g (%s)\n"
	.align 8
.LC20:
	.string	"base  keep 1.0   -> %.9g (%s)\n"
	.section	.rodata.str1.1
.LC21:
	.string	"base  decay 0.5  -> %.9g\n"
.LC22:
	.string	"ftz+daz keep     -> %.9g\n"
.LC23:
	.string	"sweep"
.LC24:
	.string	"config,block,start,seconds"
.LC25:
	.string	"subnormal"
.LC26:
	.string	"%s,%d,%s,%.6f\n"
.LC27:
	.string	"dead"
	.section	.rodata.str1.8
	.align 8
.LC28:
	.base64	"ZGVhZF9sb29wKCVkKSA9ICUuNmYgcyAo0YLQtdC70L4g0LLRi9Cx0YDQvtGI0LXQvdC+KQoA"
	.align 8
.LC29:
	.base64	"bGl2ZV9sb29wKCVkKSA9ICUuNmYgcyAo0LfQsNC/0LjRgdGMINCyIHZvbGF0aWxlKQoA"
	.section	.rodata.str1.1
.LC30:
	.string	"g_sink = %.9g\n"
.LC31:
	.string	"bench"
.LC32:
	.string	"default"
.LC33:
	.string	"ftz+daz"
.LC34:
	.string	"daz"
.LC35:
	.string	"unknown config: %s\n"
.LC36:
	.string	"# config=%s mxcsr=0x%08x\n"
.LC37:
	.string	"normal"
.LC38:
	.string	"%s,%s,%s,%d,%.6f,%.9g,%.9g\n"
	.section	.rodata.str1.8
	.align 8
.LC39:
	.string	"usage: %s check|dead|sweep|bench <base|default|ftz+daz|ftz|daz>\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	"main"
	.type	"main", @function
"main":
.LFB547:
	.cfi_startproc
	sub	rsp, 216
	.cfi_def_cfa_offset 224
	mov	QWORD PTR 184[rsp], r12
	mov	QWORD PTR 208[rsp], r15
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	mov	r12, QWORD PTR fs:40
	mov	QWORD PTR 152[rsp], r12
	mov	r12, rsi
	cmp	edi, 1
	jle	.L18
	mov	QWORD PTR 176[rsp], rbp
	.cfi_offset 6, -48
	mov	rbp, QWORD PTR 8[r12]
	lea	rsi, .LC12[rip]
	mov	QWORD PTR 200[rsp], r14
	.cfi_offset 14, -24
	mov	r14d, edi
	mov	rdi, rbp
	mov	QWORD PTR 168[rsp], rbx
	.cfi_offset 3, -56
	call	"strcmp"@PLT
	mov	ebx, eax
	test	eax, eax
	je	.L143
	lea	rsi, .LC23[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	je	.L144
	lea	rsi, .LC27[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	je	.L145
	lea	rsi, .LC31[rip]
	mov	rdi, rbp
	call	"strcmp"@PLT
	mov	r15d, eax
	test	eax, eax
	jne	.L142
	mov	QWORD PTR 192[rsp], r13
	stmxcsr	DWORD PTR 68[rsp]
	.cfi_offset 13, -32
	mov	r13d, DWORD PTR 68[rsp]
	cmp	r14d, 2
	je	.L53
	mov	rbx, QWORD PTR 16[r12]
	lea	rsi, .LC32[rip]
	mov	ebp, r13d
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L54
	lea	rsi, .LC11[rip]
	mov	rdi, rbx
	and	ebp, -32833
	call	"strcmp"@PLT
	test	eax, eax
	je	.L54
	lea	rsi, .LC33[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L146
	lea	rsi, .LC10[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	je	.L147
	lea	rsi, .LC34[rip]
	mov	rdi, rbx
	call	"strcmp"@PLT
	test	eax, eax
	jne	.L57
	or	ebp, 64
	jmp	.L54
.L142:
	.cfi_restore 13
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_restore 3
	mov	rbp, QWORD PTR 176[rsp]
	.cfi_restore 6
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
.L18:
	mov	rdx, QWORD PTR [r12]
	mov	rdi, QWORD PTR "stderr"[rip]
	xor	eax, eax
	mov	r15d, 2
	lea	rsi, .LC39[rip]
	call	"fprintf"@PLT
.L17:
	mov	rax, QWORD PTR 152[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L148
	mov	eax, r15d
	mov	r12, QWORD PTR 184[rsp]
	mov	r15, QWORD PTR 208[rsp]
	add	rsp, 216
	.cfi_def_cfa_offset 8
	ret
.L143:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 14, -24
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
	mov	ebp, 0x006ce3ee
	movss	xmm4, DWORD PTR .LC13[rip]
	mov	eax, 100000000
	movd	xmm3, ebp
.L24:
	mulss	xmm3, xmm4
	mulss	xmm3, xmm4
	sub	rax, 2
	jne	.L24
	mov	eax, ecx
	movd	ebp, xmm3
	movss	DWORD PTR "g_sink"[rip], xmm3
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
	movaps	xmm4, xmm0
	andps	xmm4, XMMWORD PTR .LC14[rip]
	ucomiss	xmm4, xmm4
	setnp	cl
	ucomiss	xmm4, DWORD PTR .LC15[rip]
	setbe	al
	and	cl, al
	jne	.L149
.L28:
	xor	edx, edx
.L31:
	movaps	xmm1, xmm2
	andps	xmm1, XMMWORD PTR .LC14[rip]
	ucomiss	xmm1, xmm1
	setnp	r12b
	ucomiss	xmm1, DWORD PTR .LC15[rip]
	setbe	al
	and	r12b, al
	jne	.L150
	movss	xmm5, DWORD PTR "g_sink"[rip]
	test	cl, cl
	jne	.L77
	lea	rsi, .LC5[rip]
	mov	eax, 1
	cvtss2sd	xmm0, xmm0
	lea	rdi, .LC19[rip]
	movss	DWORD PTR 16[rsp], xmm3
	movss	DWORD PTR 8[rsp], xmm2
	call	"printf"@PLT
	movss	xmm2, DWORD PTR 8[rsp]
	movss	xmm3, DWORD PTR 16[rsp]
	lea	rsi, .LC7[rip]
	jmp	.L36
.L53:
	.cfi_offset 13, -32
	mov	ebp, r13d
	lea	rbx, .LC11[rip]
	and	ebp, -32833
.L54:
	mov	DWORD PTR 64[rsp], ebp
	ldmxcsr	DWORD PTR 64[rsp]
	stmxcsr	DWORD PTR 60[rsp]
	xor	eax, eax
	mov	ecx, DWORD PTR 60[rsp]
	mov	rdi, QWORD PTR "stderr"[rip]
	mov	rdx, rbx
	lea	rsi, .LC36[rip]
	call	"fprintf"@PLT
	movss	xmm4, DWORD PTR .LC13[rip]
	movss	xmm1, DWORD PTR .LC2[rip]
	xor	ecx, ecx
	movabs	rax, 4575657221415560174
	mov	QWORD PTR 120[rsp], rax
	lea	rax, .LC25[rip]
	mov	QWORD PTR 128[rsp], rax
	lea	rax, .LC37[rip]
	mov	QWORD PTR 136[rsp], rax
.L65:
	mov	eax, ecx
	mov	edx, 4883
	movss	xmm2, DWORD PTR 120[rsp+rax*4]
.L59:
	movaps	xmm0, xmm2
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L60:
	mulss	xmm0, xmm1
	mulss	xmm0, xmm1
	sub	eax, 2
	jne	.L60
	movss	DWORD PTR "g_sink"[rip], xmm0
	sub	rdx, 1
	jne	.L59
	sub	ecx, 1
	je	.L134
	mov	ecx, 1
	jmp	.L65
.L134:
	mov	ecx, 1
	xor	edx, edx
.L63:
	mov	eax, edx
	movss	xmm0, DWORD PTR 120[rsp+rax*4]
	mov	eax, 5000000
.L62:
	mulss	xmm0, xmm4
	mulss	xmm0, xmm4
	sub	rax, 2
	jne	.L62
	sub	edx, 1
	movss	DWORD PTR "g_sink"[rip], xmm0
	je	.L151
	mov	edx, ecx
	jmp	.L63
.L151:
	sub	ecx, 1
	jne	.L134
	mov	DWORD PTR 40[rsp], r13d
	movsd	xmm6, QWORD PTR .LC0[rip]
	lea	r14, 96[rsp]
	mov	r12d, 1
	mov	DWORD PTR 44[rsp], r15d
	movsd	QWORD PTR 8[rsp], xmm6
.L66:
	mov	eax, r12d
	xor	r13d, r13d
	and	eax, 1
	mov	DWORD PTR 36[rsp], eax
.L75:
	xor	r15d, r15d
.L72:
	mov	rsi, r14
	mov	edi, 1
	mov	ebp, DWORD PTR 36[rsp]
	movss	DWORD PTR 32[rsp], xmm4
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR 8[rsp]
	cvtsi2sd	xmm1, QWORD PTR 96[rsp]
	xor	ebp, r15d
	test	r13, r13
	movss	xmm4, DWORD PTR 32[rsp]
	movss	xmm3, DWORD PTR .LC2[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	je	.L152
	movss	xmm1, DWORD PTR 120[rsp+rbp*4]
	mov	eax, 100000000
	.p2align 4
	.p2align 4
	.p2align 3
.L71:
	mulss	xmm1, xmm4
	mulss	xmm1, xmm4
	sub	rax, 2
	jne	.L71
	movss	DWORD PTR "g_sink"[rip], xmm1
.L70:
	mov	rsi, r14
	mov	edi, 1
	movss	DWORD PTR 24[rsp], xmm4
	movss	DWORD PTR 32[rsp], xmm1
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	pxor	xmm2, xmm2
	mov	r8d, r12d
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	mulsd	xmm0, QWORD PTR 8[rsp]
	cvtsi2sd	xmm2, QWORD PTR 96[rsp]
	lea	rax, "profile_name"[rip]
	mov	rdx, QWORD PTR [rax+r13*8]
	pxor	xmm1, xmm1
	mov	rsi, rbx
	mov	eax, 3
	mov	rcx, QWORD PTR 128[rsp+rbp*8]
	lea	rdi, .LC38[rip]
	cvtss2sd	xmm1, DWORD PTR 32[rsp]
	addsd	xmm0, xmm2
	subsd	xmm0, QWORD PTR 16[rsp]
	pxor	xmm2, xmm2
	cvtss2sd	xmm2, DWORD PTR "g_sink"[rip]
	call	"printf"@PLT
	cmp	r15d, 1
	movss	xmm4, DWORD PTR 24[rsp]
	jne	.L93
	cmp	r13, 1
	je	.L73
	mov	r13d, 1
	jmp	.L75
.L93:
	mov	r15d, 1
	jmp	.L72
.L152:
	movss	xmm0, DWORD PTR 120[rsp+rbp*4]
	mov	edx, 97657
.L68:
	movaps	xmm1, xmm0
	mov	eax, 1024
	.p2align 4
	.p2align 4
	.p2align 3
.L69:
	mulss	xmm1, xmm3
	mulss	xmm1, xmm3
	sub	eax, 2
	jne	.L69
	movss	DWORD PTR "g_sink"[rip], xmm1
	sub	rdx, 1
	jne	.L68
	jmp	.L70
.L73:
	add	r12d, 1
	cmp	r12d, 6
	jne	.L66
	mov	r13d, DWORD PTR 40[rsp]
	mov	r15d, DWORD PTR 44[rsp]
	mov	DWORD PTR 56[rsp], r13d
	ldmxcsr	DWORD PTR 56[rsp]
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_restore 3
	mov	rbp, QWORD PTR 176[rsp]
	.cfi_restore 6
	mov	r13, QWORD PTR 192[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
	jmp	.L17
.L145:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	call	"now_sec"
	movsd	QWORD PTR 8[rsp], xmm0
	call	"now_sec"
	movapd	xmm7, xmm0
	subsd	xmm7, QWORD PTR 8[rsp]
	movq	rbp, xmm7
	call	"now_sec"
	mov	edi, 1000000000
	movsd	QWORD PTR 8[rsp], xmm0
	call	"live_loop"
	call	"now_sec"
	mov	esi, 1000000000
	mov	eax, 1
	lea	rdi, .LC28[rip]
	movq	rbx, xmm0
	movq	xmm0, rbp
	call	"printf"@PLT
	movq	xmm6, rbx
	subsd	xmm6, QWORD PTR 8[rsp]
	mov	esi, 1000000000
	lea	rdi, .LC29[rip]
	mov	eax, 1
	movapd	xmm0, xmm6
	call	"printf"@PLT
	pxor	xmm0, xmm0
	mov	eax, 1
	lea	rdi, .LC30[rip]
	cvtss2sd	xmm0, DWORD PTR "g_sink"[rip]
	call	"printf"@PLT
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_remember_state
	.cfi_restore 3
	mov	rbp, QWORD PTR 176[rsp]
	.cfi_restore 6
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
	jmp	.L17
.L144:
	.cfi_restore_state
	movabs	rax, 4398046511360
	mov	QWORD PTR 192[rsp], r13
	movabs	rdx, 281474976714752
	mov	QWORD PTR 128[rsp], rax
	mov	QWORD PTR 136[rsp], rdx
	stmxcsr	DWORD PTR 80[rsp]
	lea	rdi, .LC24[rip]
	mov	r12d, DWORD PTR 80[rsp]
	.cfi_offset 13, -32
	call	"puts"@PLT
	lea	rdi, .LC11[rip]
	mov	ecx, r15d
	movsd	xmm6, QWORD PTR .LC0[rip]
	mov	r13d, r12d
	mov	QWORD PTR 24[rsp], rdi
	mov	edx, r12d
	lea	r14, 96[rsp]
	and	r13d, -32833
	movss	xmm1, DWORD PTR .LC2[rip]
	movsd	QWORD PTR 8[rsp], xmm6
	xor	r12d, r12d
	mov	eax, r13d
	mov	r15d, r13d
.L51:
	mov	DWORD PTR 76[rsp], eax
	ldmxcsr	DWORD PTR 76[rsp]
	xor	eax, eax
	mov	DWORD PTR 36[rsp], r12d
	mov	DWORD PTR 40[rsp], r15d
.L41:
	mov	DWORD PTR 44[rsp], edx
	mov	r12d, 3
	mov	ebp, eax
	mov	DWORD PTR 48[rsp], eax
	mov	DWORD PTR 52[rsp], ecx
	movss	DWORD PTR 32[rsp], xmm1
.L49:
	xor	ebx, ebx
.L47:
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
	pxor	xmm2, xmm2
	mulsd	xmm0, QWORD PTR 8[rsp]
	cvtsi2sd	xmm2, QWORD PTR 96[rsp]
	movsxd	rcx, r15d
	addsd	xmm0, xmm2
	movsd	QWORD PTR 16[rsp], xmm0
	movss	xmm0, DWORD PTR 112[rsp+r13*4]
	test	r15d, r15d
	jle	.L138
	movss	xmm1, DWORD PTR 32[rsp]
	xor	edx, edx
	.p2align 4
	.p2align 3
.L45:
	xor	eax, eax
	test	r15b, 1
	je	.L43
	mulss	xmm0, xmm1
	mov	eax, 1
	cmp	r15d, 1
	je	.L137
	.p2align 4
	.p2align 4
	.p2align 3
.L43:
	mulss	xmm0, xmm1
	add	eax, 2
	mulss	xmm0, xmm1
	cmp	r15d, eax
	jne	.L43
.L137:
	add	rdx, rcx
	movss	DWORD PTR "g_sink"[rip], xmm0
	cmp	rdx, 99999999
	jg	.L44
	movss	xmm0, DWORD PTR 112[rsp+r13*4]
	jmp	.L45
.L44:
	mov	rsi, r14
	mov	edi, 1
	call	"clock_gettime"@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	pxor	xmm2, xmm2
	mulsd	xmm0, QWORD PTR 8[rsp]
	cvtsi2sd	xmm2, QWORD PTR 96[rsp]
	addsd	xmm0, xmm2
	subsd	xmm0, QWORD PTR 16[rsp]
	test	ebx, ebx
	je	.L153
	mov	rsi, QWORD PTR 24[rsp]
	mov	edx, r15d
	lea	rcx, .LC37[rip]
	lea	rdi, .LC26[rip]
	mov	eax, 1
	call	"printf"@PLT
	sub	r12d, 1
	jne	.L49
	mov	eax, DWORD PTR 48[rsp]
	mov	edx, DWORD PTR 44[rsp]
	mov	ecx, DWORD PTR 52[rsp]
	movss	xmm1, DWORD PTR 32[rsp]
	add	eax, 1
	cmp	eax, 4
	jne	.L41
	mov	r15d, DWORD PTR 40[rsp]
	cmp	DWORD PTR 36[rsp], 1
	jne	.L154
	mov	DWORD PTR 72[rsp], edx
	mov	r15d, ecx
	ldmxcsr	DWORD PTR 72[rsp]
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_remember_state
	.cfi_restore 3
	mov	rbp, QWORD PTR 176[rsp]
	.cfi_restore 6
	mov	r13, QWORD PTR 192[rsp]
	.cfi_restore 13
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
	jmp	.L17
	.p2align 4,,10
	.p2align 3
.L153:
	.cfi_restore_state
	mov	rsi, QWORD PTR 24[rsp]
	mov	edx, r15d
	lea	rcx, .LC25[rip]
	lea	rdi, .LC26[rip]
	mov	eax, 1
	mov	ebx, 1
	call	"printf"@PLT
	jmp	.L47
.L154:
	mov	eax, r15d
	lea	rsi, .LC10[rip]
	mov	r12d, ebx
	mov	QWORD PTR 24[rsp], rsi
	or	ah, -128
	jmp	.L51
.L149:
	.cfi_restore 13
	comiss	xmm4, DWORD PTR .LC16[rip]
	jnb	.L28
	pxor	xmm1, xmm1
	xor	edx, edx
	mov	eax, 1
	ucomiss	xmm0, xmm1
	setp	dl
	cmovne	edx, eax
	jmp	.L31
.L150:
	pxor	xmm5, xmm5
	movd	xmm7, ebp
	mov	edi, 0
	movss	xmm6, DWORD PTR "g_sink"[rip]
	ucomiss	xmm7, xmm5
	setnp	al
	cmovne	eax, edi
	ucomiss	xmm3, xmm5
	setnp	sil
	cmovne	esi, edi
	mov	edi, 1
	and	eax, esi
	ucomiss	xmm6, DWORD PTR .LC18[rip]
	setp	sil
	cmovne	esi, edi
	xor	ebx, ebx
	and	eax, esi
	and	edx, eax
	comiss	xmm1, DWORD PTR .LC16[rip]
	setnb	bl
	and	ebx, edx
	test	cl, cl
	je	.L33
.L77:
	comiss	xmm4, DWORD PTR .LC16[rip]
	jnb	.L83
	pxor	xmm4, xmm4
	ucomiss	xmm0, xmm4
	jp	.L84
	lea	rsi, .LC5[rip]
	je	.L34
.L84:
	lea	rsi, .LC4[rip]
.L34:
	lea	rdi, .LC19[rip]
	mov	eax, 1
	cvtss2sd	xmm0, xmm0
	movss	DWORD PTR 32[rsp], xmm1
	movss	DWORD PTR 16[rsp], xmm3
	movss	DWORD PTR 8[rsp], xmm2
	call	"printf"@PLT
	test	r12b, r12b
	movss	xmm2, DWORD PTR 8[rsp]
	movss	xmm3, DWORD PTR 16[rsp]
	movss	xmm1, DWORD PTR 32[rsp]
	lea	rsi, .LC7[rip]
	je	.L36
	jmp	.L79
.L146:
	.cfi_offset 13, -32
	mov	ebp, r13d
	or	ebp, 32832
	jmp	.L54
.L33:
	.cfi_restore 13
	lea	rsi, .LC5[rip]
	mov	eax, 1
	cvtss2sd	xmm0, xmm0
	lea	rdi, .LC19[rip]
	movss	DWORD PTR 32[rsp], xmm1
	movss	DWORD PTR 16[rsp], xmm3
	movss	DWORD PTR 8[rsp], xmm2
	call	"printf"@PLT
	movss	xmm2, DWORD PTR 8[rsp]
	movss	xmm3, DWORD PTR 16[rsp]
	movss	xmm1, DWORD PTR 32[rsp]
.L79:
	comiss	xmm1, DWORD PTR .LC16[rip]
	jb	.L131
	lea	rsi, .LC6[rip]
.L36:
	lea	rdi, .LC20[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	movss	DWORD PTR 8[rsp], xmm3
	cvtss2sd	xmm0, xmm2
	call	"printf"@PLT
	movd	xmm5, ebp
	lea	rdi, .LC21[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, xmm5
	call	"printf"@PLT
	lea	rdi, .LC22[rip]
	pxor	xmm0, xmm0
	mov	eax, 1
	cvtss2sd	xmm0, DWORD PTR 8[rsp]
	call	"printf"@PLT
	test	ebx, ebx
	lea	rax, .LC8[rip]
	lea	rdi, .LC9[rip]
	cmovne	rdi, rax
	xor	ebx, 1
	mov	r15d, ebx
	call	"puts"@PLT
	mov	rbx, QWORD PTR 168[rsp]
	.cfi_restore 3
	mov	rbp, QWORD PTR 176[rsp]
	.cfi_restore 6
	mov	r14, QWORD PTR 200[rsp]
	.cfi_restore 14
	jmp	.L17
.L138:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	mov	rbp, r13
.L42:
	movss	DWORD PTR "g_sink"[rip], xmm0
	movss	xmm0, DWORD PTR 112[rsp+rbp*4]
	jmp	.L42
.L147:
	or	ebp, 32768
	jmp	.L54
.L57:
	mov	rdi, QWORD PTR "stderr"[rip]
	mov	rdx, rbx
	lea	rsi, .LC35[rip]
	xor	eax, eax
	call	"fprintf"@PLT
	mov	edi, 2
	call	"exit"@PLT
.L148:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 13
	.cfi_restore 14
	mov	QWORD PTR 168[rsp], rbx
	mov	QWORD PTR 176[rsp], rbp
	mov	QWORD PTR 192[rsp], r13
	mov	QWORD PTR 200[rsp], r14
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	"__stack_chk_fail"@PLT
.L83:
	.cfi_restore 13
	lea	rsi, .LC5[rip]
	jmp	.L34
.L131:
	lea	rsi, .LC7[rip]
	jmp	.L36
	.cfi_endproc
.LFE547:
	.size	"main", .-"main"
	.section	.rodata.str1.1
.LC40:
	.string	"keep"
.LC41:
	.string	"decay"
	.section	.data.rel.ro.local,"aw"
	.align 16
	.type	"profile_name", @object
	.size	"profile_name", 16
"profile_name":
	.quad	.LC40
	.quad	.LC41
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
.LC13:
	.long	1056964608
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC14:
	.long	2147483647
	.long	0
	.long	0
	.long	0
	.section	.rodata.cst4
	.align 4
.LC15:
	.long	2139095039
	.align 4
.LC16:
	.long	8388608
	.align 4
.LC18:
	.long	1178657792
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
