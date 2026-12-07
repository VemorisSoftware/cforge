// 16 hilos del sistema × N llamadas a una biblioteca C-Forge, a la vez.
// Cada hilo comprueba cada resultado y el error de su propia llamada.
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "hilos.h"

static long N = 100000;
static int HILOS = 16;

// Callback de C que vuelve a entrar a la biblioteca (llamada anidada; con
// -DSIN_ANIDADAS se omite, para medir versiones con cerrojo global, donde
// una llamada anidada se queda esperando su propio cerrojo).
static int64_t de_c(int64_t n) {
    char t[32];
    snprintf(t, sizeof t, "x#%lld", (long long)n);
    return strcmp(eco("x", n), t) == 0 ? largo(t) : -1000;
}

static void *trabajar(void *arg) {
    long id = (long)(intptr_t)arg, malos = 0;
    char esperado[64], nombre[32];
    snprintf(nombre, sizeof nombre, "hilo%ld", id);
    for (long i = 0; i < N; i++) {
        const char *r = eco(nombre, i);
        snprintf(esperado, sizeof esperado, "%s#%ld", nombre, i);
        if (strcmp(r, esperado) != 0) malos++;
        if (i % 16 == 0 && suma_lista(20) != 190) malos++;
        int64_t v = revisar(i);
        const char *e = hilos_error();
        if (i % 7 == 0) {
            snprintf(esperado, sizeof esperado, "múltiplo de 7: %ld", i);
            if (v != 0 || strcmp(e, esperado) != 0) malos++;
        } else if (v != 2 * i || e[0] != 0) malos++;
        if (largo(esperado) != (int64_t)strlen(esperado)) malos++;
#ifndef SIN_ANIDADAS
        if (i % 1000 == 0) {
            char t[32];
            snprintf(t, sizeof t, "x#%ld", i);
            if (de_vuelta((int64_t)(intptr_t)de_c, i) != (int64_t)strlen(t) + 1) malos++;
        }
#endif
    }
    return (void *)(intptr_t)malos;
}

int main(int argc, char **argv) {
    if (argc > 1) HILOS = atoi(argv[1]);
    if (argc > 2) N = atol(argv[2]);
    pthread_t t[64];
    struct timespec a, b;
    clock_gettime(CLOCK_MONOTONIC, &a);
    for (long i = 0; i < HILOS; i++) pthread_create(&t[i], NULL, trabajar, (void *)(intptr_t)i);
    long malos = 0;
    for (int i = 0; i < HILOS; i++) { void *r; pthread_join(t[i], &r); malos += (long)(intptr_t)r; }
    clock_gettime(CLOCK_MONOTONIC, &b);
    double s = (b.tv_sec - a.tv_sec) + (b.tv_nsec - a.tv_nsec) / 1e9;
#ifdef SIN_ANIDADAS
    long llamadas = (long)HILOS * (N * 4 + (N + 15) / 16);
#else
    long llamadas = (long)HILOS * (N * 4 + (N + 15) / 16 + 3 * ((N + 999) / 1000));
#endif
    printf("%d hilos × %ld iteraciones: %ld llamadas en %.2f s (%.0f llamadas/s), %lld recolecciones, %ld errores\n", HILOS, N, llamadas, s, llamadas / s, (long long)recolecciones(), malos);
    return malos != 0;
}
