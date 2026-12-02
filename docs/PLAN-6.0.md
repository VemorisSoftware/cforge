# Plan hacia C-Forge 6.0

Estado tras la 6.0.5 beta (1 de diciembre de 2026) y lo que falta para la
6.0 estable. Cada punto sale como su propia beta, con `make release-check` y
el CI completos.

## Decisión: los decimales siguen siendo decimales

Hoy un resultado decimal sin parte fraccionaria (`1.5 * 2`) se convierte en
el entero `3`. Por eso el modo turbo revisa cada cuenta con decimales
(`tbf_vigilar`): si un valor pasa de 2^52, la forma dinámica habría hecho la
cuenta exacta con enteros. En nbody esas revisiones son ~40 % de las
instrucciones.

Desde la 6.0 (decisión del 1 de diciembre): un valor decimal queda decimal
(IEEE 754, como Python, Rust, C++ y Java); los enteros siguen exactos.

- `mostrar(3.0)` sigue mostrando `3`; `3.0 == 3` es verdadero.
- `lista[2.0]`, `rango(4.0)` y similares aceptan decimales enteros.
- El turbo no vigila cuentas donde al menos un operando es decimal; las listas
  que entran al turbo se marcan "todo decimal" al convertirlas.

## Pasos

1. **Turbo para el runtime.** El runtime (memoria, mapas, textos) se compila
   con el generador de pila (~200 instrucciones por reserva). Extender el
   turbo a funciones en modo crudo: `__cargar*`/`__guardar*`, operaciones de
   bits, llamadas entre funciones del runtime y aritmética sin vigilancia.
   Meta: árboles, mapas y textos a la par de C++.
   *6.0.7:* hecho en x86-64 (registros, listas literales e índices literales
   en línea, barrido con `__ctz`). Árboles y textos bajan ~20-40 %, pero
   siguen a 2,5 veces de C++: el resto es el tamaño de los nodos (64 bytes
   por lista de 2) y el recolector.
2. **Decimales IEEE** (decisión de arriba). Meta: nbody, spectral, mandel y
   fannkuch a la par de C++.
   *6.0.8:* hecho (semántica y turbo sin vigilar cuentas decimales). nbody
   baja ~30 % en instrucciones, pero las listas de decimales siguen con una
   caja por elemento: copiarlas al entrar y salir del turbo es ahora lo más
   caro.
3. **`.dll` y `.dylib`** con `#[Exportar]` (la `.so` de Linux x86-64 ya está),
   probadas en los runners de Windows y macOS.
4. **APK de Android**: `.so` ARM64 + actividad nativa mínima + firma.
5. **Turbo en RISC-V.**
6. **Fase 3**: registro de paquetes, documentación en inglés y c-forge.org.
7. **6.0 estable**: `CANAL := estable`. *Publicada como 6.0.0 tras el paso
   2 (2 de diciembre); los pasos 3 a 6 pasan a la 6.1.*

## Benchmarks (6.0.5 beta, ms, Linux x86-64)

| | C-Forge | C++ | Rust |
|---|---|---|---|
| criba | 252 | 358 | 621 |
| ordenar | 177 | 540 | 271 |
| collatz | 433 | 591 | 658 |
| enteros | 889 | 1511 | 931 |
| mandel | — | gana C++ | gana C-Forge |
| spectral | — | gana C++ | gana C-Forge |
| árboles | 899 | 302 | 593 |
| mapas | 1350 | 1212 | 986 |
| textos | 181 | 64 | 53 |
| nbody | 189 | 78 | 134 |
