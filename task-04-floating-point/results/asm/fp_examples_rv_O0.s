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
	addi	sp, sp, -32
	.cfi_def_cfa_offset 32
	sd	ra, 24(sp)                      # 8-byte Folded Spill
	sd	s0, 16(sp)                      # 8-byte Folded Spill
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	addi	s0, sp, 32
	.cfi_def_cfa s0, 0
	fsw	fa0, 12(sp)
	flw	fa5, 12(sp)
	lui	a0, 794624
	fmv.w.x	fa4, a0
	fadd.s	fa5, fa5, fa4
	lui	a0, 258276
	addi	a0, a0, -1820
	fmv.w.x	fa4, a0
	fmul.s	fa0, fa5, fa4
	.cfi_def_cfa sp, 32
	ld	ra, 24(sp)                      # 8-byte Folded Reload
	ld	s0, 16(sp)                      # 8-byte Folded Reload
	.cfi_restore ra
	.cfi_restore s0
	addi	sp, sp, 32
	.cfi_def_cfa_offset 0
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
	addi	sp, sp, -48
	.cfi_def_cfa_offset 48
	sd	ra, 40(sp)                      # 8-byte Folded Spill
	sd	s0, 32(sp)                      # 8-byte Folded Spill
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	addi	s0, sp, 48
	.cfi_def_cfa s0, 0
	sw	a0, 28(sp)
	sd	a1, 16(sp)
	sd	a2, 8(sp)
	lw	a0, 28(sp)
	fcvt.s.w	fa5, a0
	fsw	fa5, 4(sp)
	flw	fa4, 4(sp)
	fmv.w.x	fa5, zero
	fle.s	a0, fa5, fa4
	beqz	a0, .LBB1_2
	j	.LBB1_1
.LBB1_1:
	flw	fa0, 4(sp)
	call	sqrtf
	fsw	fa0, 4(sp)
	j	.LBB1_2
.LBB1_2:
	flw	fa5, 4(sp)
	ld	a0, 16(sp)
	fsw	fa5, 0(a0)
	flw	fa5, 4(sp)
	fcvt.w.s	a0, fa5, rtz
	ld	a1, 8(sp)
	sw	a0, 0(a1)
	.cfi_def_cfa sp, 48
	ld	ra, 40(sp)                      # 8-byte Folded Reload
	ld	s0, 32(sp)                      # 8-byte Folded Reload
	.cfi_restore ra
	.cfi_restore s0
	addi	sp, sp, 48
	.cfi_def_cfa_offset 0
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
	addi	sp, sp, -48
	.cfi_def_cfa_offset 48
	sd	ra, 40(sp)                      # 8-byte Folded Spill
	sd	s0, 32(sp)                      # 8-byte Folded Spill
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	addi	s0, sp, 48
	.cfi_def_cfa s0, 0
	fsd	fa0, 24(sp)
	li	a0, 1023
	slli	a0, a0, 52
	sd	a0, 16(sp)
	sd	a0, 8(sp)
	li	a0, 1
	sw	a0, 4(sp)
	j	.LBB2_1
.LBB2_1:                                # =>This Inner Loop Header: Depth=1
	fld	fa4, 8(sp)
	fld	fa5, 24(sp)
	fle.d	a0, fa5, fa4
	beqz	a0, .LBB2_4
	j	.LBB2_2
.LBB2_2:                                #   in Loop: Header=BB2_1 Depth=1
	lw	a0, 4(sp)
	fcvt.d.w	fa4, a0
	fld	fa5, 8(sp)
	fdiv.d	fa5, fa5, fa4
	fsd	fa5, 8(sp)
	fld	fa4, 8(sp)
	fld	fa5, 16(sp)
	fadd.d	fa5, fa5, fa4
	fsd	fa5, 16(sp)
	j	.LBB2_3
.LBB2_3:                                #   in Loop: Header=BB2_1 Depth=1
	lw	a0, 4(sp)
	addiw	a0, a0, 1
	sw	a0, 4(sp)
	j	.LBB2_1
.LBB2_4:
	fld	fa0, 16(sp)
	.cfi_def_cfa sp, 48
	ld	ra, 40(sp)                      # 8-byte Folded Reload
	ld	s0, 32(sp)                      # 8-byte Folded Reload
	.cfi_restore ra
	.cfi_restore s0
	addi	sp, sp, 48
	.cfi_def_cfa_offset 0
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
	addi	sp, sp, -48
	.cfi_def_cfa_offset 48
	sd	ra, 40(sp)                      # 8-byte Folded Spill
	sd	s0, 32(sp)                      # 8-byte Folded Spill
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	addi	s0, sp, 48
	.cfi_def_cfa s0, 0
	sd	a1, 24(sp)
	sd	a0, 16(sp)
	sd	a3, 8(sp)
	sd	a2, 0(sp)
	ld	a0, 16(sp)
	ld	a1, 24(sp)
	ld	a2, 0(sp)
	ld	a3, 8(sp)
	call	__addtf3
	.cfi_def_cfa sp, 48
	ld	ra, 40(sp)                      # 8-byte Folded Reload
	ld	s0, 32(sp)                      # 8-byte Folded Reload
	.cfi_restore ra
	.cfi_restore s0
	addi	sp, sp, 48
	.cfi_def_cfa_offset 0
	ret
.Lfunc_end3:
	.size	add_ld, .Lfunc_end3-add_ld
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function main
.LCPI4_0:
	.quad	4367597403136100796             # 0x3c9cd2b297d889bc
.LCPI4_1:
	.quad	4427486594234968593             # 0x3d719799812dea11
.LCPI4_2:
	.quad	4517329193108106637             # 0x3eb0c6f7a0b5ed8d
.LCPI4_3:
	.quad	4613303445314885481             # 0x4005bf0a8b145769
	.text
	.globl	main
	.p2align	1
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	addi	sp, sp, -112
	.cfi_def_cfa_offset 112
	sd	ra, 104(sp)                     # 8-byte Folded Spill
	sd	s0, 96(sp)                      # 8-byte Folded Spill
	.cfi_offset ra, -8
	.cfi_offset s0, -16
	addi	s0, sp, 112
	.cfi_def_cfa s0, 0
	.cfi_remember_state
.Lpcrel_hi0:
	auipc	a0, %got_pcrel_hi(__stack_chk_guard)
	ld	a0, %pcrel_lo(.Lpcrel_hi0)(a0)
	ld	a0, 0(a0)
	sd	a0, 88(sp)
	li	a0, 0
	sd	a0, 16(sp)                      # 8-byte Folded Spill
	sw	a0, 36(sp)
	lui	a0, 270336
	fmv.w.x	fa0, a0
	call	f2c
	fcvt.d.s	fa5, fa0
	fmv.x.d	a1, fa5
.Lpcrel_hi1:
	auipc	a0, %pcrel_hi(.L.str)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi1)
	call	printf
	lui	a0, 275776
	fmv.w.x	fa0, a0
	call	f2c
	fcvt.d.s	fa5, fa0
	fmv.x.d	a1, fa5
.Lpcrel_hi2:
	auipc	a0, %pcrel_hi(.L.str.1)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi2)
	call	printf
	lui	a0, 795136
	fmv.w.x	fa0, a0
	call	f2c
	fcvt.d.s	fa5, fa0
	fmv.x.d	a1, fa5
.Lpcrel_hi3:
	auipc	a0, %pcrel_hi(.L.str.2)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi3)
	call	printf
	ld	a0, 16(sp)                      # 8-byte Folded Reload
	li	a1, -1
	sw	a1, 80(sp)
	li	a1, 1
	slli	a1, a1, 33
	addi	a1, a1, 100
	sd	a1, 72(sp)
	sw	a0, 32(sp)
	j	.LBB4_1
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	lw	a1, 32(sp)
	li	a0, 2
	blt	a0, a1, .LBB4_4
	j	.LBB4_2
.LBB4_2:                                #   in Loop: Header=BB4_1 Depth=1
	lw	a0, 32(sp)
	slli	a1, a0, 2
	addi	a0, sp, 72
	sd	a0, 8(sp)                       # 8-byte Folded Spill
	add	a0, a0, a1
	lw	a0, 0(a0)
	addi	a1, sp, 44
	addi	a2, sp, 40
	call	sqrt_demo
	ld	a0, 8(sp)                       # 8-byte Folded Reload
	lw	a1, 32(sp)
	slli	a1, a1, 2
	add	a0, a0, a1
	lw	a1, 0(a0)
	flw	fa5, 44(sp)
	fcvt.d.s	fa5, fa5
	lw	a3, 40(sp)
	fmv.x.d	a2, fa5
.Lpcrel_hi4:
	auipc	a0, %pcrel_hi(.L.str.3)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi4)
	call	printf
	j	.LBB4_3
.LBB4_3:                                #   in Loop: Header=BB4_1 Depth=1
	lw	a0, 32(sp)
	addiw	a0, a0, 1
	sw	a0, 32(sp)
	j	.LBB4_1
.LBB4_4:
.Lpcrel_hi5:
	auipc	a0, %pcrel_hi(.LCPI4_0)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi5)
	ld	a0, 0(a0)
	sd	a0, 64(sp)
.Lpcrel_hi6:
	auipc	a0, %pcrel_hi(.LCPI4_1)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi6)
	ld	a0, 0(a0)
	sd	a0, 56(sp)
.Lpcrel_hi7:
	auipc	a0, %pcrel_hi(.LCPI4_2)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi7)
	ld	a0, 0(a0)
	sd	a0, 48(sp)
	li	a0, 0
	sw	a0, 28(sp)
	j	.LBB4_5
.LBB4_5:                                # =>This Inner Loop Header: Depth=1
	lw	a1, 28(sp)
	li	a0, 2
	blt	a0, a1, .LBB4_8
	j	.LBB4_6
.LBB4_6:                                #   in Loop: Header=BB4_5 Depth=1
	lw	a0, 28(sp)
	slli	a1, a0, 3
	addi	a0, sp, 48
	add	a0, a0, a1
	fld	fa0, 0(a0)
	fsd	fa0, 0(sp)                      # 8-byte Folded Spill
	call	e_const
	fld	fa5, 0(sp)                      # 8-byte Folded Reload
	fmv.x.d	a1, fa5
	fmv.x.d	a2, fa0
.Lpcrel_hi8:
	auipc	a0, %pcrel_hi(.L.str.4)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi8)
.Lpcrel_hi9:
	auipc	a3, %pcrel_hi(.LCPI4_3)
	addi	a3, a3, %pcrel_lo(.Lpcrel_hi9)
	ld	a3, 0(a3)
	call	printf
	j	.LBB4_7
.LBB4_7:                                #   in Loop: Header=BB4_5 Depth=1
	lw	a0, 28(sp)
	addiw	a0, a0, 1
	sw	a0, 28(sp)
	j	.LBB4_5
.LBB4_8:
	lui	a0, 16383
	slli	a1, a0, 36
	li	a0, 1
	slli	a3, a0, 62
	li	a2, 0
	mv	a0, a2
	call	add_ld
	mv	a2, a0
	mv	a3, a1
.Lpcrel_hi10:
	auipc	a0, %pcrel_hi(.L.str.5)
	addi	a0, a0, %pcrel_lo(.Lpcrel_hi10)
	call	printf
.Lpcrel_hi11:
	auipc	a0, %got_pcrel_hi(__stack_chk_guard)
	ld	a0, %pcrel_lo(.Lpcrel_hi11)(a0)
	ld	a0, 0(a0)
	ld	a1, 88(sp)
	bne	a0, a1, .LBB4_10
	j	.LBB4_9
.LBB4_9:
	li	a0, 0
	.cfi_def_cfa sp, 112
	ld	ra, 104(sp)                     # 8-byte Folded Reload
	ld	s0, 96(sp)                      # 8-byte Folded Reload
	.cfi_restore ra
	.cfi_restore s0
	addi	sp, sp, 112
	.cfi_def_cfa_offset 0
	ret
.LBB4_10:
	.cfi_restore_state
	call	__stack_chk_fail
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

	.type	.L__const.main.vals,@object     # @__const.main.vals
	.section	.rodata,"a",@progbits
	.p2align	2, 0x0
.L__const.main.vals:
	.word	100                             # 0x64
	.word	2                               # 0x2
	.word	4294967295                      # 0xffffffff
	.size	.L__const.main.vals, 12

	.type	.L.str.3,@object                # @.str.3
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str.3:
	.asciz	"sqrt_demo(%d): dst = %.9g, idst = %d\n"
	.size	.L.str.3, 38

	.type	.L__const.main.eps,@object      # @__const.main.eps
	.section	.rodata,"a",@progbits
	.p2align	3, 0x0
.L__const.main.eps:
	.quad	0x3eb0c6f7a0b5ed8d              # double 9.9999999999999995E-7
	.quad	0x3d719799812dea11              # double 9.9999999999999998E-13
	.quad	0x3c9cd2b297d889bc              # double 9.9999999999999997E-17
	.size	.L__const.main.eps, 24

	.type	.L.str.4,@object                # @.str.4
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str.4:
	.asciz	"e_const(%.0e) = %.17g (M_E = %.17g)\n"
	.size	.L.str.4, 37

	.type	.L.str.5,@object                # @.str.5
.L.str.5:
	.asciz	"add_ld(1, 2) = %.21Lg\n"
	.size	.L.str.5, 23

	.ident	"clang version 23.1.5"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym f2c
	.addrsig_sym sqrt_demo
	.addrsig_sym sqrtf
	.addrsig_sym e_const
	.addrsig_sym add_ld
	.addrsig_sym printf
	.addrsig_sym __stack_chk_fail
