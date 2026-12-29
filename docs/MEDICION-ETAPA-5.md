# Etapa 5 del revisor: números para decidir

*English summary at the end.*

**Fecha:** 29 de diciembre de 2026 · **Compilador:** rama `v630-recolector`,
commit `c09f01b` · **Estado:** medición; ninguna regla está puesta todavía.

Regla que se mide: **lo que no se sabe es Dueño**. Hoy, cuando el revisor no
sabe si un valor se copia (número, texto) o tiene dueño (lista, mapa, objeto),
lo deja «sin decidir». Con la regla lo trata como dueño y puede dar error.

## 1. Firmas deducidas del cuerpo

| | Ejemplos | Stdlib |
|---|---|---|
| Archivos medidos | 24 de 30 | 475 de 486 |
| Funciones | 73 | 11.549 |
| Completas: ya lo estaban | 35 | 292 (2,5 %) |
| Completas: escritas solas | 14 | 733 (6,3 %) |
| A medias: se escribió algún tipo | 6 | 3.962 (34,3 %) |
| Sin deducir nada, con algún tipo ya declarado | 0 | 1.853 (16,0 %) |
| Sin deducir nada y sin ningún tipo | 18 | 4.709 (40,8 %) |
| Parámetros sin tipo que se dedujeron | 9 de 36 | 2.624 de 22.903 (11,5 %) |
| Retornos sin tipo que se dedujeron | 12 de 38 | 3.309 de 8.610 (38,4 %) |
| Retornos de funciones que no entregan nada | 15 | 1.145 |

Los archivos que faltan son los que la herramienta no logró emparejar con sus
funciones: 11 módulos y 6 ejemplos (4 de ellos no compilan, punto 4).

**Firmas mal deducidas.** Dos comprobaciones sobre los 5.933 tipos escritos en
la stdlib:

- **Muestra al azar de 60, leída a mano** con las funciones de las que depende
  cada una: **1 mal** (`_ll_valor_escalar` de `llamada`: el parámetro `v`
  recibe números, booleanos o textos y quedó como `numero`).
- **353 pruebas** (`tests/bibliotecas` y `tests/cfv`) con las firmas puestas:
  48 dan otro resultado, por **27 lugares distintos**; 37 pasaban y dejan de
  pasar. Cada prueba muestra solo su primer error, así que 27 es un mínimo.
  Fuera del CI, 51 de las 353 ya fallaban antes de poner las firmas; esas
  comprueban menos.

## 2. Errores antes y después, por código

Errores nuevos que da la regla, en el código propio de cada archivo.

**Stdlib (486 módulos)**

| Código | Sin firmas | Con las firmas deducidas | Cambio |
|---|---|---|---|
| E0043 | 4.745 | 4.538 | −207 |
| E0038 | 904 | 905 | +1 |
| E0037 | 680 | 680 | 0 |
| E0036 | 577 | 577 | 0 |
| E0026 | 346 | 355 | +9 |
| E0041 | 29 | 31 | +2 |
| E0045 | 3 | 3 | 0 |
| **Total** | **7.284** | **7.089** | **−195** |

Se van 210 errores y aparecen 15.

**Ejemplos (26 archivos que compilan)**

| Código | Sin firmas | Con las firmas deducidas |
|---|---|---|
| E0043 | 23 | 23 |
| E0036 | 3 | 3 |
| E0037 | 1 | 1 |
| E0038 | 1 | 1 |
| **Total** | **28** | **28** |

Sin la regla, el análisis nuevo da 529 errores en la stdlib y 4 en los
ejemplos; esos no están en estas tablas.

## 3. Los 486 módulos de la stdlib

«Lista vieja» y «lista nueva» son las de `tests/propiedad/`. Entre paréntesis,
los módulos con algún error. Un módulo cuenta como usado si se importa directa
o indirectamente. Los grupos de la primera parte se superponen.

| Quién los usa | Módulos | Lista vieja | Lista nueva | Regla, sin firmas | Regla, con firmas |
|---|---|---|---|---|---|
| Compilador y runtime | 0 | 0 | 0 | 0 | 0 |
| Herramientas | 11 | 20 (3) | 1 (1) | 57 (6) | 57 (6) |
| `ejemplos/` | 26 | 48 (9) | 9 (7) | 213 (21) | 204 (21) |
| Sitio c-forge.org | 4 | 0 | 0 | 12 (2) | 12 (2) |
| Benchmarks | 1 | 0 | 0 | 1 (1) | 1 (1) |
| Proyectos propios | 9 | 13 (5) | 4 (2) | 191 (7) | 185 (7) |
| **Usados por algo de lo anterior** | **39** | **68 (15)** | **13 (9)** | **437 (30)** | **426 (30)** |
| **Solo los usan las pruebas** | **444** | **1.937 (144)** | **281 (82)** | **6.687 (344)** | **6.503 (344)** |
| **No los usa nada** | **3** | **11 (2)** | **6 (1)** | **160 (3)** | **160 (3)** |
| **Total** | **486** | **2.016 (161)** | **300 (92)** | **7.284 (377)** | **7.089 (377)** |

- **Los 39 usados:** algoritmos, aprende, archivador, auditoria, auth, base64,
  certifica, clave, colecciones, concurrencia, crypto, csv, curva, desarma,
  documento, dotnet, fecha, federa, fuente, graficos, imagen, io, java, json,
  juego, lista, mapa, matematica, metricas, ml, modelo, navegador, numero,
  postgres, red, sdl, sistema, tls, web.
- **Los 3 que no usa nada:** bindgen, puente, revisar.
- Ninguno de los 39 importa a los otros 447. A 235 de esos 447 no los importa
  ningún otro módulo.
- **Límites de esta tabla:** «proyectos propios» son copias locales de Atalaya
  e informes del 7 de diciembre, no los repositorios actuales. La Fragua de
  c-forge.dev lleva una copia de toda la stdlib y no se contó como uso. De los
  usuarios de fuera no hay datos.

## 4. Los 4 ejemplos que no compilan

Ninguno compila tampoco en la 6.29.2 y ninguna prueba los compila. No tiene que
ver con la propiedad.

| Ejemplo | Causa |
|---|---|
| `banco/sistema_bancario` | Escribe `constructor(...)` dentro de la clase, una forma que el lenguaje no acepta (la primera, en la línea 23) |
| `cli/cforgecli` | Importa `texto`, un módulo que no existe |
| `microservicio/arquitectura` | Importa `microservicio`, `cola_mensajes`, `log` y `validar`, que no existen |
| `ml/clasificador` | Importa `tensor`, `red_neuronal` y `datos`, que no existen |

El compilador se detiene en la primera causa: puede haber más detrás.

## 5. Qué se ganaría con los tipos de los elementos

### Cuántos errores dependen de eso

Se midió con un experimento: la misma regla, pero suponiendo que todo elemento
desconocido de una lista o un mapa es un número o un texto. Es el **mejor caso
posible**, no lo que se ganaría de verdad.

| | Ejemplos | Stdlib | Los 39 usados |
|---|---|---|---|
| Errores nuevos con la regla | 28 | 7.284 | 437 |
| Dependen de lo que guardan listas y mapas | 22 | 6.678 (92 %) | 401 |
| No dependen de eso | 6 | 606 | 36 |

Por código, en la stdlib: E0043 4.519, E0038 899, E0037 644, E0036 566,
E0026 49 y E0041 1.

- **Mapas usados como registro:** 3.469 de los 6.678 están en una línea que lee
  o escribe `x["clave"]` con la clave fija. Otros 1.436 están en una línea con
  `x[i]` o una clave variable.
- **Mezcla de valores:** hay 3.941 mapas literales con claves fijas. En 332 se
  ve la mezcla (listas, mapas o funciones junto a números o textos). En 2.383
  hay valores que salen de una variable o una llamada y no se sabe. Para un
  registro con mezcla, `mapa<K, V>` no alcanza: hace falta el tipo de cada
  clave.

**Cuántos se irían de verdad.** De una muestra al azar de 40, juzgada por la
línea y los nombres:

| | De 40 |
|---|---|
| El elemento es un número o un texto: el error se iría | 23 |
| El elemento es una lista, un mapa o un objeto: el error es real | 13 |
| No se puede saber leyendo la línea | 4 |

Eso apunta a unos 3.800 de los 6.678, con un margen amplio (entre 2.800 y
4.800). **Aun con los tipos perfectos quedarían unos 3.500 errores en la
stdlib** para arreglar en el código.

### Cuánto trabajo es

- **Solo medirlo:** ampliar el prototipo de la deducción para que siga el tipo
  de los elementos y repetir estas tablas. La vuelta anterior, de los tipos
  simples, llevó poco más de una hora, buena parte de máquina.
- **Ponerlo en el lenguaje:** `lista<T>` y `mapa<K, V>` se aceptan hoy, pero lo
  que se guarda no se comprueba. Falta esa comprobación al guardar y al llamar,
  y el tipo por clave para los registros, que hoy no existe y es una decisión
  de diseño. Sin medir lo primero no hay base para dar un plazo.

### Alternativas

| | Qué es | A favor | En contra |
|---|---|---|---|
| A | Deducir los elementos desde el cuerpo | No pide nada a quien programa | Con los tipos simples solo se dedujo el 11,5 % de los parámetros; los elementos se ven menos en el cuerpo |
| B | Observar los tipos al correr las pruebas y proponerlos; el revisor confirma | Ya existe para los retornos (`observar_tipos.py`) y ve la forma real de cada registro | Solo sirve para lo que las pruebas ejecutan: hay 3.505 funciones de la stdlib sin observar |
| C | Escribirlos a mano, o pasar los registros a clases | Queda claro y documentado | Es el más caro en la stdlib completa |
| D | Achicar la primera 6.30 a los módulos usados y pasar el resto a paquetes | De 7.284 errores quedan 437 | Quien use uno de los otros 447 módulos no puede pasar a la 6.30 hasta que salga su paquete |
| E | Tratar aparte la suma: `a + b` con los dos desconocidos | Hay 613 E0043 en líneas que suman ese mismo nombre; varios de los vistos son sumas de números | Pide una regla nueva para `+`; no se midió cuántos se irían |

**Recomendación:** D y B juntas. Decidir primero el alcance y observar los
tipos solo en esos 39 módulos: son 437 errores en vez de 7.284 y el resultado
dice, con poco costo, si B sirve para el resto. A sola no convence.

## Cómo se repite

Los scripts están en `herramientas/propiedad/etapa5/`:

```sh
export CFORGE_DIR=$PWD
STD=1 python3 herramientas/propiedad/etapa5/firmas.py 'stdlib/*.cfv' /tmp/firmas
python3 herramientas/propiedad/etapa5/errores.py $PWD 'stdlib/*.cfv' std /tmp/antes.json
python3 herramientas/propiedad/etapa5/errores.py /tmp/firmas 'stdlib/*.cfv' std /tmp/despues.json
```

El experimento del punto 5 necesita además `experimento-elementos.patch`, que
**no está aplicado** en la rama, y `MODO=elem`.

## English summary

Numbers to decide stage 5 of the borrow checker, measured on December 29, 2026
at commit `c09f01b`. The rule under test is "what is unknown is an owner"; it
is not enabled.

- **Signatures inferred from the body (stdlib, 11,549 functions):** 292 were
  already complete, 733 were completed automatically, 3,962 were partly
  written, and 6,562 got nothing new. In a random sample of 60 inferred types
  read by hand, 1 was wrong; running 353 tests with them exposed at least 27
  wrong places out of 5,933.
- **New errors:** 7,284 in the stdlib without the signatures and 7,089 with
  them; 28 and 28 in `ejemplos/`.
- **Modules:** 39 of 486 are used by the tools, examples, site, benchmarks or
  our projects (437 errors); 444 only by tests (6,687); 3 by nothing (160).
- **Element types:** 6,678 of the 7,284 errors depend on what lists and maps
  hold. That is an upper bound: a sample of 40 suggests about 3,800 would
  really go away.
- **Recommendation:** decide the scope of the first 6.30 and observe the types
  at run time only in those 39 modules.
