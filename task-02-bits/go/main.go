// Биты без ветвлений: девять функций, в теле которых нет ни одного перехода.
//
// Запуск:
//
//	go run . check   - сверка с эталоном
//	go run . bench   - замеры, CSV в stdout
//	go run . asm     - прогнать функции частей 5-6 для дампа -S
//
// Ассемблер: go build -gcflags=-S, его разбирает scripts/check_branchfree.sh.
// Функции не помечены //go:noinline нарочно: в цикле замера компилятор их
// встраивает, и меряется работа тела, а не вызов. Символ в дампе остается,
// потому что адреса функций лежат в probes.
package main

import (
	"fmt"
	"math/bits"
	"os"
	"strconv"
	"strings"
	"time"
)

// --- девять функций без ветвлений ---

func bswap32(x uint32) uint32 {
	// Четыре байта переставляются сдвигами и масками, без цикла по байтам.
	return (x&0xff)<<24 | (x&0xff00)<<8 | (x>>8)&0xff00 | (x>>24)&0xff
}

func is_pow2(x uint64) uint32 {
	// x & (x-1) обнуляет младшую единицу: у степени двойки остается 0.
	// Но у нуля тоже 0, поэтому нужен второй множитель «x не ноль».
	// Оба множителя - арифметика: (v | -v) >> 63 равно 1 при v != 0 и 0 при
	// v == 0 (старший бит v|-v поднят ровно у ненулевого v).
	d := x & (x - 1)
	nz := (x | -x) >> 63
	dnz := (d | -d) >> 63
	return uint32(nz & (1 - dnz))
}

func parity32(x uint32) uint32 {
	// Сворачиваем 32 бита в 4 (три xor), дальше 16-битная таблица четности:
	// в 0x6996 на месте младшего бита числа 0..15 лежит его четность.
	x ^= x >> 16
	x ^= x >> 8
	x ^= x >> 4
	return (uint32(0x6996) >> (x & 0xf)) & 1
}

func popcount32(x uint32) uint32 {
	// SWAR: складываем биты парами, четверками, байтами; последнее умножение
	// на 0x01010101 собирает сумму четырех байт в старший байт.
	x = x - ((x >> 1) & 0x55555555)
	x = (x & 0x33333333) + ((x >> 2) & 0x33333333)
	x = (x + (x >> 4)) & 0x0f0f0f0f
	return (x * 0x01010101) >> 24
}

func ctz32(x uint32) uint32 {
	// x & -x оставляет младшую единицу, минус один превращает ее в маску
	// младших нулей; число единиц в маске и есть число хвостовых нулей.
	y := (x & -x) - 1
	y = y - ((y >> 1) & 0x55555555)
	y = (y & 0x33333333) + ((y >> 2) & 0x33333333)
	y = (y + (y >> 4)) & 0x0f0f0f0f
	return (y * 0x01010101) >> 24
}

func clz32(x uint32) uint32 {
	// Размазываем старшую единицу вниз (пять сдвигов), тогда все биты ниже
	// нее - единицы, и число ведущих нулей = 32 - населенность.
	x |= x >> 1
	x |= x >> 2
	x |= x >> 4
	x |= x >> 8
	x |= x >> 16
	x = x - ((x >> 1) & 0x55555555)
	x = (x & 0x33333333) + ((x >> 2) & 0x33333333)
	x = (x + (x >> 4)) & 0x0f0f0f0f
	return 32 - (x*0x01010101)>>24
}

func next_pow2(x uint64) uint64 {
	// Для x >= 1: 2^(popcount(smear(x-1))). Для x = 0: x-1 = 0xFFFF...F,
	// smears даёт 64 единицы, а (64 & 63) = 0, то есть 1 << 0 = 1 - как раз
	// ответ для нуля. Маска 63 здесь не костыль: она же спасает от сдвига
	// на 64, который в Go дал бы 0, а в Java - сдвиг на 0.
	y := x - 1
	y |= y >> 1
	y |= y >> 2
	y |= y >> 4
	y |= y >> 8
	y |= y >> 16
	y |= y >> 32
	y = y - ((y >> 1) & 0x5555555555555555)
	y = (y & 0x3333333333333333) + ((y >> 2) & 0x3333333333333333)
	y = (y + (y >> 4)) & 0x0f0f0f0f0f0f0f0f
	return 1 << ((y * 0x0101010101010101) >> 56 & 63)
}

func sign_extend(x uint64, b uint) int64 {
	// b младших бит как знаковое. Знаковый бит - b-1; вычитание его же
	// дважды (в виде m) и есть расширение: (v ^ m) - m.
	// Сдвиги маскируются на 63: в Java сдвиг на 64 - это сдвиг на 0,
	// и без маски b = 64 дал бы маску 0 вместо всех единиц.
	m := uint64(1) << ((b - 1) & 63)
	mask := ^uint64(0) >> ((64 - b) & 63)
	v := x & mask
	return int64((v ^ m) - m)
}

func sat_add32(a, b int32) int32 {
	// Складываем в 64 битах: там переполнения int32 не случается, и есть
	// место, где сравнить сумму с границами. Дальше два «зажима» маской:
	// (s - hi) >> 63 равно -1, пока s < hi, и 0 после; ~ от него - маска
	// «пора прижать к границе».
	s := int64(a) + int64(b)
	hi := int64(1)<<31 - 1
	lo := -int64(1) << 31
	t := s + ((hi - s) & ^((s - hi) >> 63))
	t = t + ((lo - t) & ^((lo - t) >> 63))
	return int32(t)
}

// --- ветвящиеся версии, только для замеров ---

func bswap32_branchy(x uint32) uint32 {
	var r uint32
	for i := 0; i < 4; i++ {
		r = r<<8 | x&0xff
		x >>= 8
	}
	return r
}

func is_pow2_branchy(x uint64) uint32 {
	if x == 0 {
		return 0
	}
	if x&(x-1) == 0 {
		return 1
	}
	return 0
}

func parity32_branchy(x uint32) uint32 {
	p := uint32(0)
	for x != 0 {
		p ^= x & 1
		x >>= 1
	}
	return p
}

func popcount32_branchy(x uint32) uint32 {
	c := uint32(0)
	for x != 0 {
		c += x & 1
		x >>= 1
	}
	return c
}

func ctz32_branchy(x uint32) uint32 {
	n := uint32(0)
	for x&1 == 0 {
		n++
		x >>= 1
	}
	return n
}

func clz32_branchy(x uint32) uint32 {
	n := uint32(0)
	for x&0x80000000 == 0 {
		n++
		x <<= 1
	}
	return n
}

func next_pow2_branchy(x uint64) uint64 {
	if x <= 1 {
		return 1
	}
	p := uint64(1)
	for p < x {
		p <<= 1
	}
	return p
}

func sign_extend_branchy(x uint64, b uint) int64 {
	if b == 64 {
		return int64(x)
	}
	m := uint64(1) << (b - 1)
	v := x & (m<<1 - 1)
	if v&m != 0 {
		return int64(v) - int64(m<<1)
	}
	return int64(v)
}

func sat_add32_branchy(a, b int32) int32 {
	s := int64(a) + int64(b)
	if s > int64(1)<<31-1 {
		return int32(int64(1)<<31 - 1)
	}
	if s < -int64(1)<<31 {
		return int32(-int64(1) << 31)
	}
	return int32(s)
}

// --- встроенные функции: эталон и точка сравнения ---
//
// На GOAMD64=v1 обертки над math/bits разворачиваются в проверку
// runtime.x86HasPOPCNT с переходом, поэтому в проверке «нет переходов» они
// не участвуют. Зато именно они дают POPCNT/LZCNT/TZCNT на v3.

func hw_bswap32(x uint32) uint32 { return bits.ReverseBytes32(x) }

func hw_is_pow2(x uint64) uint32 {
	// Одна POPCNT плюс сравнение с единицей: это и есть машинный ответ
	// на вопрос «ровно один бит».
	if bits.OnesCount64(x) == 1 {
		return 1
	}
	return 0
}

func hw_parity32(x uint32) uint32 { return uint32(bits.OnesCount32(x) & 1) }

func hw_popcount32(x uint32) uint32 { return uint32(bits.OnesCount32(x)) }

func hw_ctz32(x uint32) uint32 { return uint32(bits.TrailingZeros32(x)) }

func hw_clz32(x uint32) uint32 { return uint32(bits.LeadingZeros32(x)) }

// --- сдвиги, деление на 7, обмен: нужны ради ассемблера ---

func f_and(x uint32) uint32 { return x & 0xff }

func f_or(x uint32) uint32 { return x | 1 }

func f_shl(x uint32) uint32 { return x << 3 }

func f_sar(x int32) int32 { return x >> 3 }

func f_shr(x uint32) uint32 { return x >> 3 }

func f_xor(x uint32) uint32 { return x ^ (x >> 16) }

func d7(x int32) int32 { return x / 7 }

func m7(x int32) int32 { return x % 7 }

func d7v(x, d int32) int32 { return x / d }

func m7v(x, d int32) int32 { return x % d }

func swap3_xor(a, b, c int32) (int32, int32, int32) {
	a ^= b
	b ^= a
	a ^= b
	b ^= c
	c ^= b
	b ^= c
	return a, b, c
}

func swap3_add(a, b, c int32) (int32, int32, int32) {
	a = a + b
	b = a - b
	a = a - b
	b = b + c
	c = b - c
	b = b - c
	return a, b, c
}

func swap3_tmp(a, b, c int32) (int32, int32, int32) {
	t := a
	a = b
	b = c
	c = t
	return a, b, c
}

// --- эталон для сверки ---
//
// Встроенные math/bits и наивные реализации с ветвлениями: они и есть
// независимая проверка. В них можно все, что нельзя в девяти функциях.

func ref_bswap32(x uint32) uint32 { return bits.ReverseBytes32(x) }

func ref_is_pow2(x uint64) uint32 {
	if bits.OnesCount64(x) == 1 {
		return 1
	}
	return 0
}

func ref_parity32(x uint32) uint32 { return uint32(bits.OnesCount32(x) & 1) }

func ref_popcount32(x uint32) uint32 { return uint32(bits.OnesCount32(x)) }

func ref_ctz32(x uint32) uint32 { return uint32(bits.TrailingZeros32(x)) }

func ref_clz32(x uint32) uint32 { return uint32(bits.LeadingZeros32(x)) }

func ref_next_pow2(x uint64) uint64 {
	if x <= 1 {
		return 1
	}
	return uint64(1) << (64 - bits.LeadingZeros64(x-1))
}

func ref_sign_extend(x uint64, b uint) int64 {
	if b == 64 {
		return int64(x)
	}
	m := uint64(1) << (b - 1)
	v := x & (m<<1 - 1)
	if v&m != 0 {
		return int64(v) - int64(m<<1)
	}
	return int64(v)
}

func ref_sat_add32(a, b int32) int32 {
	s := int64(a) + int64(b)
	if s > int64(1)<<31-1 {
		return int32(int64(1)<<31 - 1)
	}
	if s < -int64(1)<<31 {
		return int32(-int64(1) << 31)
	}
	return int32(s)
}

// --- проверка ---

// lcg - общий для трех языков генератор: одни и те же входы, чтобы
// результаты можно было сравнивать построчно между языками.
type lcg struct{ s uint64 }

func (r *lcg) next() uint64 {
	r.s = r.s*6364136223846793005 + 1442695040888963407
	return r.s
}

var checks, failures int
var quiet bool

// cmp печатает строку проверки и считает расхождения.
// Формат: функция аргументы got want вердикт, got/want - 64 бита в hex.
func cmp(fn, args string, got, want uint64) {
	verdict := "ok"
	if got != want {
		verdict = "FAIL"
		failures++
	}
	checks++
	if !quiet || got != want {
		fmt.Printf("%s %s %016x %016x %s\n", fn, args, got, want, verdict)
	}
}

func cmp32(fn, args string, got, want uint32) { cmp(fn, args, uint64(got), uint64(want)) }

// check сверяет девять функций с эталоном. rounds - сколько случайных
// входов на функцию, quiet - печатать только расхождения.
func check(rounds int, silent bool) {
	quiet = silent
	if !quiet {
		fmt.Println("# формат: функция аргументы got want вердикт; got/want - 64 бита в hex")
	}

	// Границы из задания: 0, 1, 2^31, 2^32-1, 2^63, 2^64-1, INT32_MIN/MAX.
	for _, x := range []uint32{
		0x11223344, 0, 0xffffffff, 0xff, 0x12345678, 1, 0x80000000, 0x00ff00ff,
	} {
		cmp32("bswap32", fmt.Sprintf("%x", x), bswap32(x), ref_bswap32(x))
	}
	for _, x := range []uint64{
		0, 1, 2, 3, 6, 1 << 31, 1<<31 + 1, 1 << 62, 1 << 63, 0xffffffffffffffff,
	} {
		cmp32("is_pow2", fmt.Sprintf("%x", x), is_pow2(x), ref_is_pow2(x))
	}
	for _, x := range []uint32{0, 1, 3, 7, 0xffffffff, 0x80000000, 0x0f, 0x55555555} {
		cmp32("parity32", fmt.Sprintf("%x", x), parity32(x), ref_parity32(x))
	}
	for _, x := range []uint32{0, 1, 0xffffffff, 0x80000000, 0x55555555, 0xf0f0f0f0, 0x7fffffff} {
		cmp32("popcount32", fmt.Sprintf("%x", x), popcount32(x), ref_popcount32(x))
	}
	for _, x := range []uint32{1, 2, 8, 0x80000000, 0xffffffff, 0xfffffff0, 6} {
		cmp32("ctz32", fmt.Sprintf("%x", x), ctz32(x), ref_ctz32(x))
	}
	for _, x := range []uint32{1, 2, 0x80000000, 0xffffffff, 0x0000ffff, 0x00ffffff, 0x7fffffff} {
		cmp32("clz32", fmt.Sprintf("%x", x), clz32(x), ref_clz32(x))
	}
	for _, x := range []uint64{
		0, 1, 2, 3, 8, 9, 1 << 31, 1 << 62, 1 << 63, 1<<62 + 1, 0x7fffffff, 0xffffffff,
	} {
		cmp("next_pow2", fmt.Sprintf("%x", x), next_pow2(x), ref_next_pow2(x))
	}
	for _, c := range []struct {
		x uint64
		b uint
	}{
		{0xf, 4}, {0x7, 4}, {0x80, 8}, {0xff, 8}, {0x7f, 8}, {0, 1}, {1, 1},
		{0xffffffffffffffff, 64}, {0x7fffffffffffffff, 64}, {0x8000000000000000, 64},
		{1, 64}, {0x3, 2}, {0x2, 2}, {0xffffffff, 32}, {0x80000000, 32},
	} {
		cmp("sign_extend", fmt.Sprintf("%x %d", c.x, c.b),
			uint64(sign_extend(c.x, c.b)), uint64(ref_sign_extend(c.x, c.b)))
	}
	for _, c := range []struct{ a, b int32 }{
		{1<<31 - 1, 1}, {-1 << 31, -1}, {0, 0}, {1, 2}, {1<<31 - 1, 1<<31 - 1},
		{-1 << 31, -1 << 31}, {1<<31 - 1, -1}, {-1 << 31, 1}, {-100, 50},
		{1 << 30, 1 << 30}, {-1, 1}, {0x7fffffff, 0x7fffffff},
	} {
		cmp("sat_add32", fmt.Sprintf("%x %x", uint32(c.a), uint32(c.b)),
			uint64(int64(sat_add32(c.a, c.b))), uint64(int64(ref_sat_add32(c.a, c.b))))
	}

	// Случайные входы: тот же генератор и то же число шагов во всех языках,
	// поэтому строки вывода трех программ обязаны совпасть.
	r := &lcg{12345}
	for i := 0; i < rounds; i++ {
		v := r.next()
		x32 := uint32(v >> 32)
		x32nz := x32 | 1
		b := uint(1 + (v>>58)%64)
		a, bb := int32(v), int32(v>>32)

		cmp32("bswap32", fmt.Sprintf("%x", x32), bswap32(x32), ref_bswap32(x32))
		cmp32("is_pow2", fmt.Sprintf("%x", v), is_pow2(v), ref_is_pow2(v))
		cmp32("parity32", fmt.Sprintf("%x", x32), parity32(x32), ref_parity32(x32))
		cmp32("popcount32", fmt.Sprintf("%x", x32), popcount32(x32), ref_popcount32(x32))
		cmp32("ctz32", fmt.Sprintf("%x", x32nz), ctz32(x32nz), ref_ctz32(x32nz))
		cmp32("clz32", fmt.Sprintf("%x", x32nz), clz32(x32nz), ref_clz32(x32nz))
		cmp("next_pow2", fmt.Sprintf("%x", v>>1), next_pow2(v>>1), ref_next_pow2(v>>1))
		cmp("sign_extend", fmt.Sprintf("%x %d", v, b),
			uint64(sign_extend(v, b)), uint64(ref_sign_extend(v, b)))
		cmp("sat_add32", fmt.Sprintf("%x %x", uint32(a), uint32(bb)),
			uint64(int64(sat_add32(a, bb))), uint64(int64(ref_sat_add32(a, bb))))
	}

	// Таблица из задания в десятичном виде: ее видно в выводе check.
	if !quiet {
		fmt.Println()
		fmt.Println("== граничные случаи из задания")
		for _, row := range specRows() {
			fmt.Printf("%-26s %s\n", row[0], row[1])
		}
		fmt.Println()
	}
	fmt.Printf("# проверок %d, расхождений %d\n", checks, failures)
	if failures != 0 {
		os.Exit(1)
	}
}

// specRows - таблица из задания числами.
func specRows() [][2]string {
	return [][2]string{
		{"is_pow2(0)", fmt.Sprintf("%d", is_pow2(0))},
		{"is_pow2(1)", fmt.Sprintf("%d", is_pow2(1))},
		{"is_pow2(1<<63)", fmt.Sprintf("%d", is_pow2(1<<63))},
		{"next_pow2(0)", fmt.Sprintf("%d", next_pow2(0))},
		{"next_pow2(8)", fmt.Sprintf("%d", next_pow2(8))},
		{"next_pow2(9)", fmt.Sprintf("%d", next_pow2(9))},
		{"sign_extend(0xF,4)", fmt.Sprintf("%d", sign_extend(0xf, 4))},
		{"sign_extend(0x7,4)", fmt.Sprintf("%d", sign_extend(0x7, 4))},
		{"sign_extend(0x80,8)", fmt.Sprintf("%d", sign_extend(0x80, 8))},
		{"sat_add32(MAX,1)", fmt.Sprintf("%d", sat_add32(1<<31-1, 1))},
		{"sat_add32(MIN,-1)", fmt.Sprintf("%d", sat_add32(-1<<31, -1))},
		{"bswap32(0x11223344)", fmt.Sprintf("0x%08x", bswap32(0x11223344))},
		{"popcount32(0xFFFFFFFF)", fmt.Sprintf("%d", popcount32(0xffffffff))},
		{"parity32(0)", fmt.Sprintf("%d", parity32(0))},
		{"clz32(1)", fmt.Sprintf("%d", clz32(1))},
		{"ctz32(1)", fmt.Sprintf("%d", ctz32(1))},
	}
}

// --- замеры ---
//
// Пустая функция той же сигнатуры (nop32, nop64...) дает цену цикла и
// накладных расходов, в сводке она вычитается.
//
// probes держит адреса всех функций: без этого компилятор встраивает их
// везде и символа в дампе -S не остается.

func nop32(x uint32) uint32 { return x }

func nop64to32(x uint64) uint32 { return uint32(x) }

func nop64to64(x uint64) uint64 { return x }

func nopSE(x uint64, b uint) int64 { return int64(x) }

func nopSA(a, b int32) int32 { return a }

// probes держит адреса всех функций, которые проверяет check_branchfree.sh.
// Без этого компилятор встраивает их везде и отдельных символов в дампе -S
// не остается, а проверять «нет переходов» надо именно по телу функции.
// Используется в main, чтобы компилятор не выбросил срез целиком.
var probes = []any{
	bswap32, is_pow2, parity32, popcount32, ctz32, clz32, next_pow2,
	sign_extend, sat_add32,
	bswap32_branchy, is_pow2_branchy, parity32_branchy, popcount32_branchy,
	ctz32_branchy, clz32_branchy, next_pow2_branchy, sign_extend_branchy,
	sat_add32_branchy,
	hw_bswap32, hw_is_pow2, hw_parity32, hw_popcount32, hw_ctz32, hw_clz32,
	f_and, f_or, f_shl, f_sar, f_shr, f_xor,
	d7, m7, d7v, m7v, swap3_xor, swap3_add, swap3_tmp,
}

//
// Два набора данных, потому что они отвечают на разные вопросы:
//
//   l1   4096 элементов (16-32 КиБ), проход повторяется reps раз. Набор
//        целиком в L1, поэтому время меряет работу АЛУ, а не память.
//   l3   1 МиБ элементов (4-8 МиБ на массив), один проход. В L2 не влезает,
//        в L3 (16 МиБ) влезает. Назван честно: до DRAM дело не доходит,
//        потому что обход последовательный и префетчер его тянет заранее.
//        Поэтому времена тут почти те же, что на l1 - и это результат, а не
//        ошибка (см. REPORT.md).
//
// В обоих случаях на одно измерение приходится одинаковое число операций
// (1 << 20), поэтому ns_per_op сравнимо между наборами.

type dataset struct {
	name string
	reps int
	a32  []uint32
	nz32 []uint32
	a64  []uint64
	p64  []uint64
	bits []uint
	i32a []int32
	i32b []int32
}

func load(name string, n, reps int) dataset {
	d := dataset{
		name: name, reps: reps,
		a32:  make([]uint32, n),
		nz32: make([]uint32, n),
		a64:  make([]uint64, n),
		p64:  make([]uint64, n),
		bits: make([]uint, n),
		i32a: make([]int32, n),
		i32b: make([]int32, n),
	}
	r := &lcg{2024}
	for i := 0; i < n; i++ {
		v := r.next()
		d.a32[i] = uint32(v >> 32)
		d.nz32[i] = uint32(v>>32) | 1
		d.a64[i] = v
		d.p64[i] = v >> 1 // область next_pow2: x <= 2^63
		d.bits[i] = uint(1 + (v>>58)%64)
		d.i32a[i] = int32(v)
		d.i32b[i] = int32(v >> 32)
	}
	return d
}

type benchCase struct {
	fn     string
	family string
	pass   func() uint64
}

// Каждый случай - отдельный цикл с прямым вызовом: через переменную
// func(...) компилятор не встраивает, и в замере сидит косвенный вызов
// (около 1.3 нс), который прячет тело короткой функции.
//
// Цикл развернут на 4: без этого накладные расходы цикла стоят 0.43 нс на
// элемент - больше, чем POPCNT. Длины наборов кратны 4, хвоста нет.

func (d dataset) cases() []benchCase {
	r := d.reps
	a32, nz32, a64, p64 := d.a32, d.nz32, d.a64, d.p64
	bitsArr, i32a, i32b := d.bits, d.i32a, d.i32b
	_ = bitsArr
	_ = i32a
	_ = i32b

	return []benchCase{
		{"loop", "baseline", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(a32[i+0])
					acc += uint64(a32[i+1])
					acc += uint64(a32[i+2])
					acc += uint64(a32[i+3])
				}
			}
			return acc
		}},
		{"nop32", "call", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(nop32(a32[i+0]))
					acc += uint64(nop32(a32[i+1]))
					acc += uint64(nop32(a32[i+2]))
					acc += uint64(nop32(a32[i+3]))
				}
			}
			return acc
		}},
		{"bswap32", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(bswap32(a32[i+0]))
					acc += uint64(bswap32(a32[i+1]))
					acc += uint64(bswap32(a32[i+2]))
					acc += uint64(bswap32(a32[i+3]))
				}
			}
			return acc
		}},
		{"bswap32", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(bswap32_branchy(a32[i+0]))
					acc += uint64(bswap32_branchy(a32[i+1]))
					acc += uint64(bswap32_branchy(a32[i+2]))
					acc += uint64(bswap32_branchy(a32[i+3]))
				}
			}
			return acc
		}},
		{"bswap32", "builtin", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(hw_bswap32(a32[i+0]))
					acc += uint64(hw_bswap32(a32[i+1]))
					acc += uint64(hw_bswap32(a32[i+2]))
					acc += uint64(hw_bswap32(a32[i+3]))
				}
			}
			return acc
		}},
		{"is_pow2", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(is_pow2(a64[i+0]))
					acc += uint64(is_pow2(a64[i+1]))
					acc += uint64(is_pow2(a64[i+2]))
					acc += uint64(is_pow2(a64[i+3]))
				}
			}
			return acc
		}},
		{"is_pow2", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(is_pow2_branchy(a64[i+0]))
					acc += uint64(is_pow2_branchy(a64[i+1]))
					acc += uint64(is_pow2_branchy(a64[i+2]))
					acc += uint64(is_pow2_branchy(a64[i+3]))
				}
			}
			return acc
		}},
		{"is_pow2", "builtin", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(hw_is_pow2(a64[i+0]))
					acc += uint64(hw_is_pow2(a64[i+1]))
					acc += uint64(hw_is_pow2(a64[i+2]))
					acc += uint64(hw_is_pow2(a64[i+3]))
				}
			}
			return acc
		}},
		{"parity32", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(parity32(a32[i+0]))
					acc += uint64(parity32(a32[i+1]))
					acc += uint64(parity32(a32[i+2]))
					acc += uint64(parity32(a32[i+3]))
				}
			}
			return acc
		}},
		{"parity32", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(parity32_branchy(a32[i+0]))
					acc += uint64(parity32_branchy(a32[i+1]))
					acc += uint64(parity32_branchy(a32[i+2]))
					acc += uint64(parity32_branchy(a32[i+3]))
				}
			}
			return acc
		}},
		{"parity32", "builtin", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(hw_parity32(a32[i+0]))
					acc += uint64(hw_parity32(a32[i+1]))
					acc += uint64(hw_parity32(a32[i+2]))
					acc += uint64(hw_parity32(a32[i+3]))
				}
			}
			return acc
		}},
		{"popcount32", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(popcount32(a32[i+0]))
					acc += uint64(popcount32(a32[i+1]))
					acc += uint64(popcount32(a32[i+2]))
					acc += uint64(popcount32(a32[i+3]))
				}
			}
			return acc
		}},
		{"popcount32", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(popcount32_branchy(a32[i+0]))
					acc += uint64(popcount32_branchy(a32[i+1]))
					acc += uint64(popcount32_branchy(a32[i+2]))
					acc += uint64(popcount32_branchy(a32[i+3]))
				}
			}
			return acc
		}},
		{"popcount32", "builtin", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a32); i += 4 {
					acc += uint64(hw_popcount32(a32[i+0]))
					acc += uint64(hw_popcount32(a32[i+1]))
					acc += uint64(hw_popcount32(a32[i+2]))
					acc += uint64(hw_popcount32(a32[i+3]))
				}
			}
			return acc
		}},
		{"ctz32", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(nz32); i += 4 {
					acc += uint64(ctz32(nz32[i+0]))
					acc += uint64(ctz32(nz32[i+1]))
					acc += uint64(ctz32(nz32[i+2]))
					acc += uint64(ctz32(nz32[i+3]))
				}
			}
			return acc
		}},
		{"ctz32", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(nz32); i += 4 {
					acc += uint64(ctz32_branchy(nz32[i+0]))
					acc += uint64(ctz32_branchy(nz32[i+1]))
					acc += uint64(ctz32_branchy(nz32[i+2]))
					acc += uint64(ctz32_branchy(nz32[i+3]))
				}
			}
			return acc
		}},
		{"ctz32", "builtin", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(nz32); i += 4 {
					acc += uint64(hw_ctz32(nz32[i+0]))
					acc += uint64(hw_ctz32(nz32[i+1]))
					acc += uint64(hw_ctz32(nz32[i+2]))
					acc += uint64(hw_ctz32(nz32[i+3]))
				}
			}
			return acc
		}},
		{"clz32", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(nz32); i += 4 {
					acc += uint64(clz32(nz32[i+0]))
					acc += uint64(clz32(nz32[i+1]))
					acc += uint64(clz32(nz32[i+2]))
					acc += uint64(clz32(nz32[i+3]))
				}
			}
			return acc
		}},
		{"clz32", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(nz32); i += 4 {
					acc += uint64(clz32_branchy(nz32[i+0]))
					acc += uint64(clz32_branchy(nz32[i+1]))
					acc += uint64(clz32_branchy(nz32[i+2]))
					acc += uint64(clz32_branchy(nz32[i+3]))
				}
			}
			return acc
		}},
		{"clz32", "builtin", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(nz32); i += 4 {
					acc += uint64(hw_clz32(nz32[i+0]))
					acc += uint64(hw_clz32(nz32[i+1]))
					acc += uint64(hw_clz32(nz32[i+2]))
					acc += uint64(hw_clz32(nz32[i+3]))
				}
			}
			return acc
		}},
		{"next_pow2", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(p64); i += 4 {
					acc += uint64(next_pow2(p64[i+0]))
					acc += uint64(next_pow2(p64[i+1]))
					acc += uint64(next_pow2(p64[i+2]))
					acc += uint64(next_pow2(p64[i+3]))
				}
			}
			return acc
		}},
		{"next_pow2", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(p64); i += 4 {
					acc += uint64(next_pow2_branchy(p64[i+0]))
					acc += uint64(next_pow2_branchy(p64[i+1]))
					acc += uint64(next_pow2_branchy(p64[i+2]))
					acc += uint64(next_pow2_branchy(p64[i+3]))
				}
			}
			return acc
		}},
		{"sign_extend", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(sign_extend(a64[i+0], bitsArr[i+0]))
					acc += uint64(sign_extend(a64[i+1], bitsArr[i+1]))
					acc += uint64(sign_extend(a64[i+2], bitsArr[i+2]))
					acc += uint64(sign_extend(a64[i+3], bitsArr[i+3]))
				}
			}
			return acc
		}},
		{"sign_extend", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(sign_extend_branchy(a64[i+0], bitsArr[i+0]))
					acc += uint64(sign_extend_branchy(a64[i+1], bitsArr[i+1]))
					acc += uint64(sign_extend_branchy(a64[i+2], bitsArr[i+2]))
					acc += uint64(sign_extend_branchy(a64[i+3], bitsArr[i+3]))
				}
			}
			return acc
		}},
		{"sat_add32", "bf", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(i32a); i += 4 {
					acc += uint64(uint32(sat_add32(i32a[i+0], i32b[i+0])))
					acc += uint64(uint32(sat_add32(i32a[i+1], i32b[i+1])))
					acc += uint64(uint32(sat_add32(i32a[i+2], i32b[i+2])))
					acc += uint64(uint32(sat_add32(i32a[i+3], i32b[i+3])))
				}
			}
			return acc
		}},
		{"sat_add32", "branchy", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(i32a); i += 4 {
					acc += uint64(uint32(sat_add32_branchy(i32a[i+0], i32b[i+0])))
					acc += uint64(uint32(sat_add32_branchy(i32a[i+1], i32b[i+1])))
					acc += uint64(uint32(sat_add32_branchy(i32a[i+2], i32b[i+2])))
					acc += uint64(uint32(sat_add32_branchy(i32a[i+3], i32b[i+3])))
				}
			}
			return acc
		}},
		{"nop64to32", "call", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(nop64to32(a64[i+0]))
					acc += uint64(nop64to32(a64[i+1]))
					acc += uint64(nop64to32(a64[i+2]))
					acc += uint64(nop64to32(a64[i+3]))
				}
			}
			return acc
		}},
		{"nop64to64", "call", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(p64); i += 4 {
					acc += uint64(nop64to64(p64[i+0]))
					acc += uint64(nop64to64(p64[i+1]))
					acc += uint64(nop64to64(p64[i+2]))
					acc += uint64(nop64to64(p64[i+3]))
				}
			}
			return acc
		}},
		{"nopSE", "call", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(a64); i += 4 {
					acc += uint64(nopSE(a64[i], bitsArr[i]))
					acc += uint64(nopSE(a64[i+1], bitsArr[i+1]))
					acc += uint64(nopSE(a64[i+2], bitsArr[i+2]))
					acc += uint64(nopSE(a64[i+3], bitsArr[i+3]))
				}
			}
			return acc
		}},
		{"nopSA", "call", func() uint64 {
			var acc uint64
			for k := 0; k < r; k++ {
				for i := 0; i < len(i32a); i += 4 {
					acc += uint64(uint32(nopSA(i32a[i], i32b[i])))
					acc += uint64(uint32(nopSA(i32a[i+1], i32b[i+1])))
					acc += uint64(uint32(nopSA(i32a[i+2], i32b[i+2])))
					acc += uint64(uint32(nopSA(i32a[i+3], i32b[i+3])))
				}
			}
			return acc
		}},
	}
}

func bench() {
	const runs, meas = 3, 7
	sets := []dataset{
		load("l1", 4096, 256),
		load("l3", 1<<20, 1),
	}

	fmt.Println("lang,func,family,dataset,run,measure,ns_per_op,checksum")
	for _, d := range sets {
		for _, c := range d.cases() {
			c.pass()
			c.pass() // прогрев
			for run := 1; run <= runs; run++ {
				for m := 1; m <= meas; m++ {
					t0 := time.Now()
					acc := c.pass()
					dt := time.Since(t0).Seconds()
					ops := float64(len(d.a32) * d.reps)
					fmt.Printf("go,%s,%s,%s,%d,%d,%.6f,%d\n",
						c.fn, c.family, d.name, run, m, dt*1e9/ops, acc)
				}
			}
		}
	}
}

// --- деление на 7 и обмен ---
//
// Делитель лежит в переменной пакета, а не в литерале: иначе компилятор
// свернет его в константу и мерить будет нечего.
//
// Обмен меряется тремя отдельными циклами с прямым вызовом. Накопитель
// несимметричный: XOR всех трех переменных не зависит от перестановки.

var seven int32 = 7

func bench6() {
	const n = 1 << 20
	xs := make([]int32, n)
	r := &lcg{777}
	for i := range xs {
		xs[i] = int32(r.next() >> 32)
	}

	fmt.Println("lang,func,run,measure,ns_per_op,checksum")
	run := func(name string, pass func() uint64) {
		pass()
		pass() // прогрев
		for rr := 1; rr <= 3; rr++ {
			for m := 1; m <= 7; m++ {
				t0 := time.Now()
				acc := pass()
				dt := time.Since(t0).Seconds()
				fmt.Printf("go,%s,%d,%d,%.6f,%d\n", name, rr, m, dt*1e9/float64(n), acc)
			}
		}
	}

	divCases := []struct {
		name string
		f    func(int32) int32
	}{
		{"d7", d7},
		{"d7v", func(x int32) int32 { return d7v(x, seven) }},
		{"m7", m7},
		{"m7v", func(x int32) int32 { return m7v(x, seven) }},
	}
	for _, c := range divCases {
		f := c.f
		run(c.name, func() uint64 {
			var acc uint64
			for _, v := range xs {
				acc += uint64(uint32(f(v)))
			}
			return acc
		})
	}

	// Три отдельных цикла: так вызов прямой и встраивается.
	run("swap3_xor", func() uint64 {
		a, b, c := int32(1), int32(2), int32(3)
		var acc uint64
		for _, v := range xs {
			a, b, c = swap3_xor(a+v, b, c)
			acc += uint64(uint32(a)) + uint64(uint32(b))<<1 + uint64(uint32(c))<<2
		}
		return acc
	})
	run("swap3_add", func() uint64 {
		a, b, c := int32(1), int32(2), int32(3)
		var acc uint64
		for _, v := range xs {
			a, b, c = swap3_add(a+v, b, c)
			acc += uint64(uint32(a)) + uint64(uint32(b))<<1 + uint64(uint32(c))<<2
		}
		return acc
	})
	run("swap3_tmp", func() uint64 {
		a, b, c := int32(1), int32(2), int32(3)
		var acc uint64
		for _, v := range xs {
			a, b, c = swap3_tmp(a+v, b, c)
			acc += uint64(uint32(a)) + uint64(uint32(b))<<1 + uint64(uint32(c))<<2
		}
		return acc
	})
}

// asmMode дергает функции частей 5-6, чтобы линкер их не выбросил.
func asmMode() {
	fmt.Println(strings.Join([]string{
		fmt.Sprintf("%x", f_and(0xdeadbeef)),
		fmt.Sprintf("%x", f_or(0x10)),
		fmt.Sprintf("%x", f_shl(3)),
		fmt.Sprintf("%d", f_sar(-1024)),
		fmt.Sprintf("%x", f_shr(0xffffffff)),
		fmt.Sprintf("%x", f_xor(0x12345678)),
		fmt.Sprintf("%d", d7(-12345)),
		fmt.Sprintf("%d", m7(-12345)),
		fmt.Sprintf("%d", d7v(-12345, 7)),
		fmt.Sprintf("%d", m7v(-12345, 7)),
	}, " "))
	a, b, c := swap3_xor(1, 2, 3)
	fmt.Println(a, b, c)
	a, b, c = swap3_add(1, 2, 3)
	fmt.Println(a, b, c)
	a, b, c = swap3_tmp(1, 2, 3)
	fmt.Println(a, b, c)
}

func main() {
	mode := "bench"
	if len(os.Args) > 1 {
		mode = os.Args[1]
	}
	// Обращение к probes не дает компилятору выбросить адреса функций.
	_ = len(probes)

	switch mode {
	case "check":
		rounds, silent := 64, false
		if len(os.Args) > 2 {
			rounds, _ = strconv.Atoi(os.Args[2])
		}
		if len(os.Args) > 3 && os.Args[3] == "quiet" {
			silent = true
		}
		check(rounds, silent)
	case "asm":
		asmMode()
	case "bench6":
		bench6()
	default:
		bench()
	}
}
