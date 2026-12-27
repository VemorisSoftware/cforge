# Propiedad y préstamos en C-Forge 7.0 (diseño)

(English: [PROPIEDAD.en.md](PROPIEDAD.en.md).)

**Estado: aprobado el 17 de diciembre de 2026.** Las cinco decisiones de
§14 (1, 2A, 3A, 4A y 5B) y el código E0043, con dos condiciones de Vemoris:
- vistas e iteradores sin copiar, con lifetimes deducidos por dentro (§4.1);
- un constructor de textos mutable, `ConstructorTexto` (§2.1).

La 7.0 no tiene fecha; no sale antes de junio de 2027 por la regla de aviso
de 6 meses (`COMPATIBILIDAD.md`, `HOJA-DE-RUTA.md`). Antes, la propiedad se publica como
vista previa opcional (`--propiedad`), sin cambiar el modo por defecto, y
su código empieza el 18 de diciembre de 2026. Decisión del 16 de diciembre
de 2026: la 7.0 adopta propiedad y préstamos obligatorios y elimina el
recolector de basura (ver [`HOJA-DE-RUTA.md`](HOJA-DE-RUTA.md)).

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
| `texto` | **comparte** (inmutable; ver §2.1) | sigue usable |
| `lista`, `mapa`, `bytes`, objetos, closures, tareas | **mueve** | ya no se puede usar (error E0026, que ya existe) |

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

### 2.1 Textos: inmutables y compartidos (decisión 5B)

- **Asignar comparte.** `sea b = a` con un texto no copia ni mueve: los dos
  siguen usables.
  - Un contador oculto libera el texto cuando se va el último dueño.
  - El contador es atómico solo si el texto cruza de hilo (la misma regla
    de `compartido`, §5).
- **El código de hoy no cambia:** en la 6.x los textos ya son inmutables
  (`t[0] = "z"` es un error y `s + "!"` da un texto nuevo).
- **`s = s + x` no copia** cuando `s` tiene un solo dueño: agrega al final,
  como hoy.
- **`ConstructorTexto`** (en inglés, `TextBuilder`) arma un texto por
  partes, sin copiar en cada paso:

```cfv
sea c = ConstructorTexto()          // o ConstructorTexto(capacidad)
c.agregar("n", 1, ";")              // varios valores; lo que no es texto se convierte
mostrar(c.longitud())               // caracteres hasta ahora
sea t = c.terminar()                // entrega el texto sin copiarlo
```

  - Es dueño de su memoria y se modifica, así que sigue las reglas normales:
    - no cruza de hilo sin `protegido`;
    - `terminar()` lo consume, y usarlo después es E0026.
  - `c.vista()` presta lo armado hasta ahora, sin terminarlo.
  - `agregar` acepta hasta 8 valores por llamada; un `nulo` no agrega nada.
- **Medición:** la prueba «Textos» de la web, contra Rust, antes y después
  (§13). Si después es más lenta que hoy, se para y se avisa a Vemoris antes
  de seguir.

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
  marca en la llamada se exige (decisión 2A) para que se vea quién puede
  cambiar tus datos.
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

> **Reemplazado el 24 de diciembre de 2026.** La decisión 3A (sin sintaxis
> de lifetimes, sin préstamos en clases) se cambia por las **vidas por
> nombre** (`de x, y`) y las firmas obligatorias: ver §18 y
> [`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md). Lo de abajo describe la vista
> previa de la 6.27 a la 6.29.

En la 7.0 **no hay sintaxis de lifetimes**. El compilador deduce cuánto
dura cada préstamo con tres reglas:

1. **Un préstamo no sobrevive a su dueño.** Retornar `&x` de una variable
   local es un error, y el arreglo propuesto es retornar el valor.
2. **Retornar un préstamo** solo se puede si viene de un parámetro
   prestado. Si hay un solo parámetro prestado, el resultado depende de él;
   en un método, depende de `esto`. Son las mismas reglas de elisión de
   Rust, sin escribirlas.
3. **Los préstamos no se guardan donde pueden durar más que su dueño:** un
   campo de una clase o una tarea no pueden guardar un `&` ni una vista. Se
   guarda el valor (`mover` o `copiar`) o un `compartido`.
   - Una **lista o un mapa local** sí puede guardar préstamos, mientras no
     salga de la función. Puede salir solo en el resultado, y solo si los
     préstamos vienen de un parámetro (regla 2).
   - Igual que Rust dentro de una función: allí los lifetimes también se
     deducen y no se escriben.

**Costo honesto:** Rust permite guardar referencias en estructuras con
`'a`; C-Forge 7.0 no (decisión 3A).
- **Un tokenizador o un parser que no copia** sí se puede: usa vistas
  (§4.1) y devuelve sus partes como iterador o en una lista local.
- **Lo que no se puede es una clase que guarde vistas** (como
  `struct Token<'a>`): esa clase guarda índices, una copia o un
  `compartido`.
- **Si hiciera falta,** una 7.x puede agregar lifetimes explícitos sin
  romper nada.

### 4.1 Vistas e iteradores (sin copiar)

Una **vista** es un préstamo de una parte de un texto, una lista o unos
bytes. Por dentro es el original, un inicio y un largo (24 bytes), sin
reservar memoria.

```cfv
sea v = [1, 2, 3, 4, 5]
mostrar(suma(v[1..4]))           // 2, 3 y 4, sin copiar
duplicar(&mut v[0..2])           // vista para modificar
sea t = "año nuevo"
mostrar(t[0..3])                 // «año»: cuenta caracteres, como subtexto
para linea en lineas(csv) {      // cada línea es una vista de csv
    sea c = partes(linea, ",")   // iterador de vistas
    mostrar(c.siguiente())
}
```

- **Sintaxis:** `x[a..b]` (desde `a` hasta antes de `b`), `x[a..]` y `x[..b]`.
  - `&mut x[a..b]` presta para modificar: listas y bytes, porque los textos
    son inmutables.
  - Fuera de rango es un pánico con el índice, como `x[i]`.
- **Textos, por caracteres y sin O(n) en la práctica** (decisión del 18 de
  diciembre de 2026: los usuarios escriben en español, con tildes y ñ):
  - `t[a..b]` cuenta caracteres, como `subtexto`.
  - **La vista guarda por dentro la posición en bytes.** Las vistas que dan
    los iteradores (`lineas`, `partes`, `caracteres`, `ventanas`, `trozos`)
    y las vistas de vistas son O(1): nunca vuelven a contar desde el
    principio.
  - **`t[a..b]` directo:** camino rápido si el texto es ASCII (se sabe con
    una marca que se calcula una vez), y para textos largos con tildes un
    **índice de caracteres** (la posición en bytes de cada 64 caracteres,
    armado la primera vez que se pide): O(1) más un paso corto.
  - `longitud(t)` se guarda con el texto: O(1) también con tildes.
  - `bytes(t)[a..b]` es siempre O(1).
- **Una vista sirve donde sirve el original.** Los parámetros sin marca se
  prestan (decisión 1), así que toda función que recibe un texto o una lista
  acepta una vista, sin cambiar la stdlib.
- **Iteradores:** `para x en l` presta cada elemento. Estos son perezosos y
  dan vistas:
  - `lineas(t)`, `partes(t, sep)` y `caracteres(t)`;
  - `ventanas(l, k)` y `trozos(l, k)`.

  `.siguiente()` da la próxima vista, o `nulo`. `mapear` y `filtrar` sobre
  un iterador también son perezosos, y `.juntar()` arma una lista dueña.
- **Lifetimes deducidos por dentro.** Una vista es un préstamo y sigue las
  reglas de §4:
  1. No dura más que el original (E0038).
  2. Mientras vive, el original no se modifica (E0036).
  3. Puede ir en variables, en parámetros y en listas o mapas locales, y en
     el resultado si viene de un parámetro.
  4. No puede ir en un campo ni en una tarea (E0039): ahí se guarda
     `copiar(vista)`.
- **Medición:** `benchmarks/vistas` contra Rust (§13).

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
- **Atómico o no, lo decide el compilador** (decisión 4A):
  - Si un `compartido` nunca cruza a otro hilo, el contador es normal
    (rápido).
  - Si cruza, o si el compilador **no puede probar** que no cruza (código
    dinámico, bibliotecas), es atómico. Nunca queda inseguro: como mucho, un
    poco más lento.
  - `cforge perfil` mostrará cuáles quedaron atómicos.
  - En Rust hay que elegir entre `Rc` y `Arc` a mano.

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
  - Si no lo es, da el error E0043 y propone `&l[i]`, `copiar(l[i])` o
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
| E0043 | tomar de una lista un elemento que no es escalar sin decir cómo | `&l[i]`, `copiar(l[i])` o `l.quitar(i)` |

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
| Listas locales de referencias | Sí (lifetimes deducidos) | Sí (lifetimes deducidos) |
| Vistas sin copiar (`&str`, `&[T]`) | Sí | Sí: `x[a..b]`, `lineas`, `partes` (§4.1) |
| Textos | `String` se mueve; `&str` se presta | Inmutables y compartidos; `ConstructorTexto` para armarlos |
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

**Puntos de partida** (17 de diciembre de 2026, C-Forge 6.26.2, esta
máquina de 2 núcleos; tiempo de CPU con el arranque, mediana de 3 corridas
de la mediana de 10):

| Prueba | Orden | C-Forge hoy | Rust | Meta |
|---|---|---:|---:|---|
| «Textos» de la web | `bash benchmarks/comparativa/medir.sh textos` | 52 ms | 48 ms | **No más de 52 ms** con 5B y `ConstructorTexto`. Si pasa, se para y se avisa a Vemoris antes de seguir. |
| Vistas: CSV de 200 000 líneas y ventanas de 16 sobre un millón de enteros | `bash benchmarks/vistas/medir.sh` | 239 ms (copiando: 6,1× Rust) | 39 ms | A menos de 1,2× de Rust (≤ 47 ms), sin reservar memoria dentro de los bucles |
| «Textos» en español (tildes y ñ; todos cuentan caracteres) | `bash benchmarks/comparativa/medir.sh textos_es` | 84 ms (18 de diciembre) | 50 ms | No más lenta que hoy, y acercarse a Rust: hoy contar caracteres recorre el texto |
| Vistas en español | `bash benchmarks/vistas/medir.sh es` | 288 ms (copiando) | 29 ms | A menos de 1,2× de Rust |

Los tiempos de esta máquina varían hasta un 20 % entre tandas, así que «antes» y «después» se miden en la misma tanda.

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

## 14. Decisiones (aprobadas el 17 de diciembre de 2026)

1. **Parámetros sin anotación:** se toman prestados para leer por defecto.
2. **La marca en la llamada (2A):** se exigen `&mut x` y `mover x` en la
   llamada; leer no se marca.
3. **Lifetimes (3A ampliada):** sin sintaxis en la 7.0; los explícitos
   quedan para una 7.x si hacen falta. Los préstamos no se guardan
   en campos ni en tareas; las listas y los mapas locales sí pueden
   guardarlos.
   - Condición de Vemoris: vistas e iteradores sin copiar, con lifetimes
     deducidos por dentro (§4.1).
   - Se mide con pruebas y con un benchmark contra Rust.
4. **`compartido` (4A):** un solo nombre. El compilador elige el contador
   atómico si el valor cruza de hilo o si no lo puede descartar.
5. **Textos (5B):** inmutables y compartidos con un contador oculto.
   - Condición de Vemoris: `ConstructorTexto` / `TextBuilder` (§2.1).
   - Se mide la prueba «Textos» contra Rust antes y después; si queda más
     lenta que hoy, se avisa antes de seguir.
6. **E0043:** código para tomar de una lista un elemento que no es escalar
   (§7).
7. **Vistas de texto (18 de diciembre de 2026):** cuentan por caracteres,
   con la posición en bytes guardada por dentro, camino rápido para ASCII e
   índice de caracteres para textos largos (§4.1). «Textos» y «Vistas» se
   miden también con texto en español.

## 15. La vista previa (6.27 y 6.28): qué hace y qué falta

Se activa con `--propiedad` (en inglés, `--ownership`) o con
`memoria = "propiedad"` en `[paquete]` de `cforge.toml`. Sin eso, el
lenguaje sigue igual que en la 6.26.

**Qué hace:**

- **Revisor de préstamos** en el código del programa: E0026 (uso después de
  mover), E0036 a E0041 y E0043, con mensaje y arreglo en español e inglés
  y su página en `cforge explicar`.
- **Sintaxis:** `&x`, `&mut x`, `mover x`, `mover funcion`, `mut funcion`,
  `x[a..b]`, `x[a..]` y `x[..b]`.
- **Vistas e iteradores sin copiar:** `lineas`, `partes`, `caracteres`,
  `ventanas`, `trozos`, `.siguiente()` y `juntar`.
- **`ConstructorTexto` / `TextBuilder`:** `agregar` (hasta 8 valores),
  `longitud`, `vista` y `terminar`, que entrega el texto sin copiarlo.
- **`compartido`, `celda`, `debil` y `ambito`.**
- **`destruir()`** al salir del bloque, en orden inverso (existe desde la
  6.24).

**Sin `--propiedad`:**

- `x[a..b]` de una lista y `ventanas`/`trozos` **copian**, porque nadie
  revisa que el original no cambie.
- `&mut` es un error (E0037).
- Las vistas de texto no copian nunca: los textos son inmutables.

**Qué agrega la 6.28** (20 de diciembre de 2026):

- **Todos los errores de una vez:** `cforge check --propiedad --todos`
  no para en el primero. Cada error sale en una línea con su arreglo
  (archivo, línea, columna y el texto a insertar), el formato que usan
  `cforge migrar` y, más adelante, el editor.
- **`cforge migrar --revisar`** ([guía](guias/migrar-a-7.md)): dice qué
  cambia solo y qué hay que ver a mano, probando los arreglos por vueltas
  en una copia. No toca archivos.
- **La stdlib entra al modelo:** las funciones que modifican lo que
  reciben llevan `&mut` (10.004 marcas, entre definiciones y llamadas), y
  con `--propiedad` las llamadas del programa también. El núcleo (44
  módulos de memoria, texto, colecciones, E/S, hilos y red) pasa el
  revisor completo; en total pasan 386 de 486. Los 100 que faltan y sus
  465 errores están en [`PROPIEDAD-STDLIB.md`](PROPIEDAD-STDLIB.md), y el
  gate no deja que el número suba.
- **Tipos deducidos:** el revisor mira los `retornar` de cada función
  (también las de la stdlib) para saber si devuelve un número, un texto,
  un valor nuevo o un préstamo de un parámetro; conoce lo que devuelven
  372 funciones del runtime; usa los tipos declarados (`sea n: numero = …`,
  `funcion f(): lista`), los valores por defecto (`x ?? 0`) y `si(c, a, b)`;
  trata como números o textos las variables y los parámetros que se usan
  en cuentas, en comparaciones o como índice (`m[x]`); y sabe que una
  función de C (`extern`) no devuelve nada que haya que mover.
- **Lo que sigue sin saberse se trata como un dueño** (lo que dice §9):
  se mueve al asignarlo. Si resulta ser un número o un texto, se declara
  su tipo. `--tolerante` (o `CFORGE_PROPIEDAD_ESTRICTO=0`) vuelve a no
  seguirlo, como en la 6.27.
- **Claves distintas no chocan:** recorrer `g["orden"]` y modificar
  `g["ady"]` en el mismo bucle se permite, como los campos distintos de
  una estructura.
- **Modificar por dentro** (`p["lista"].agregar(x)`) cuenta como modificar
  `p`. En la 6.27 no se veía.
- **Aviso de la 7.0** en `cforge build` y `cforge check` si el programa va
  a necesitar cambios (`CFORGE_AVISOS_7=0` lo apaga). Cuesta cerca de un
  4 % del tiempo de compilar.

**Qué falta** (cada punto es una limitación real de la 6.28):

1. **La memoria la sigue liberando el recolector.** Liberar al salir del
   bloque sin recolector necesita que la stdlib entera cumpla las reglas
   (bloque 2): hoy una función de la stdlib puede guardar un valor que el
   programa cree suyo. Por eso todavía hay pausas, y `compartido` no lleva
   contador.
2. **Los tipos desconocidos: resuelto** (era el pendiente obligatorio de
   la 6.27). El revisor deduce el tipo de la mayoría de los valores, y lo
   que queda se trata como un dueño, como dice §9. En la stdlib quedan sin
   deducir 1.851 valores, de 9.006 con las reglas de la 6.27 (un 79 %
   menos); en `ejemplos/`, 19 de 65. Tratarlos como dueños agrega 44
   errores en la stdlib (465 contra 421 con `--tolerante`) y ninguno en
   `ejemplos/`. **Lo que sigue siendo una suposición:** `l[i]` y `o.campo`
   se toman por escalares salvo que el revisor sepa que la lista guarda
   dueños (E0043), y una variable que nació como número se sigue tomando
   por número si después recibe algo que no se sabe qué es.
3. **No se revisa `mut funcion`:** un método puede modificar `esto` sin
   marcarlo.
4. **Guardar un parámetro en un campo** (`esto.x = p`) no exige `mover`
   todavía, porque el tipo de `p` no se conoce.
5. **El cuerpo de una función que se pasa a `tarea(…)`** se revisa solo
   por lo que toma de afuera.
6. **La stdlib está portada a medias:** pasan 386 de 486 módulos (el
   núcleo completo). Cuando se compila un programa, de la stdlib solo se
   usan las firmas (las marcas `&mut` y lo que retorna cada función); sus
   cuerpos los revisa el gate. Faltan 100 módulos (465 errores, casi todos
   de usar una variable después de moverla), el rediseño de `nodos`,
   `ensayo`, `analitica` y `cosecha` con `compartido` + `debil`, y el
   runtime, que está en el dialecto nativo y no se revisa.
7. **Faltan:**
   - vistas de `bytes`;
   - `mapear` y `filtrar` perezosos;
   - `celda` con comprobación al ejecutar;
   - `debil` sin mantener vivo el valor;
   - el arreglo automático en el editor (hoy el arreglo va en el mensaje).
8. **Un préstamo `&mut` a una tarea de un `ambito`** no se admite todavía.
9. **Asignarle otro valor a un parámetro `&mut`** (`p = otro`) cambia solo
   la variable de la función, no la de quien llamó.
10. **Las llamadas con punto** (`x.f(y)` a una función `f(&mut x, y)`) y
    los métodos no comprueban las marcas `&mut` de la llamada.
11. **`cforge migrar` todavía no escribe** (6.30); `--revisar` no corre el
    programa antes y después.

**Mediciones de la 6.27** (18 de diciembre de 2026, mediana de 3 tandas de
la mediana de 10, esta máquina):

| Prueba | Antes (6.26.2) | 6.27 | Rust | Meta | ¿Cumple? |
|---|---:|---:|---:|---|---|
| «Textos» | 52 ms | 47 ms | 46 ms | ≤ 52 ms | sí |
| «Textos» en español | 84 ms | 80 ms | 50 ms | no más lenta que antes | sí, pero 1,6× Rust |
| Vistas | 237 ms (copiando) | 95 ms | 38 ms | ≤ 1,2× Rust | **no: 2,5×** |
| Vistas en español | 242 ms (copiando) | 107 ms | 28 ms | ≤ 1,2× Rust | **no: 3,8×** |

Las vistas ya no copian (2,5× más rápido que antes), pero el bucle que
suma cada ventana y la creación de cada vista siguen pasando por valores
dinámicos. Llegar a 1,2× de Rust necesita el optimizador del bloque 4 y
vistas que no reserven memoria: **la meta de 1,2× pasa al bloque 4**
(decisión del 18 de diciembre de 2026), y la 6.27 se publica con estos
números.

## 16. Decisiones del 20 de diciembre de 2026 (pensadas para la 6.29; van en la 6.30)

Tomadas el 20 de diciembre de 2026 con el criterio «elegir la recomendación,
anotarla y seguir»:

1. **`l[i]`, `o.campo` y `m["clave"]` ya no se suponen escalares.** Si se
   sabe que guardan un número, un booleano o un texto, se copian. Si guardan
   una lista, un mapa o un objeto, o no se sabe, la variable que los recibe
   es una **vista**: lo mismo que escribir `&l[i]`. Una vista se puede leer;
   no se puede guardar en otra estructura (E0043) ni usar después de que su
   dueño cambie, se mueva o termine (E0038); para modificar a través de ella
   se escribe `&mut l[i]`. Nunca quedan dos dueños, porque una vista no es
   dueña. Dos claves literales distintas no chocan.
   *Cambio del 27 de diciembre de 2026:* antes el caso conocido (lista, mapa
   u objeto) era E0043 en la misma línea y pedía `&` o `&mut`. Era más
   estricto que el caso dudoso sin dar más seguridad. Los mismos programas
   se rechazan, pero donde está el problema: al guardar la vista o al
   cambiar al dueño. El revisor nuevo (etapa 4) ya sigue esta regla; el
   revisor anterior sigue dando E0043 en la línea de la asignación hasta
   que se retire.
2. **Tipos de retorno declarados en la stdlib** (2.760 funciones). Se
   propusieron observando qué devuelve cada función en las pruebas y se
   confirmaron así: el módulo compila con el tipo; el revisor no ve un
   `retornar` que devuelva una lista, un mapa o un objeto (E0044); ningún
   `retornar` depende de lo que la función recibe (un elemento de un
   parámetro podría ser de otro tipo con otros datos); y el tipo se
   comprueba al ejecutar, con las pruebas de la stdlib pasando. Son parte
   de la API: [`STDLIB-TIPOS.md`](STDLIB-TIPOS.md), protegido por el gate.
   Las 3.502 funciones que ninguna prueba ejercita no tienen tipo
   (`tests/propiedad/stdlib_sin_observar.txt`).
3. **Lo mismo para variables locales** que nacen de un elemento y después
   chocan (`sea s: texto = p["s"]`): 64 declaradas.
4. **Resultado medido:** los tipos quitaron solo una parte de los errores
   (de 1.818 a 1.609). De 226 declaraciones observadas donde nace un
   préstamo que después choca, 64 eran un número o un texto y 145 eran una
   lista, un mapa o un objeto: **la mayoría de los choques son reales**. El
   código de la stdlib comparte y modifica las mismas estructuras desde
   varias variables, y eso hay que reescribirlo módulo por módulo.
5. **E0044** (nuevo): el tipo de retorno declarado no coincide con lo que
   se devuelve.

## 17. Decisión A (24 de diciembre de 2026): revisor completo, sin contador en cada valor

Al empezar a quitar el recolector se encontró que el revisor dejaba pasar
la mayoría de las formas de tener un mismo valor en dos lugares. Las
opciones eran un revisor completo como el de Rust (A) o un contador en
cada valor que el revisor quitara donde probara un solo dueño (B). **Se
eligió A.**

- **Regla de oro:** el recolector no se quita mientras exista un solo hueco
  conocido o posible en el revisor. Si cerrarlos lleva más de una versión,
  quitar el recolector espera.
- **Los huecos están contados** en
  [`AUDITORIA-REVISOR.md`](AUDITORIA-REVISOR.md): 114 casos, cada uno con
  un programa que debe fallar y otro que debe compilar
  (`tests/propiedad/auditoria/`). El 24 de diciembre de 2026 había 37
  cerrados y 77 abiertos, por ocho causas.
- **El código dinámico (§9)** no se deja pasar «por si acaso»: lo que el
  revisor no pueda demostrar se rechaza, con el arreglo (`copiar`,
  `mover`, `compartido` o declarar el tipo).
- **Antes de quitar el recolector** tienen que dar cero, en todas las
  plataformas: la tabla de la auditoría, el motor de propiedad de Fuzz
  Lab, el modo de verificación del runtime (marca lo liberado y detiene el
  programa si se vuelve a usar) y un detector de memoria sobre los
  binarios.
- **La stdlib se porta después** de cerrar los huecos, porque al cerrarlos
  aparecen errores nuevos. Estado al tomar la decisión: 1.618 errores en
  151 módulos.
- **Funciones nuevas** para sacar un valor con su propiedad:
  `intercambiar(lista, i, j)` y `sacar_clave(mapa, clave)`. `quitar_clave`
  no contaba como modificación; ahora sí. Ese hueco escondía errores
  reales: por eso la línea base de `make propiedad-check` subió en `senal`
  (de 1 a 3) y en `veloz` (de 20 a 21).
- **No se dice «igual que Rust»** hasta que esté demostrado.

## 18. Decisiones del 24 de diciembre de 2026: el revisor nuevo, las firmas y «C-Forge no contiene C»

Regla general de Vemoris: en lo que haga falta, C-Forge se hace como Rust,
y donde se pueda, más fácil sin perder seguridad. Todo lo que rompa código
es aviso con `--propiedad` y error en la 7.0, tiene su entrada en
[`COMPATIBILIDAD.md`](COMPATIBILIDAD.md) y arreglo en `cforge migrar` donde
se pueda.

### 18.1 El revisor se reescribe sobre un árbol («Flujo»)

El revisor de la 6.27 a la 6.29 lee la lista de palabras del programa. El
nuevo arma un árbol, lo baja a un grafo de bloques como la MIR de Rust y
revisa sobre ese grafo: movimientos, préstamos sin alcance léxico (NLL) y
puntos de liberación explícitos. Diseño:
[`DISENO-REVISOR-ARBOL.md`](DISENO-REVISOR-ARBOL.md).

- **Regla segura:** lo que no se sabe si es un número se trata como lista
  u objeto.
- Los dos revisores corren en paralelo (`CFORGE_REVISOR=viejo`, `nuevo`,
  `ambos`) hasta que el nuevo cierre todo; después se borra el viejo.
- **`--verificar-memoria`** (`--verify-memory`): con el recolector todavía
  funcionando, cada punto de liberación marca el objeto como muerto en vez
  de liberarlo, y el programa se detiene con un mensaje si algo lo vuelve a
  usar.
- La regla de oro (§17) no cambia.

### 18.2 Firmas obligatorias y vidas por nombre

Aprobado; detalle y ejemplos contra Rust en
[`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md). Reemplaza la decisión 3A.

- **La firma es el contrato.** Toda función declara los tipos de sus
  parámetros y de su retorno, y cómo recibe cada parámetro: `x: T` lo
  presta para leer, `x: &mut T` para modificar y `mover x: T` se lo queda.
  Números, booleanos y textos se copian. El retorno se escribe con `:`.
- **El revisor no deduce entre funciones:** revisa cada cuerpo contra su
  firma y cada llamada contra la firma del llamado. Dentro de una función y
  en las funciones anónimas sí se deduce.
- **Vidas:** si un solo parámetro puede ser el origen del préstamo que se
  retorna, viene de él; en un método, viene de `esto`. Si no, se escribe
  `de x, y` (en inglés, `from x, y`). `de siempre` (`from always`) es lo que
  vive todo el programa.
- **Clases con préstamos:** `clase Lector { datos: &Datos }` no lleva nada
  más. Con dos orígenes que deben vivir distinto: `clase Cruce de izq, der`.
- **Métodos:** `funcion` presta `esto` para leer, `mut funcion` para
  modificar y `mover funcion` lo consume.
- **Interfaces y tipos de función** llevan la firma completa.
- **Cotas entre vidas (6.33):** `donde x sobrevive a y` (en inglés,
  `where x outlives y`) dice que un préstamo dura al menos tanto como otro.
- **Limitaciones conocidas hasta la 6.33:** esas cotas y los tipos asociados
  con vida. Cada una da un error (E0047, E0048) que dice la limitación, la
  versión donde se resuelve y, cuando se puede, cómo escribir el código hoy. La varianza no se elige
  a mano porque el valor por defecto es el de Rust.
- **Transición:** con `--propiedad`, una firma incompleta es aviso; en la
  7.0, error. `cforge migrar` escribe las firmas.

### 18.3 Globales, `destruir()` y memoria de C

Las tres propuestas de
[`PROPUESTA-GLOBALES-DESTRUIR-C.md`](PROPUESTA-GLOBALES-DESTRUIR-C.md),
aprobadas:

- **Globales:** en la 6.30 el revisor sabe qué globales modifica cada
  función y las que llama; una llamada cuyo destino no se conoce puede
  modificar cualquiera. En la 7.0, las globales que se modifican pasan a
  `celda` o `protegido`.
- **`destruir()`**, como `Drop` en Rust: no se llama a mano; recibe `esto`
  prestado (puede leerlo y modificarlo, pero ni `esto` ni sus campos se
  guardan ni se devuelven; sí se pueden copiar). **`soltar(x)`** cierra el
  objeto en ese momento, una sola vez, y después `x` no se puede usar.
- **Memoria de C y punteros:** en la 7.0, `c_reservar`, `c_liberar`,
  `c_leer*`, `c_escribir*` y `*p` solo dentro de `inseguro`. El tipo dueño
  **`MemoriaC`** es la forma normal: se libera solo al salir del bloque, no
  se copia y comprueba límites.

### 18.4 «C-Forge no contiene C»

> C-Forge no contiene C: ni una línea de C, ni bibliotecas de C de terceros,
> ni libc donde el sistema permite evitarla. En macOS y Windows habla con el
> sistema por la única puerta estable que el sistema ofrece (libSystem,
> kernel32 y ws2_32), y solo desde `runtime/sys_*.cfv`.

- En Linux, un programa de C-Forge es un ELF estático que habla directo con
  el kernel. Rust usa libc ahí.
- **Estado hoy:** el compilador y el runtime no tienen C. Quedan 36
  declaraciones `extern` en 31 módulos de la stdlib hacia bibliotecas que
  no son la puerta del sistema, y el HTTPS del runtime usa OpenSSL o
  Schannel. Se quitan después de la 6.30, en el orden de
  [`INVENTARIO-C.md`](INVENTARIO-C.md).
- **Se comprueba:** `python3 herramientas/sin_c.py --check` (parte de
  `make propiedad-check`) falla si aparece un `extern` nuevo fuera de la
  puerta del sistema, un archivo de C distribuido o un programa de Linux
  que pida libc.
- **Para los usuarios** nada se prohíbe: llamar a una biblioteca de C sigue
  siendo posible, dentro de `inseguro` y con `MemoriaC`.
- `sqlite`, `lua`, `java`, `dotnet` y `puente` pasan a paquetes aparte.
  `cforge install` y `cforge publicar` siguen con el TLS del sistema hasta
  que `blindaje` tenga auditoría externa; los paquetes ya van firmados
  (Ed25519 y sha256 en el lock), así que su integridad no depende solo del
  TLS.

### 18.5 Sin sistema operativo

Después de la 6.30. La stdlib se divide en tres capas, como `core`, `alloc`
y `std` de Rust: **núcleo** (sin memoria dinámica ni sistema), **memoria**
(necesita un asignador) y **estándar** (necesita sistema). Usar algo de
estándar en un programa sin sistema es error al compilar (E0050), con la
cadena completa de llamadas. Diseño:
[`INVENTARIO-SISTEMA.md`](INVENTARIO-SISTEMA.md).
