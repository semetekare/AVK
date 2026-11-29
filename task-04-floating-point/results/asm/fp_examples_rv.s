	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zifencei2p0_zmmul1p0_zaamo1p0_zalrsc1p0_zca1p0_zcd1p0"
	.file	"fp_examples_rv.c"
	.text
	.globl	f2c                             # -- Begin function f2c
	.p2align	1
	.type	f2c,@function
f2c:                                    # @f2c
	.cfi_startproc
# %bb.0:
	lui	a0, 794624
	fmv.w.x	fa5, a0
	lui	a0, 258276
	addi	a0, a0, -1820
	fadd.s	fa5, fa0, fa5
	fmv.w.x	fa4, a0
	fmul.s	fa0, fa5, fa4
	ret
.Lfunc_end0:
	.size	f2c, .Lfunc_end0-f2c
	.cfi_endproc
                                        # -- End function
	.globl	sqrt_demo                       # -- Begin function sqrt_demo
	.p2align	1
	.type	sqrt_demo,@function
sqrt_demo:                              # @sqrt_demo
	.cfi_startproc
# %bb.0:
	fcvt.s.w	fa5, a0
	bltz	a0, .LBB1_3
# %bb.1:
	fsqrt.s	fa0, fa5
	feq.s	a0, fa0, fa0
	bnez	a0, .LBB1_4
# %bb.2:
	addi	sp, sp, -32
	.cfi_def_cfa_offset 32
	sd	ra, 24(sp)                      # 8-byte Folded Spill
	.cfi_offset ra, -8
	fmv.s	fa0, fa5
	sd	a2, 16(sp)                      # 8-byte Folded Spill
	sd	a1, 8(sp)                       # 8-byte Folded Spill
	call	sqrtf
	ld	a1, 8(sp)                       # 8-byte Folded Reload
	ld	a2, 16(sp)                      # 8-byte Folded Reload
	ld	ra, 24(sp)                      # 8-byte Folded Reload
	.cfi_restore ra
	addi	sp, sp, 32
	.cfi_def_cfa_offset 0
	j	.LBB1_4
.LBB1_3:
	fmv.s	fa0, fa5
.LBB1_4:
	fcvt.w.s	a0, fa0, rtz
	fsw	fa0, 0(a1)
	sw	a0, 0(a2)
	ret
.Lfunc_end1:
	.size	sqrt_demo, .Lfunc_end1-sqrt_demo
	.cfi_endproc
                                        # -- End function
	.globl	e_const                         # -- Begin function e_const
	.p2align	1
	.type	e_const,@function
e_const:                                # @e_const
	.cfi_startproc
# %bb.0:
	li	a0, 1023
	slli	a0, a0, 52
	fmv.d.x	fa5, a0
	fle.d	a1, fa0, fa5
	beqz	a1, .LBB2_3
# %bb.1:
	fmv.d.x	fa5, a0
	li	a0, 1
	fmv.d	fa4, fa5
.LBB2_2:                                # =>This Inner Loop Header: Depth=1
	fcvt.d.wu	fa3, a0
	fdiv.d	fa4, fa4, fa3
	fle.d	a1, fa0, fa4
	fadd.d	fa5, fa5, fa4
	addi	a0, a0, 1
	bnez	a1, .LBB2_2
.LBB2_3:
	fmv.d	fa0, fa5
	ret
.Lfunc_end2:
	.size	e_const, .Lfunc_end2-e_const
	.cfi_endproc
                                        # -- End function
	.globl	add_ld                          # -- Begin function add_ld
	.p2align	1
	.type	add_ld,@function
add_ld:                                 # @add_ld
	.cfi_startproc
# %bb.0:
	addi	sp, sp, -16
	.cfi_def_cfa_offset 16
	sd	ra, 8(sp)                       # 8-byte Folded Spill
	.cfi_offset ra, -8
	call	__addtf3
	ld	ra, 8(sp)                       # 8-byte Folded Reload
	.cfi_restore ra
	addi	sp, sp, 16
	.cfi_def_cfa_offset 0
	ret
.Lfunc_end3:
	.size	add_ld, .Lfunc_end3-add_ld
	.cfi_endproc
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	1
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	addi	sp, sp, -32
	.cfi_def_cfa_offset 32
	sd	ra, 24(sp)                      # 8-byte Folded Spill
	sd	s0, 16(sp)                      # 8-byte Folded Spill
	sd	s1, 8(sp)                       # 8-byte Folded Spill
	sd	s2, 0(sp)                       # 8-byte Folded Spill
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	.cfi_offset s1, -24
	.cfi_offset s2, -32
.Lpcrel_hi0:
	auipc	s1, %pcrel_hi(.promoted_doubles.main)
	addi	s1, s1, %pcrel_lo(.Lpcrel_hi0)
.Lpcrel_hi1:
	auipc	a0, %pcrel_hi(.L.str)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi1)
	li	a1, 0
	call	printf
	ld	a1, 0(s1)
.Lpcrel_hi2:
	auipc	a0, %pcrel_hi(.L.str.1)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi2)
	call	printf
.Lpcrel_hi3:
	auipc	a0, %pcrel_hi(.L.str.2)
	lui	a1, 1044497
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi3)
	slli	a1, a1, 38
	call	printf
.Lpcrel_hi4:
	auipc	a0, %pcrel_hi(.L.str.3)
	lui	a2, 4105
	addi	s0, a0, %pcrel_lo(.Lpcrel_hi4)
	slli	a2, a2, 38
	li	a1, 100
	li	a3, 10
	mv	a0, s0
	call	printf
	ld	a2, 8(s1)
	li	a1, 2
	li	a3, 1
	mv	a0, s0
	li	s2, 1
	call	printf
	li	a2, -1025
	slli	a2, a2, 52
	li	a1, -1
	li	a3, -1
	mv	a0, s0
	call	printf
	li	a0, 1023
	slli	a0, a0, 52
	fmv.d.x	fa5, a0
	fld	fa3, 16(s1)
	fmv.d	fa4, fa5
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	fcvt.d.wu	fa2, s2
	fdiv.d	fa5, fa5, fa2
	fle.d	a0, fa3, fa5
	fadd.d	fa4, fa4, fa5
	addi	s2, s2, 1
	bnez	a0, .LBB4_1
# %bb.2:
	ld	a1, 16(s1)
	fmv.x.d	a2, fa4
	ld	s0, 24(s1)
.Lpcrel_hi5:
	auipc	a0, %pcrel_hi(.L.str.4)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi5)
	mv	a3, s0
	call	printf
	li	a0, 1023
	slli	a0, a0, 52
	fmv.d.x	fa5, a0
	fld	fa4, 32(s1)
	li	a0, 1
	fmv.d	fa3, fa5
.LBB4_3:                                # =>This Inner Loop Header: Depth=1
	fcvt.d.wu	fa2, a0
	fdiv.d	fa5, fa5, fa2
	fle.d	a1, fa4, fa5
	fadd.d	fa3, fa3, fa5
	addi	a0, a0, 1
	bnez	a1, .LBB4_3
# %bb.4:
	ld	a1, 32(s1)
	fmv.x.d	a2, fa3
.Lpcrel_hi6:
	auipc	a0, %pcrel_hi(.L.str.4)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi6)
	mv	a3, s0
	call	printf
	li	a0, 1023
	slli	a0, a0, 52
	fmv.d.x	fa5, a0
	fld	fa4, 40(s1)
	li	a0, 1
	fmv.d	fa3, fa5
.LBB4_5:                                # =>This Inner Loop Header: Depth=1
	fcvt.d.wu	fa2, a0
	fdiv.d	fa5, fa5, fa2
	fle.d	a1, fa4, fa5
	fadd.d	fa3, fa3, fa5
	addi	a0, a0, 1
	bnez	a1, .LBB4_5
# %bb.6:
	ld	a1, 40(s1)
	fmv.x.d	a2, fa3
.Lpcrel_hi7:
	auipc	a0, %pcrel_hi(.L.str.4)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi7)
	mv	a3, s0
	call	printf
.Lpcrel_hi8:
	auipc	a0, %pcrel_hi(.L.str.5)
	lui	a3, 32769
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi8)
	slli	a3, a3, 35
	li	a2, 0
	call	printf
	li	a0, 0
	ld	ra, 24(sp)                      # 8-byte Folded Reload
	ld	s0, 16(sp)                      # 8-byte Folded Reload
	ld	s1, 8(sp)                       # 8-byte Folded Reload
	ld	s2, 0(sp)                       # 8-byte Folded Reload
	.cfi_restore ra
	.cfi_restore s0
	.cfi_restore s1
	.cfi_restore s2
	addi	sp, sp, 32
	.cfi_def_cfa_offset 0
	ret
.Lfunc_end4:
	.size	main, .Lfunc_end4-main
	.cfi_endproc
                                        # -- End function
	.type	.L.str,@object                  # @.str
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str:
	.asciz	"f2c(32)  = %.9g\n"
	.size	.L.str, 17

	.type	.L.str.1,@object                # @.str.1
.L.str.1:
	.asciz	"f2c(212) = %.9g\n"
	.size	.L.str.1, 17

	.type	.L.str.2,@object                # @.str.2
.L.str.2:
	.asciz	"f2c(-40) = %.9g\n"
	.size	.L.str.2, 17

	.type	.L.str.3,@object                # @.str.3
.L.str.3:
	.asciz	"sqrt_demo(%d): dst = %.9g, idst = %d\n"
	.size	.L.str.3, 38

	.type	.L.str.4,@object                # @.str.4
.L.str.4:
	.asciz	"e_const(%.0e) = %.17g (M_E = %.17g)\n"
	.size	.L.str.4, 37

	.type	.L.str.5,@object                # @.str.5
.L.str.5:
	.asciz	"add_ld(1, 2) = %.21Lg\n"
	.size	.L.str.5, 23

	.type	.promoted_doubles.main,@object  # @.promoted_doubles.main
	.section	.rodata,"a",@progbits
	.p2align	4, 0x0
.promoted_doubles.main:
	.quad	0x4059000020000000              # double 100.00000762939453
	.quad	0x3ff6a09e60000000              # double 1.4142135381698608
	.quad	0x3eb0c6f7a0b5ed8d              # double 9.9999999999999995E-7
	.quad	0x4005bf0a8b145769              # double 2.7182818284590451
	.quad	0x3d719799812dea11              # double 9.9999999999999998E-13
	.quad	0x3c9cd2b297d889bc              # double 9.9999999999999997E-17
	.size	.promoted_doubles.main, 48

	.ident	"clang version 23.1.5"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym .promoted_doubles.main
