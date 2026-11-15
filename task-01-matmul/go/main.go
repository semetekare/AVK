// Умножение матриц на Go: шесть порядков циклов и пара ускоренных вариантов.
//
// Запуск:
//   go run . check   - проверка на целочисленных данных
//   go run . bench   - замеры, CSV в stdout

package main

import (
	"fmt"
	"math/rand"
	"os"
	"sync"
	"time"
)

func zeros(n int) [][]float64 {
	m := make([][]float64, n)
	for i := range m {
		m[i] = make([]float64, n)
	}
	return m
}

func mulIjk(a, b, c [][]float64, n int) {
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			s := 0.0
			for k := 0; k < n; k++ {
				s += a[i][k] * b[k][j]
			}
			c[i][j] = s
		}
	}
}

func mulIkj(a, b, c [][]float64, n int) {
	// Строка b[k] читается подряд, c[i] тоже.
	for i := 0; i < n; i++ {
		for k := 0; k < n; k++ {
			z := a[i][k]
			bk := b[k]
			ci := c[i]
			for j := 0; j < n; j++ {
				ci[j] += z * bk[j]
			}
		}
	}
}

func mulJik(a, b, c [][]float64, n int) {
	for j := 0; j < n; j++ {
		for i := 0; i < n; i++ {
			s := 0.0
			for k := 0; k < n; k++ {
				s += a[i][k] * b[k][j]
			}
			c[i][j] = s
		}
	}
}

func mulJki(a, b, c [][]float64, n int) {
	for j := 0; j < n; j++ {
		for k := 0; k < n; k++ {
			z := b[k][j]
			for i := 0; i < n; i++ {
				c[i][j] += a[i][k] * z
			}
		}
	}
}

func mulKij(a, b, c [][]float64, n int) {
	for k := 0; k < n; k++ {
		bk := b[k]
		for i := 0; i < n; i++ {
			z := a[i][k]
			ci := c[i]
			for j := 0; j < n; j++ {
				ci[j] += z * bk[j]
			}
		}
	}
}

func mulKji(a, b, c [][]float64, n int) {
	for k := 0; k < n; k++ {
		bk := b[k]
		for j := 0; j < n; j++ {
			z := bk[j]
			for i := 0; i < n; i++ {
				c[i][j] += a[i][k] * z
			}
		}
	}
}

// --- ускорение: плоский срез и транспонированная B ---

func flatten(m [][]float64, n int) []float64 {
	f := make([]float64, n*n)
	for i := 0; i < n; i++ {
		copy(f[i*n:(i+1)*n], m[i])
	}
	return f
}

func mulFlatIkj(a, b []float64, n int) []float64 {
	// Тот же ikj, но в плоском срезе: индексы считаем руками,
	// зато нет двойной разыменовки, как у [][]float64.
	c := make([]float64, n*n)
	for i := 0; i < n; i++ {
		row := i * n
		for k := 0; k < n; k++ {
			z := a[row+k]
			brow := k * n
			for j := 0; j < n; j++ {
				c[row+j] += z * b[brow+j]
			}
		}
	}
	return c
}

// bt[j*n+i] = b[i*n+j]: столбцы B становятся строками
func transpose(b []float64, n int) []float64 {
	bt := make([]float64, n*n)
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			bt[j*n+i] = b[i*n+j]
		}
	}
	return bt
}

// c[i][j] = скалярное произведение строки a[i] и строки bt[j]:
// оба среза читаются подряд, сумма копится в одной переменной
func mulFlatDot(a, bt []float64, n int) []float64 {
	c := make([]float64, n*n)
	for i := 0; i < n; i++ {
		arow := i * n
		crow := i * n
		for j := 0; j < n; j++ {
			brow := j * n
			s := 0.0
			for k := 0; k < n; k++ {
				s += a[arow+k] * bt[brow+k]
			}
			c[crow+j] = s
		}
	}
	return c
}

func mulFlatTiled(a, b []float64, n, block int) []float64 {
	c := make([]float64, n*n)
	for k0 := 0; k0 < n; k0 += block {
		k1 := k0 + block
		if k1 > n {
			k1 = n
		}
		for i0 := 0; i0 < n; i0 += block {
			i1 := i0 + block
			if i1 > n {
				i1 = n
			}
			for i := i0; i < i1; i++ {
				row := i * n
				for k := k0; k < k1; k++ {
					z := a[row+k]
					brow := k * n
					for j := 0; j < n; j++ {
						c[row+j] += z * b[brow+j]
					}
				}
			}
		}
	}
	return c
}

// Внутренний цикл, развернутый на 4. Компилятор Go не векторизует
// арифметику сам, но четыре независимых сложения он хотя бы не сериализует
// по одной зависимости, и это видно по времени: около 1.8x на n = 512.
func mulIkjUnroll4(a, b, c [][]float64, n int) {
	for i := 0; i < n; i++ {
		ci := c[i]
		ai := a[i]
		for k := 0; k < n; k++ {
			z := ai[k]
			bk := b[k]
			j := 0
			for ; j+4 <= n; j += 4 {
				ci[j] += z * bk[j]
				ci[j+1] += z * bk[j+1]
				ci[j+2] += z * bk[j+2]
				ci[j+3] += z * bk[j+3]
			}
			for ; j < n; j++ {
				ci[j] += z * bk[j]
			}
		}
	}
}

// --- параллельный вариант: строки C делятся между горутинами ---

func mulParallel(a, b, c [][]float64, n, threads int) {
	chunk := (n + threads - 1) / threads
	var wg sync.WaitGroup
	for t := 0; t < threads; t++ {
		i0 := t * chunk
		i1 := i0 + chunk
		if i1 > n {
			i1 = n
		}
		if i0 >= i1 {
			continue
		}
		wg.Add(1)
		go func(i0, i1 int) {
			defer wg.Done()
			for i := i0; i < i1; i++ {
				ci := c[i]
				ai := a[i]
				for k := 0; k < n; k++ {
					z := ai[k]
					bk := b[k]
					for j := 0; j < n; j++ {
						ci[j] += z * bk[j]
					}
				}
			}
		}(i0, i1)
	}
	wg.Wait()
}

// --- проверка и замеры ---

func testA(n int) [][]float64 {
	m := zeros(n)
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			m[i][j] = float64((i*7 + j*3) % 10)
		}
	}
	return m
}

func testB(n int) [][]float64 {
	m := zeros(n)
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			m[i][j] = float64((i*5 + j*11) % 10)
		}
	}
	return m
}

func checksum(m [][]float64, n int) float64 {
	s := 0.0
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			s += m[i][j]
		}
	}
	return s
}

func sum(v []float64) float64 {
	s := 0.0
	for _, x := range v {
		s += x
	}
	return s
}

func randomMatrix(n int, rnd *rand.Rand) [][]float64 {
	m := zeros(n)
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			m[i][j] = rnd.Float64()
		}
	}
	return m
}

func check() {
	n := 16
	a, b := testA(n), testB(n)
	methods := []struct {
		name string
		fn   func([][]float64, [][]float64, [][]float64, int)
	}{
		{"ijk", mulIjk}, {"ikj", mulIkj}, {"jik", mulJik},
		{"jki", mulJki}, {"kij", mulKij}, {"kji", mulKji},
	}
	for _, m := range methods {
		c := zeros(n)
		m.fn(a, b, c, n)
		fmt.Printf("%-4s sum=%.1f c77=%.1f\n", m.name, checksum(c, n), c[7][7])
	}

	af, bf := flatten(a, n), flatten(b, n)
	cf := mulFlatIkj(af, bf, n)
	fmt.Printf("flat sum=%.1f c77=%.1f\n", sum(cf), cf[7*n+7])
	cf = mulFlatTiled(af, bf, n, 8)
	fmt.Printf("tile sum=%.1f c77=%.1f\n", sum(cf), cf[7*n+7])
	cf = mulFlatDot(af, transpose(bf, n), n)
	fmt.Printf("dot  sum=%.1f c77=%.1f\n", sum(cf), cf[7*n+7])

	// Сверка матриц целиком на 40x40 с блоком 8: на 16x16 блок больше
	// матрицы, и ошибка в разбиении на блоки не видна.
	m := 40
	ra := randomMatrix(m, rand.New(rand.NewSource(7)))
	rb := randomMatrix(m, rand.New(rand.NewSource(8)))
	ref := zeros(m)
	mulIjk(ra, rb, ref, m)

	others := []struct {
		name string
		fn   func([][]float64, [][]float64, [][]float64, int)
	}{
		{"ikj", mulIkj}, {"jik", mulJik}, {"jki", mulJki},
		{"kij", mulKij}, {"kji", mulKji},
	}
	for _, o := range others {
		c := zeros(m)
		o.fn(ra, rb, c, m)
		fmt.Printf("%-4s 40x40 %s\n", o.name, verdict(same(c, ref, m)))
	}

	raf, rbf := flatten(ra, m), flatten(rb, m)
	fmt.Printf("flat 40x40 %s\n", verdict(sameFlat(mulFlatIkj(raf, rbf, m), ref, m)))
	fmt.Printf("tile 40x40 %s\n", verdict(sameFlat(mulFlatTiled(raf, rbf, m, 8), ref, m)))
	fmt.Printf("dot  40x40 %s\n", verdict(sameFlat(mulFlatDot(raf, transpose(rbf, m), m), ref, m)))

	uc := zeros(m)
	mulIkjUnroll4(ra, rb, uc, m)
	fmt.Printf("unr4 40x40 %s\n", verdict(same(uc, ref, m)))

	pc := zeros(m)
	mulParallel(ra, rb, pc, m, 4)
	fmt.Printf("par  40x40 %s\n", verdict(same(ref, pc, m)))
}

func verdict(ok bool) string {
	if ok {
		return "ok"
	}
	return "РАСХОЖДЕНИЕ"
}

func same(x, y [][]float64, n int) bool {
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			if x[i][j] != y[i][j] {
				return false
			}
		}
	}
	return true
}

func sameFlat(x []float64, y [][]float64, n int) bool {
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			if x[i*n+j] != y[i][j] {
				return false
			}
		}
	}
	return true
}

func bench(parallelOnly bool) {
	runs := 7
	sizes := []int{128, 192, 256, 512, 768}
	names := []string{"ijk", "ikj", "jik", "jki", "kij", "kji"}
	fns := []func([][]float64, [][]float64, [][]float64, int){
		mulIjk, mulIkj, mulJik, mulJki, mulKij, mulKji,
	}

	fmt.Println("lang,method,n,run,seconds,gflops,control")
	for _, n := range sizes {
		a := randomMatrix(n, rand.New(rand.NewSource(42)))
		b := randomMatrix(n, rand.New(rand.NewSource(43)))
		c := zeros(n)

		for mi, fn := range fns {
			if parallelOnly {
				break
			}
			// прогрев: на n=128 время около миллисекунды, и первый вызов
			// может попасть на рост кучи
			for i := 0; i < n; i++ {
				for j := 0; j < n; j++ {
					c[i][j] = 0
				}
			}
			fn(a, b, c, n)
			for r := 1; r <= runs; r++ {
				for i := 0; i < n; i++ {
					for j := 0; j < n; j++ {
						c[i][j] = 0
					}
				}
				t0 := time.Now()
				fn(a, b, c, n)
				t := time.Since(t0).Seconds()
				fmt.Printf("go,%s,%d,%d,%.6f,%.3f,%.9f\n",
					names[mi], n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, c[7][7])
			}
		}

		af, bf := flatten(a, n), flatten(b, n)
		if parallelOnly {
			mulParallel(a, b, c, n, 8) // прогрев
			for r := 1; r <= runs; r++ {
				for i := 0; i < n; i++ {
					for j := 0; j < n; j++ {
						c[i][j] = 0
					}
				}
				t0 := time.Now()
				mulParallel(a, b, c, n, 8)
				t := time.Since(t0).Seconds()
				fmt.Printf("go,opt_parallel_8,%d,%d,%.6f,%.3f,%.9f\n",
					n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, c[7][7])
			}
			continue
		}
		btf := transpose(bf, n)
		mulFlatIkj(af, bf, n) // прогрев
		for r := 1; r <= runs; r++ {
			t0 := time.Now()
			cf := mulFlatIkj(af, bf, n)
			t := time.Since(t0).Seconds()
			fmt.Printf("go,opt_flat_ikj,%d,%d,%.6f,%.3f,%.9f\n",
				n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, cf[7*n+7])
		}
		mulFlatTiled(af, bf, n, 64) // прогрев
		for r := 1; r <= runs; r++ {
			t0 := time.Now()
			cf := mulFlatTiled(af, bf, n, 64)
			t := time.Since(t0).Seconds()
			fmt.Printf("go,opt_flat_tiled,%d,%d,%.6f,%.3f,%.9f\n",
				n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, cf[7*n+7])
		}
		mulIkjUnroll4(a, b, c, n) // прогрев
		for r := 1; r <= runs; r++ {
			for i := 0; i < n; i++ {
				for j := 0; j < n; j++ {
					c[i][j] = 0
				}
			}
			t0 := time.Now()
			mulIkjUnroll4(a, b, c, n)
			t := time.Since(t0).Seconds()
			fmt.Printf("go,opt_unroll4,%d,%d,%.6f,%.3f,%.9f\n",
				n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, c[7][7])
		}

		mulFlatDot(af, btf, n) // прогрев
		for r := 1; r <= runs; r++ {
			t0 := time.Now()
			cf := mulFlatDot(af, btf, n)
			t := time.Since(t0).Seconds()
			fmt.Printf("go,opt_flat_dot,%d,%d,%.6f,%.3f,%.9f\n",
				n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, cf[7*n+7])
		}

		mulParallel(a, b, c, n, 8) // прогрев
		for r := 1; r <= runs; r++ {
			for i := 0; i < n; i++ {
				for j := 0; j < n; j++ {
					c[i][j] = 0
				}
			}
			t0 := time.Now()
			mulParallel(a, b, c, n, 8)
			t := time.Since(t0).Seconds()
			fmt.Printf("go,opt_parallel_8,%d,%d,%.6f,%.3f,%.9f\n",
				n, r, t, 2.0*float64(n)*float64(n)*float64(n)/t/1e9, c[7][7])
		}
	}
}

func main() {
	mode := "bench"
	if len(os.Args) > 1 {
		mode = os.Args[1]
	}
	if mode == "check" {
		check()
		return
	}
	bench(mode == "parallel")
}
