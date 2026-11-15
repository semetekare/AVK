
# bswap32: main.bswap32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVBLZX	AL, CX
    SHLL	$24, CX
    MOVL	AX, DX
    ANDL	$65280, DX
    SHLL	$8, DX
    ORL	CX, DX
    MOVL	AX, CX
    SHRL	$8, CX
    ANDL	$65280, CX
    ORL	DX, CX
    SHRL	$24, AX
    ORL	CX, AX
    RET

# is_pow2: main.is_pow2(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    LEAQ	-1(AX), CX
    ANDQ	AX, CX
    MOVQ	AX, DX
    NEGQ	DX
    ORQ	DX, AX
    SHRQ	$63, AX
    MOVQ	CX, DX
    NEGQ	CX
    ORQ	DX, CX
    SHRQ	$63, CX
    DECQ	CX
    NEGQ	CX
    ANDQ	CX, AX
    RET

# parity32: main.parity32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVL	AX, CX
    SHRL	$16, CX
    XORL	AX, CX
    MOVL	CX, DX
    SHRL	$8, DX
    XORL	DX, CX
    MOVL	CX, DX
    SHRL	$4, DX
    XORL	DX, CX
    ANDL	$15, CX
    MOVL	$27030, AX
    SHRL	CX, AX
    ANDL	$1, AX
    RET

# popcount32: main.popcount32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVL	AX, CX
    SHRL	$1, AX
    ANDL	$1431655765, AX
    SUBL	AX, CX
    MOVL	CX, DX
    ANDL	$858993459, CX
    SHRL	$2, DX
    ANDL	$858993459, DX
    ADDL	DX, CX
    MOVL	CX, DX
    SHRL	$4, CX
    ADDL	DX, CX
    ANDL	$252645135, CX
    IMUL3L	$16843009, CX, AX
    SHRL	$24, AX
    RET

# ctz32: main.ctz32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVL	AX, CX
    NEGL	AX
    ANDL	CX, AX
    LEAL	-1(AX), CX
    SHRL	$1, CX
    ANDL	$1431655765, CX
    SUBL	CX, AX
    LEAL	-1(AX), CX
    MOVL	CX, DX
    ANDL	$858993459, CX
    SHRL	$2, DX
    ANDL	$858993459, DX
    ADDL	DX, CX
    MOVL	CX, DX
    SHRL	$4, CX
    ADDL	DX, CX
    ANDL	$252645135, CX
    IMUL3L	$16843009, CX, AX
    SHRL	$24, AX
    NOP
    RET

# clz32: main.clz32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVL	AX, CX
    SHRL	$1, AX
    ORL	CX, AX
    MOVL	AX, CX
    SHRL	$2, AX
    ORL	CX, AX
    MOVL	AX, CX
    SHRL	$4, AX
    ORL	CX, AX
    MOVL	AX, CX
    SHRL	$8, AX
    ORL	CX, AX
    MOVL	AX, CX
    SHRL	$16, AX
    ORL	CX, AX
    MOVL	AX, CX
    SHRL	$1, AX
    ANDL	$1431655765, AX
    SUBL	AX, CX
    MOVL	CX, DX
    ANDL	$858993459, CX
    SHRL	$2, DX
    ANDL	$858993459, DX
    ADDL	DX, CX
    MOVL	CX, DX
    SHRL	$4, CX
    ADDL	DX, CX
    ANDL	$252645135, CX
    IMUL3L	$16843009, CX, AX
    SHRL	$24, AX
    ADDL	$-32, AX
    NEGL	AX
    RET

# next_pow2: main.next_pow2(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    LEAQ	-1(AX), DX
    MOVQ	DX, BX
    SHRQ	$1, DX
    ORQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$2, DX
    ORQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$4, DX
    ORQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$8, DX
    ORQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$16, DX
    ORQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$32, DX
    ORQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$1, DX
    MOVQ	$6148914691236517205, SI
    ANDQ	DX, SI
    SUBQ	SI, BX
    MOVQ	$3689348814741910323, DX
    ANDQ	BX, DX
    SHRQ	$2, BX
    MOVQ	$3689348814741910323, SI
    ANDQ	SI, BX
    ADDQ	BX, DX
    MOVQ	DX, BX
    SHRQ	$4, DX
    LEAQ	(BX)(DX*1), CX
    MOVQ	$1085102592571150095, DX
    ANDQ	DX, CX
    MOVQ	$72340172838076673, DX
    IMULQ	DX, CX
    SHRQ	$56, CX
    MOVL	$1, AX
    SHLQ	CX, AX
    RET

# sign_extend: main.sign_extend(SB), NOSPLIT|NOFRAME|ABIInternal, $0-16
    LEAQ	-1(BX), CX
    MOVL	$1, DX
    SHLQ	CX, DX
    NEGQ	BX
    MOVQ	CX, SI
    MOVQ	BX, CX
    MOVQ	$-1, DI
    SHRQ	CX, DI
    ANDQ	DI, AX
    BTCQ	SI, AX
    SUBQ	DX, AX
    RET

# sat_add32: main.sat_add32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVLQSX	AX, CX
    MOVLQSX	BX, DX
    LEAQ	(CX)(DX*1), BX
    LEAQ	(DX)(CX*1), CX
    LEAQ	-2147483647(CX), CX
    MOVQ	CX, DX
    NEGQ	CX
    SARQ	$63, DX
    NOTQ	DX
    ANDQ	CX, DX
    LEAQ	(BX)(DX*1), CX
    MOVQ	CX, DX
    SUBQ	$-2147483648, CX
    NEGQ	CX
    MOVQ	CX, BX
    SARQ	$63, CX
    NOTQ	CX
    ANDQ	BX, CX
    LEAQ	(CX)(DX*1), AX
    RET

# bswap32_branchy: main.bswap32_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    XORL	CX, CX
    XORL	DX, DX
    JMP	20
    SHLL	$8, CX
    MOVBLZX	AL, BX
    ORL	BX, CX
    INCQ	DX
    SHRL	$8, AX
    CMPQ	DX, $4
    JLT	6
    MOVL	CX, AX
    RET

# is_pow2_branchy: main.is_pow2_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    TESTQ	AX, AX
    JEQ	23
    LEAQ	-1(AX), CX
    TESTQ	CX, AX
    JNE	20
    MOVL	$1, AX
    RET
    XORL	AX, AX
    RET
    XORL	AX, AX
    RET

# parity32_branchy: main.parity32_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    XORL	CX, CX
    JMP	13
    MOVL	AX, DX
    ANDL	$1, DX
    XORL	DX, CX
    SHRL	$1, AX
    TESTL	AX, AX
    JNE	4
    MOVL	CX, AX
    RET

# popcount32_branchy: main.popcount32_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    XORL	CX, CX
    JMP	13
    MOVL	AX, DX
    ANDL	$1, DX
    ADDL	DX, CX
    SHRL	$1, AX
    TESTL	AX, AX
    JNE	4
    MOVL	CX, AX
    RET

# ctz32_branchy: main.ctz32_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    XORL	CX, CX
    JMP	8
    INCL	CX
    SHRL	$1, AX
    BTL	$0, AX
    JCC	4
    MOVL	CX, AX
    RET

# clz32_branchy: main.clz32_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    XORL	CX, CX
    JMP	8
    ADDL	AX, AX
    INCL	CX
    BTL	$31, AX
    JCC	4
    MOVL	CX, AX
    RET

# next_pow2_branchy: main.next_pow2_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    CMPQ	AX, $1
    JLS	13
    MOVL	$1, CX
    JMP	22
    MOVL	$1, AX
    RET
    ADDQ	CX, CX
    CMPQ	AX, CX
    JHI	19
    MOVQ	CX, AX
    RET

# sign_extend_branchy: main.sign_extend_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-16
    CMPQ	BX, $64
    JEQ	53
    LEAQ	-1(BX), CX
    MOVL	$1, DX
    SHLQ	CX, DX
    CMPQ	CX, $64
    SBBQ	BX, BX
    ANDQ	DX, BX
    LEAQ	(BX)(BX*1), DX
    LEAQ	-1(DX), DX
    ANDQ	DX, AX
    TESTQ	BX, AX
    JEQ	52
    LEAQ	(BX)(BX*1), CX
    SUBQ	CX, AX
    RET
    RET
    RET

# sat_add32_branchy: main.sat_add32_branchy(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVLQSX	AX, CX
    MOVLQSX	BX, DX
    LEAQ	(CX)(DX*1), AX
    CMPQ	AX, $2147483647
    JGT	34
    CMPQ	AX, $-2147483648
    JGE	33
    MOVL	$-2147483648, AX
    NOP
    RET
    RET
    MOVL	$2147483647, AX
    RET

# hw_bswap32: main.hw_bswap32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    BSWAPL	AX
    RET

# hw_is_pow2: main.hw_is_pow2(SB), ABIInternal, $16-8
    CMPQ	SP, 16(R14)
    JLS	67
    PUSHQ	BP
    MOVQ	SP, BP
    SUBQ	$8, SP
    MOVBLZX	runtime.x86HasPOPCNT(SB), CX
    TESTL	CX, CX
    JEQ	34
    XORL	CX, CX
    POPCNTQ	AX, CX
    JMP	42
    CALL	math/bits.OnesCount64(SB)
    MOVQ	AX, CX
    CMPQ	CX, $1
    JNE	59
    MOVL	$1, AX
    ADDQ	$8, SP
    POPQ	BP
    RET
    XORL	AX, AX
    ADDQ	$8, SP
    POPQ	BP
    RET
    NOP
    MOVQ	AX, 8(SP)
    CALL	runtime.morestack_noctxt(SB)
    MOVQ	8(SP), AX
    JMP	0

# hw_parity32: main.hw_parity32(SB), ABIInternal, $16-8
    CMPQ	SP, 16(R14)
    JLS	46
    PUSHQ	BP
    MOVQ	SP, BP
    SUBQ	$8, SP
    MOVBLZX	runtime.x86HasPOPCNT(SB), CX
    TESTL	CX, CX
    JEQ	31
    POPCNTL	AX, AX
    JMP	37
    NOP
    CALL	math/bits.OnesCount32(SB)
    ANDL	$1, AX
    ADDQ	$8, SP
    POPQ	BP
    RET
    NOP
    MOVL	AX, 8(SP)
    CALL	runtime.morestack_noctxt(SB)
    MOVL	8(SP), AX
    JMP	0

# hw_popcount32: main.hw_popcount32(SB), ABIInternal, $16-8
    CMPQ	SP, 16(R14)
    JLS	43
    PUSHQ	BP
    MOVQ	SP, BP
    SUBQ	$8, SP
    MOVBLZX	runtime.x86HasPOPCNT(SB), CX
    TESTL	CX, CX
    JEQ	31
    POPCNTL	AX, AX
    JMP	37
    NOP
    CALL	math/bits.OnesCount32(SB)
    ADDQ	$8, SP
    POPQ	BP
    RET
    NOP
    MOVL	AX, 8(SP)
    CALL	runtime.morestack_noctxt(SB)
    MOVL	8(SP), AX
    JMP	0

# hw_ctz32: main.hw_ctz32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    BTSQ	$32, AX
    BSFQ	AX, AX
    RET

# hw_clz32: main.hw_clz32(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    XCHGL	AX, AX
    MOVL	AX, CX
    LEAQ	(CX)(CX*1), CX
    LEAQ	1(CX), CX
    NOP
    BSRQ	CX, AX
    ADDQ	$-32, AX
    NEGQ	AX
    RET

# f_and: main.f_and(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVBLZX	AL, AX
    RET

# f_or: main.f_or(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    ORL	$1, AX
    RET

# f_shl: main.f_shl(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    SHLL	$3, AX
    RET

# f_sar: main.f_sar(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    SARL	$3, AX
    RET

# f_shr: main.f_shr(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    SHRL	$3, AX
    RET

# f_xor: main.f_xor(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVL	AX, CX
    SHRL	$16, CX
    XORL	CX, AX
    RET

# d7: main.d7(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVLQSX	AX, AX
    MOVQ	AX, CX
    SARQ	$63, CX
    MOVL	$2454267027, DX
    IMULQ	DX, AX
    SARQ	$34, AX
    SUBL	CX, AX
    RET

# m7: main.m7(SB), NOSPLIT|NOFRAME|ABIInternal, $0-8
    MOVLQSX	AX, CX
    MOVQ	CX, DX
    SARQ	$63, CX
    MOVL	$2454267027, BX
    IMULQ	BX, DX
    SARQ	$34, DX
    SUBL	CX, DX
    LEAL	(DX)(DX*2), CX
    LEAL	(DX)(CX*2), CX
    SUBL	CX, AX
    RET

# d7v: main.d7v(SB), NOSPLIT|ABIInternal, $8-8
    PUSHQ	BP
    MOVQ	SP, BP
    TESTL	BX, BX
    JEQ	24
    CMPL	BX, $-1
    JNE	19
    NEGL	AX
    XORL	DX, DX
    JMP	22
    CDQ
    IDIVL	BX
    POPQ	BP
    RET
    CALL	runtime.panicdivide(SB)
    XCHGL	AX, AX

# m7v: main.m7v(SB), NOSPLIT|ABIInternal, $8-8
    PUSHQ	BP
    MOVQ	SP, BP
    TESTL	BX, BX
    JEQ	26
    CMPL	BX, $-1
    JNE	19
    NEGL	AX
    XORL	DX, DX
    JMP	22
    CDQ
    IDIVL	BX
    MOVL	DX, AX
    POPQ	BP
    RET
    CALL	runtime.panicdivide(SB)
    XCHGL	AX, AX

# swap3_xor: main.swap3_xor(SB), NOSPLIT|NOFRAME|ABIInternal, $0-16
    MOVL	AX, DX
    MOVL	BX, AX
    MOVL	CX, BX
    MOVL	DX, CX
    RET

# swap3_add: main.swap3_add(SB), NOSPLIT|NOFRAME|ABIInternal, $0-16
    MOVL	AX, DX
    MOVL	BX, AX
    MOVL	CX, BX
    MOVL	DX, CX
    RET

# swap3_tmp: main.swap3_tmp(SB), NOSPLIT|NOFRAME|ABIInternal, $0-16
    MOVL	AX, DX
    MOVL	BX, AX
    MOVL	CX, BX
    MOVL	DX, CX
    RET
