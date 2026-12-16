// benchmarks/nativo_vs/bench.c — mismas pruebas que bench.cfv.
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>
static double ms(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e3 + t.tv_nsec / 1e6; }
static int64_t fib(int64_t n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
static int64_t primos(int64_t n) {
  int64_t cantidad = 0;
  for (int64_t c = 2; c <= n; c++) {
    int primo = 1;
    for (int64_t d = 2; d * d <= c && primo; d++) if (c % d == 0) primo = 0;
    if (primo) cantidad++;
  }
  return cantidad;
}
static uint8_t *datos; static int64_t ndatos;
static int64_t adler(void) {
  int64_t a = 1, b = 0;
  for (int64_t i = 0; i < ndatos; i++) { a = (a + datos[i]) % 65521; b = (b + a) % 65521; }
  return b * 65536 + a;
}
static int64_t bucle_suma(int64_t n) { int64_t s = 0; for (int64_t i = 0; i < n; i++) s = (s * 31 + i % 7) % 1000000007; return s; }
static int cmp(const void *x, const void *y) { int64_t a = *(const int64_t *)x, b = *(const int64_t *)y; return (a > b) - (a < b); }
static int64_t ordenar_lcg(int64_t n) {
  int64_t *l = malloc(n * sizeof *l), x = 12345;
  for (int64_t i = 0; i < n; i++) { x = (x * 1103515245 + 12345) % 2147483648LL; l[i] = x; }
  qsort(l, n, sizeof *l, cmp);
  int64_t r = l[0] + l[n / 2] + l[n - 1];
  free(l);
  return r;
}
// Barreras para que el compilador no saque el cálculo fuera de la zona medida
// (clang lo hacía con las funciones sin efectos y medía 0 ms).
#define BARRERA() __asm__ volatile("" : : : "memory")
#define MEDIR(nombre, expr) do { double mejor = -1; int64_t r = 0; for (int i = 0; i < 3; i++) { double a = ms(); BARRERA(); r = (expr); __asm__ volatile("" : "+r"(r) : : "memory"); double t = ms() - a; if (mejor < 0 || t < mejor) mejor = t; } printf("BENCH %s %.0f %lld\n", nombre, mejor, (long long)r); } while (0)
int main(void) {
  ndatos = 16777216; datos = malloc(ndatos);
  for (int64_t k = 0; k < ndatos; k++) datos[k] = (k * 7 + 3) % 256;
  volatile int64_t arg = 38, argp = 1000000, args = 100000000, argo = 1000000;
  MEDIR("fib", fib(arg));
  MEDIR("primos", primos(argp));
  MEDIR("adler", adler());
  MEDIR("bucle_suma", bucle_suma(args));
  MEDIR("ordenar", ordenar_lcg(argo));
  return 0;
}
