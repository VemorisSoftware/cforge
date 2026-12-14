/* tests/ffi/structs.c — biblioteca de C para probar extern con structs por
 * valor (1 a 64 bytes; enteros, decimales y mezclas; en registros y en
 * memoria), float de 32 bits y funciones variádicas. Se compila en cada
 * plataforma con el compilador de C del sistema (prueba.sh). */
#include <stdarg.h>
#include <stdint.h>

#if defined(_WIN32)
#define EXP __declspec(dllexport)
#else
#define EXP __attribute__((visibility("default")))
#endif

typedef struct { int8_t a; } S1;
typedef struct { int16_t a; } S2;
typedef struct { int8_t a, b, c; } S3;
typedef struct { int32_t a; } S4;
typedef struct { float x; } F1;
typedef struct { int32_t a; int16_t b; } S6;
typedef struct { float x, y; } F2;
typedef struct { double x; } D1;
typedef struct { int32_t a; float b; } M8;
typedef struct { int64_t a; int32_t b; } S12;
typedef struct { float x, y, z; } F3;
typedef struct { double x, y; } D2;
typedef struct { int64_t a; double b; } M16;
typedef struct { double a; int64_t b; } M16b;
typedef struct { float a; int32_t b; double c; } M16c;
typedef struct { double x, y, z, w; } D4;
typedef struct { int64_t a, b, c; } S24;
typedef struct { double a; int8_t b; float c; int16_t d; int64_t e; } MX;
typedef struct { int64_t a, b, c, d, e, f, g, h; } S64;
typedef struct { uint8_t a; uint16_t b; uint32_t c; } U8;

EXP int64_t s1_suma(S1 s) { return s.a; }
EXP S1 s1_crear(int64_t a) { S1 s = { (int8_t)a }; return s; }
EXP int64_t s2_suma(S2 s) { return s.a; }
EXP S2 s2_crear(int64_t a) { S2 s = { (int16_t)a }; return s; }
EXP int64_t s3_suma(S3 s) { return s.a * 10000 + s.b * 100 + s.c; }
EXP S3 s3_crear(int64_t a, int64_t b, int64_t c) { S3 s = { (int8_t)a, (int8_t)b, (int8_t)c }; return s; }
EXP int64_t s4_suma(S4 s) { return s.a; }
EXP S4 s4_crear(int64_t a) { S4 s = { (int32_t)a }; return s; }
EXP double f1_suma(F1 s) { return s.x; }
EXP F1 f1_crear(double x) { F1 s = { (float)x }; return s; }
EXP int64_t s6_suma(S6 s) { return s.a * 100000 + s.b; }
EXP S6 s6_crear(int64_t a, int64_t b) { S6 s = { (int32_t)a, (int16_t)b }; return s; }
EXP double f2_suma(F2 s) { return s.x * 10 + s.y; }
EXP F2 f2_crear(double x, double y) { F2 s = { (float)x, (float)y }; return s; }
EXP double d1_suma(D1 s) { return s.x; }
EXP D1 d1_crear(double x) { D1 s = { x }; return s; }
EXP double m8_suma(M8 s) { return s.a * 1000 + s.b; }
EXP M8 m8_crear(int64_t a, double b) { M8 s = { (int32_t)a, (float)b }; return s; }
EXP int64_t s12_suma(S12 s) { return s.a * 1000 + s.b; }
EXP S12 s12_crear(int64_t a, int64_t b) { S12 s = { a, (int32_t)b }; return s; }
EXP double f3_suma(F3 s) { return s.x * 100 + s.y * 10 + s.z; }
EXP F3 f3_crear(double x, double y, double z) { F3 s = { (float)x, (float)y, (float)z }; return s; }
EXP double d2_suma(D2 s) { return s.x * 10 + s.y; }
EXP D2 d2_crear(double x, double y) { D2 s = { x, y }; return s; }
EXP double m16_suma(M16 s) { return s.a * 1000 + s.b; }
EXP M16 m16_crear(int64_t a, double b) { M16 s = { a, b }; return s; }
EXP double m16b_suma(M16b s) { return s.a * 1000 + s.b; }
EXP M16b m16b_crear(double a, int64_t b) { M16b s = { a, b }; return s; }
EXP double m16c_suma(M16c s) { return s.a * 10000 + s.b * 100 + s.c; }
EXP M16c m16c_crear(double a, int64_t b, double c) { M16c s = { (float)a, (int32_t)b, c }; return s; }
EXP double d4_suma(D4 s) { return s.x * 1000 + s.y * 100 + s.z * 10 + s.w; }
EXP D4 d4_crear(double x, double y, double z, double w) { D4 s = { x, y, z, w }; return s; }
EXP int64_t s24_suma(S24 s) { return s.a * 10000 + s.b * 100 + s.c; }
EXP S24 s24_crear(int64_t a, int64_t b, int64_t c) { S24 s = { a, b, c }; return s; }
EXP double mx_suma(MX s) { return s.a * 10000 + s.b * 1000 + s.c * 100 + s.d * 10 + s.e; }
EXP MX mx_crear(double a, int64_t b, double c, int64_t d, int64_t e) { MX s = { a, (int8_t)b, (float)c, (int16_t)d, e }; return s; }
EXP int64_t s64_suma(S64 s) { return s.a + s.b * 2 + s.c * 3 + s.d * 4 + s.e * 5 + s.f * 6 + s.g * 7 + s.h * 8; }
EXP S64 s64_crear(int64_t k) { S64 s = { k, k + 1, k + 2, k + 3, k + 4, k + 5, k + 6, k + 7 }; return s; }
EXP int64_t u8_suma(U8 s) { return (int64_t)s.a * 1000000000 + (int64_t)s.b * 10000 + s.c; }
EXP U8 u8_crear(int64_t a, int64_t b, int64_t c) { U8 s = { (uint8_t)a, (uint16_t)b, (uint32_t)c }; return s; }

/* Más structs que registros: los que sobran van a la pila. */
EXP double muchos_d2(D2 a, D2 b, D2 c, D2 d, D2 e) { return d2_suma(a) + d2_suma(b) * 2 + d2_suma(c) * 3 + d2_suma(d) * 4 + d2_suma(e) * 5; }
EXP int64_t muchos_s12(S12 a, S12 b, S12 c, S12 d, S12 e) { return s12_suma(a) + s12_suma(b) * 2 + s12_suma(c) * 3 + s12_suma(d) * 4 + s12_suma(e) * 5; }
EXP double mezcla(int32_t i, M16 m, float f, D1 d, int64_t j, F2 g, S3 s) {
    return i + m16_suma(m) * 2 + f * 3 + d.x * 4 + j * 5 + f2_suma(g) * 6 + s3_suma(s) * 7;
}

/* float de 32 bits */
EXP float f_mul(float a, float b) { return a * b; }
EXP double f_a_d(float x) { return x; }
EXP float d_a_f(double x) { return (float)x; }
EXP float f_muchos(float a, float b, float c, float d, float e, float f, float g, float h, float i, float j) {
    return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10;
}

/* variádicas */
EXP double suma_var_d(int n, ...) {
    va_list ap; va_start(ap, n);
    double s = 0; for (int k = 0; k < n; k++) s += va_arg(ap, double) * (k + 1);
    va_end(ap); return s;
}
EXP int64_t suma_var_i(int n, ...) {
    va_list ap; va_start(ap, n);
    int64_t s = 0; for (int k = 0; k < n; k++) s += va_arg(ap, int64_t) * (k + 1);
    va_end(ap); return s;
}
EXP double suma_var_mixta(int n, ...) {
    va_list ap; va_start(ap, n);
    double s = 0;
    for (int k = 0; k < n; k++) { int64_t i = va_arg(ap, int64_t); double d = va_arg(ap, double); s += (i + d) * (k + 1); }
    va_end(ap); return s;
}

/* structs anidados y con arreglos, por valor (6.25) */
typedef struct { D2 a, b; } Seg;                          /* 32 bytes: 4 double */
typedef struct { D2 centro; float radio; } Circ;          /* 24 bytes */
typedef struct { int16_t a; int8_t b; } Par;
typedef struct { int32_t id; Par par; int64_t n; } Mix;   /* 16 bytes, enteros */
typedef struct { double v[2]; } V2;                       /* 16 bytes: 2 double */
typedef struct { int32_t v[3]; uint8_t t[4]; } Arr;       /* 16 bytes, enteros */
typedef struct { float m[4]; } M4;                        /* 4 float */
typedef struct { D2 p[3]; int32_t n; } Poli;              /* 56 bytes: memoria */
typedef struct { float f; Par par; } FP;                  /* 8 bytes: float + enteros */
typedef struct { Mix m[2]; V2 v; } Todo;                  /* 48 bytes: arreglo de structs anidados */

EXP double seg_largo2(Seg s) { double dx = s.b.x - s.a.x, dy = s.b.y - s.a.y; return dx * dx + dy * dy; }
EXP Seg seg_mover(Seg s, double d) { s.a.x += d; s.a.y += d; s.b.x += d; s.b.y += d; return s; }
EXP Circ circ_escalar(Circ c, float k) { c.centro.x *= k; c.centro.y *= k; c.radio *= k; return c; }
EXP int64_t mix_suma(Mix m) { return m.id + m.par.a * 10 + m.par.b * 100 + m.n * 1000; }
EXP Mix mix_crear(int32_t id) { Mix m = { id, { (int16_t)(id + 1), (int8_t)(id + 2) }, (int64_t)id * 1000000007LL }; return m; }
EXP double v2_punto(V2 a, V2 b) { return a.v[0] * b.v[0] + a.v[1] * b.v[1]; }
EXP V2 v2_girar(V2 a) { V2 r = { { -a.v[1], a.v[0] } }; return r; }
EXP int64_t arr_suma(Arr a) { return a.v[0] + a.v[1] * 2 + a.v[2] * 3 + a.t[0] * 10 + a.t[1] * 20 + a.t[2] * 30 + a.t[3] * 40; }
EXP Arr arr_inv(Arr a) { Arr r = { { a.v[2], a.v[1], a.v[0] }, { a.t[3], a.t[2], a.t[1], a.t[0] } }; return r; }
EXP float m4_suma(M4 m) { return m.m[0] + m.m[1] * 2 + m.m[2] * 3 + m.m[3] * 4; }
EXP M4 m4_doble(M4 m) { for (int k = 0; k < 4; k++) m.m[k] *= 2; return m; }
EXP double poli_suma(Poli p) { double s = p.n; for (int k = 0; k < 3; k++) s += p.p[k].x * (k + 1) + p.p[k].y * (k + 4); return s; }
EXP Poli poli_mover(Poli p, double d) { for (int k = 0; k < 3; k++) { p.p[k].x += d; p.p[k].y -= d; } p.n++; return p; }
EXP int64_t fp_suma(FP x, int32_t extra) { return (int64_t)(x.f * 2) + x.par.a + x.par.b + extra; }
EXP double todo_suma(int32_t antes, Todo t, double despues) {
    return antes + mix_suma(t.m[0]) + 2 * mix_suma(t.m[1]) + t.v.v[0] + t.v.v[1] * 3 + despues;
}
EXP Todo todo_crear(int32_t id) { Todo t = { { mix_crear(id), mix_crear(id + 10) }, { { id + 0.5, id + 0.25 } } }; return t; }

/* callbacks: C llama a una función de C-Forge (c_callback) */
typedef int64_t (*cb4)(int64_t, int64_t, int64_t, int64_t);
EXP int64_t aplicar4(cb4 f, int64_t a, int64_t b, int64_t c, int64_t d) { return f(a, b, c, d) + 1; }

/* Un fallo de memoria dentro de C: el programa de C-Forge tiene que decir
 * desde qué línea se llamó (tests/ffi/fallo.cfv). */
EXP int64_t leer_puntero(const int64_t *p) { return *p; }
