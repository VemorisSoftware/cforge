#include <cstdio>
#include <memory>
struct Nodo { std::unique_ptr<Nodo> i, d; };
std::unique_ptr<Nodo> crear(int d) { auto n = std::make_unique<Nodo>(); if (d > 0) { n->i = crear(d - 1); n->d = crear(d - 1); } return n; }
long contar(const Nodo* t) { if (!t->i) return 1; return 1 + contar(t->i.get()) + contar(t->d.get()); }
int main() {
    int maximo = 18; auto largo = crear(maximo); long total = 0;
    for (int d = 4; d <= maximo; d += 2) { long veces = (1L << (maximo - d + 4)) / 16; for (long i = 0; i < veces; i++) total += contar(crear(d).get()); }
    printf("%ld\n", total + contar(largo.get()));
}
