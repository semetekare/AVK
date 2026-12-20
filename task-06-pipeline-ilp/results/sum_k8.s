.L29:
	addss	(%rax), %xmm0
	addss	4(%rax), %xmm4
	addq	$32, %rax
	addss	-24(%rax), %xmm2
	addss	-20(%rax), %xmm5
	addss	-16(%rax), %xmm1
	addss	-12(%rax), %xmm6
	addss	-8(%rax), %xmm3
	addss	-4(%rax), %xmm7
	cmpq	%rax, %rdx
	jne	.L29
