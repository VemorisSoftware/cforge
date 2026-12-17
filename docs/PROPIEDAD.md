# Propiedad y préstamos en C-Forge 7.0 (diseño)

(English: [PROPIEDAD.en.md](PROPIEDAD.en.md).)

**Estado: borrador para aprobar.** No se escribe código hasta que Vemoris lo
apruebe. Aprobado el 17 de diciembre de 2026: la pregunta 1 (parámetros
prestados para leer por defecto); las otras cuatro, pendientes. La 7.0 sale
el 16 de junio de 2027; antes, la propiedad se publica como vista previa
opcional, sin cambiar el modo por defecto. Decisión del 16 de diciembre de 2026: la 7.0 adopta propiedad y
préstamos obligatorios y elimina el recolector de basura (ver
[`HOJA-DE-RUTA.md`](HOJA-DE-RUTA.md)).

**Objetivo:**

- Memoria segura **sin recolector**: sin pausas, con liberación
  determinista y sin RAM reservada de más, para que C-Forge sirva en
  kernels, microcontroladores y tiempo real.
- Sin perder lo que hace a C-Forge fácil: código sin anotaciones en los
  casos comunes y errores que enseñan, en español e inglés.

## 1. Las tres reglas

1. **Cada valor tiene un solo dueño:** la variable, el campo, el elemento
   de la lista o el parámetro que lo guarda.
2. **Cuando el dueño termina** (sale de su bloque, se reasigna o se
   destruye el objeto que lo contiene), el valor se libera en ese momento:
   se llama a su `destruir()` si lo tiene, y la memoria vuelve al
   asignador.
3. **Prestar no es entregar:** mientras hay un préstamo `&mut`, nadie más
   lee ni escribe el valor; mientras hay préstamos `&`, nadie lo modifica.
   El préstamo termina en su último uso, no al final del bloque (como el
   «NLL» de Rust).

## 2. Mover y copiar

| Tipo | `sea b = a` | Después, `a`… |
|---|---|---|
| `entero`, `numero`, `booleano`, `nulo`, `i8`…`u64`, `f32`/`f64`, enums sin datos | **copia** (son baratos) | sigue usable |
| `texto`, `lista`, `mapa`, `bytes`, objetos, closures, tareas | **mueve** | ya no se puede usar (error E0026, que ya existe) |

```cfv
sea a = [1, 2, 3]
sea b = a            // la lista pasa a b
mostrar(a)           // error: «a» ya no tiene su valor: se movió a «b» en la línea 2
                     //   arreglo: sea b = copiar(a)   o   mostrar(b)
```

- `copiar(x)` hace una copia profunda explícita (como `.clone()` en
  Rust). El costo se ve en el código.
- Los textos literales (`"hola"`) viven en el ejecutable: usarlos no mueve
  nada.
- `mover(x)`, que existe desde la 6.24, se queda como forma explícita.

## 3. Préstamos: `&` y `&mut`

```cfv
funcion total(l: &lista): entero {        // préstamo para leer
    sea s = 0
    para x en l { s = s + x }
    retornar s
}
funcion duplicar(l: &mut lista) {          // préstamo para modificar
    para i en rango(0, longitud(l)) { l[i] = l[i] * 2 }
}
sea datos = [1, 2, 3]
mostrar(total(&datos))       // 6, datos sigue siendo de quien era
duplicar(&mut datos)
mostrar(datos)               // [2, 4, 6]
```

**Parámetros sin anotación:** la mayoría del código C-Forge no anota tipos.
Para no exigir `&` en todas partes:

- **Un parámetro sin `&`, `&mut` ni `mover` se toma prestado para leer**
  (`&`). Es el caso común: la llamada `f(x)` no mueve `x`.
- Si la función **modifica** el parámetro, el compilador pide marcarlo:
  `funcion f(&mut l)` en la definición y `f(&mut datos)` en la llamada. La
  marca en la llamada se exige para que se vea quién puede cambiar tus
  datos.
- Si la función **guarda** el parámetro (en un campo, una lista o una
  tarea), tiene que tomarlo como dueño: `funcion f(mover x)`, y la llamada
  es `f(mover datos)`.

El compilador deduce cuál de los tres hace falta y, si falta la marca, el
error trae el arreglo exacto (acción rápida del LSP).

**Lo que no se puede (como en Rust):**

```cfv
sea l = [1, 2, 3]
sea p = &l[0]          // préstamo de un elemento
l.agregar(4)           // error: «l» está prestada (línea 2) y agregar puede moverla en memoria
mostrar(p)
```

## 4. Lifetimes: deducidos, sin anotaciones

En la 7.0 **no hay sintaxis de lifetimes**. El compilador deduce cuánto
dura cada préstamo con tres reglas:

1. **Un préstamo no sobrevive a su dueño.** Retornar `&x` de una variable
   local es un error, y el arreglo propuesto es retornar el valor.
2. **Retornar un préstamo** solo se puede si viene de un parámetro
   prestado. Si hay un solo parámetro prestado, el resultado depende de él;
   en un método, depende de `esto`. Son las mismas reglas de elisión de
   Rust, sin escribirlas.
3. **Los préstamos no se guardan:** un campo de una clase, un elemento de
   una lista o una captura de una tarea no pueden guardar un `&`. Se guarda
   el valor (dueño) o un `compartido`.

**Costo honesto:** Rust permite guardar referencias en estructuras con
`'a`; C-Forge 7.0 no. Los casos que lo necesitan (vistas de un buffer,
parsers que no copian) se escriben con índices o con `compartido`. Si
hiciera falta, una 7.x puede agregar lifetimes explícitos sin romper nada.

## 5. `compartido`: grafos, árboles y más de un dueño

```cfv
clase Nodo {
    sea valor = 0
    sea hijos = []              // lista de compartido(Nodo)
    sea padre = nulo            // debil(Nodo): no mantiene vivo al padre
}
sea raiz = compartido(Nodo())
sea hoja = compartido(Nodo())
hoja.padre = debil(raiz)
raiz.hijos.agregar(hoja)        // hoja tiene ahora dos dueños: la variable y la lista
```

- `compartido(x)` es conteo de referencias: el valor se libera cuando se
  va el último dueño. Copiar un `compartido` suma 1 al contador (no copia
  el valor).
- **Por defecto es solo lectura.** Para modificar en un solo hilo:
  `compartido(celda(x))`, que revisa al ejecutar que no haya dos `&mut` a
  la vez (como `Rc<RefCell<T>>`). Para varios hilos: `compartido(protegido(x))`.
- `debil(c)` no mantiene vivo el valor y sirve para romper ciclos (padre ↔
  hijo).
  - Un ciclo hecho solo de `compartido` **no se libera**, igual que en
    Rust.
  - `cforge revisar` avisa de los ciclos que puede ver, y las pruebas de
    Fuzz Lab miden las fugas con el contador de asignaciones.
- **Atómico o no, lo decide el compilador:** si un `compartido` nunca
  cruza a otro hilo, el contador es normal (rápido); si cruza, es atómico.
  En Rust hay que elegir entre `Rc` y `Arc` a mano.

## 6. Hilos, closures, `congelar`, `protegido` y canales

| Hoy (6.x) | 7.0 |
|---|---|
| A otro hilo solo cruzan datos congelados, copias o `protegido(…)`, revisado al compilar (E0027, E0028) | Igual, pero ahora también por tipos: lo que cruza tiene que ser **dueño movido**, `congelado`, `protegido` o un `compartido` atómico |
| Una closure captura las variables de afuera | Captura por **préstamo** por defecto; `mover funcion() { … }` captura por movimiento |
| `tarea(funcion() { … })` | `tarea(mover funcion() { … })`: una tarea puede vivir más que el bloque, así que se lleva lo que usa |
| — | `ambito(funcion(a) { a.tarea(…) })`: tareas con préstamos que terminan antes de salir del ámbito (como `thread::scope` de Rust). Es la base de la concurrencia estructurada del bloque 3 |
| `congelar(x)` hace un valor de solo lectura | `congelar(x)` **consume** `x` y da un valor inmutable que se comparte sin costo entre hilos (como un `Arc<T>` inmutable) |
| `protegido(x)` + `con_bloqueo(p, f)` | Igual: `protegido` es dueño de `x`; dentro de `con_bloqueo` la función recibe `&mut` |
| Un canal envía una copia | Un canal **mueve** el valor: quien envía ya no lo tiene y no hay copia |
| Puntero de C entre hilos: `c_compartido(p)` | Igual, dentro de `inseguro`, y la marca queda en el tipo |

Las marcas internas que deciden qué puede cruzar a otro hilo (el
equivalente a `Send` y `Sync`) **no se escriben**: el compilador las deduce
de la clase, y el error dice qué campo lo impide.

## 7. Clases, listas, mapas y `destruir`

- Los campos son dueños de sus valores.
- Los métodos reciben `esto` prestado para leer (`&esto`). Un método que
  modifica se declara `mut funcion agregar(x)`, y uno que consume el objeto,
  `mover funcion cerrar()`.
- `l[i]` presta el elemento:
  - `sea x = l[i]` copia si es un escalar.
  - Si no lo es, da error y propone `&l[i]`, `copiar(l[i])` o
    `l.quitar(i)`.
- `para x en l` presta cada elemento; `para x en mover l` los consume.
- `destruir()` se llama una sola vez y en orden inverso al de creación.
  `finalmente` sigue igual.

## 8. Sin recolector: qué pasa con la memoria

- **Cada valor con dueño vive en un bloque del asignador** (por defecto,
  uno propio de C-Forge con clases de tamaño, sin pausas) y se libera
  cuando termina su dueño.
- **Arenas:** `arena(funcion(a) { … })` asigna todo lo del bloque en una
  zona que se suelta de una vez. Sirve para servidores (una arena por
  petición) y para compiladores.
- **Asignadores propios:** la interfaz `Asignador` (`reservar`, `soltar`,
  `cambiar_tamano`) se pasa a `lista_nueva(asig)`, `mapa_nuevo(asig)`, etc.
- **En `--target freestanding` no hay asignador por defecto:** sin uno, solo
  se pueden usar valores fijos (pila y estáticos), y el compilador lo
  revisa. Así funciona en 2 KB de RAM.
- `memoria_estadisticas()` cuenta asignaciones y bytes vivos, para medir
  las fugas en las pruebas.

## 9. Código dinámico

C-Forge permite no escribir tipos. La propiedad funciona por variable, no
por tipo, así que sigue andando:

- Si el compilador sabe que el valor es escalar (literal, aritmética,
  `longitud(…)`), lo copia.
- Si no lo sabe (por ejemplo, lo que devuelve `json_parsear`), lo trata
  como un valor que se **mueve**.
- **Costo honesto:** en código muy dinámico hacen falta más `&` o
  `copiar()` que en código con tipos. `cforge migrar` los agrega solo.

## 10. Errores que enseñan

Cada regla tiene su código en `cforge explicar`, su ejemplo y su arreglo
automático en el LSP. Los códigos nuevos van a continuación de los de hoy:

| Código | Error | Arreglo automático |
|---|---|---|
| E0026 | uso después de mover (ya existe) | `copiar(x)`, o usar el nuevo dueño |
| E0036 | préstamo `&mut` mientras hay otro préstamo | terminar el primero antes, o copiar |
| E0037 | modificar algo prestado solo para leer | cambiar el parámetro a `&mut` (y la llamada) |
| E0038 | un préstamo sobrevive a su dueño | retornar el valor en vez del préstamo |
| E0039 | guardar un préstamo en un campo, una lista o una tarea | `mover`, o `compartido(…)` |
| E0040 | un valor que no puede cruzar de hilo | `mover`, `congelar`, `protegido` o un `compartido` atómico |
| E0041 | un valor movido dentro de un bucle | `copiar`, o sacarlo del bucle |
| E0042 | usar algo que no es fijo sin un asignador (freestanding) | pasar un asignador o usar un tipo fijo |

Mensaje de ejemplo:

```text
[C-Forge] app.cfv:4:11: «datos» está prestada para leer en la línea 3 y aquí se modifica
    3 | sea primero = &datos[0]
    4 | datos.agregar(5)
      |       ^^^^^^^ agregar puede mover la lista en memoria; «primero» quedaría apuntando a nada
      = arreglo: usa «primero» antes de agregar, o guarda una copia: sea primero = copiar(datos[0])
      = más información: cforge explicar E0036
```

## 11. `cforge migrar` (de la 6.x a la 7.0)

1. **Agrega las marcas que faltan**, sin tocar el comportamiento:
   - `&mut` en parámetros y llamadas que modifican.
   - `mover` donde se guarda un valor.
   - `mover funcion` en las tareas.
2. **Donde hay un uso después de mover,** agrega `copiar(…)` con un
   comentario `// migrar: copia agregada; revisa si se puede evitar`.
3. **Las estructuras con ciclos** (un hijo que apunta al padre) pasan a
   `compartido` + `debil`, con un comentario.
4. **Prueba:** compila y corre el programa en la 6.29 y en la 7.0 y compara
   la salida. Si cambia, no escribe nada y explica por qué.

En la 6.28 y la 6.29, `cforge migrar --revisar` solo avisa, sin cambiar
archivos.

Diseño detallado: [`MIGRAR-DISENO.md`](MIGRAR-DISENO.md). Pruebas del
revisor: [`tests/propiedad`](../tests/propiedad). Inventario de la stdlib:
[`PROPIEDAD-STDLIB.md`](PROPIEDAD-STDLIB.md).

## 12. Comparación honesta con Rust

| | Rust | C-Forge 7.0 |
|---|---|---|
| Un dueño, mover, liberar al final del bloque | Sí | Sí |
| `&` / `&mut`, nunca las dos a la vez | Sí | Sí |
| El préstamo termina en su último uso (NLL) | Sí | Sí |
| Marcas en la llamada | `&x` y `&mut x` siempre | Solo `&mut x` y `mover x`; leer no se marca |
| Lifetimes explícitos (`'a`) | Sí | No en la 7.0 (se deducen) |
| Referencias guardadas en estructuras | Sí, con `'a` | No: se guarda el dueño o un `compartido` |
| Conteo de referencias | `Rc` o `Arc`, a mano | `compartido`; atómico solo si cruza de hilo |
| Mutabilidad interior | `RefCell`, `Mutex` | `celda`, `protegido` |
| `Send` / `Sync` | Traits que se pueden implementar a mano | Se deducen; no se escriben |
| Hilos con préstamos | `thread::scope` | `ambito` |
| Código sin tipos | No existe | Sí; se mueve por defecto si el tipo no se sabe |
| Mensajes | Inglés | Español e inglés, con arreglo automático |
| `unsafe` | Sí | `inseguro` |
| Madurez | Más de 10 años, Polonius en camino | Nuevo: hay que probarlo con Fuzz Lab y con código real |

**En resumen:**

- C-Forge 7.0 es **más simple de escribir** que Rust: menos marcas, sin
  lifetimes y con tipos opcionales.
- **Es menos expresivo:** no se pueden guardar referencias en estructuras.
- **Es nuevo:** su revisión de préstamos todavía no tiene los años de uso
  de la de Rust.

## 13. Cómo se mide que funciona (antes de la 7.0)

- **Pausas:** 0 en `benchmarks/10_pausas_recolector.cfv` reescrito.
- **Seguridad:**
  - Fuzz Lab no encuentra usos después de liberar, dobles liberaciones ni
    fugas en programas que no tienen ciclos de `compartido`.
  - Esto se revisa con AddressSanitizer sobre el runtime, en el CI.
- **Memoria:** «hola» en freestanding con 2 KB de RAM; RSS de «hola» en
  Linux igual o menor que hoy (2,0 MiB).
- **Rendimiento:** ninguna prueba de la tabla de la web más lenta que en la
  6.29.
- **Migración:** `cforge migrar` convierte `tests/`, `ejemplos/`, `site/`,
  Atalaya, VSR y la plataforma de informes, y cada programa da la misma
  salida.

## 14. Preguntas para aprobar

1. **Parámetros sin anotación:** que se tomen prestados para leer por
   defecto (propuesta), o exigir `&` como Rust. **Aprobada (17 de diciembre
   de 2026): prestados para leer por defecto.**
2. **La marca en la llamada:** exigir `&mut x` y `mover x` en la llamada
   (propuesta), o solo en la definición.
3. **Lifetimes:** sin sintaxis en la 7.0 y sin referencias guardadas en
   estructuras (propuesta), o con sintaxis desde el principio.
4. **`compartido`:** que el compilador decida si es atómico (propuesta), o
   dos nombres como en Rust.
5. **Textos:** que se muevan como en Rust (propuesta), o que sean
   inmutables y se copien sin costo (más simple, pero con un contador
   oculto).
