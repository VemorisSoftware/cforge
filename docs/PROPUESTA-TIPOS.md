# Propuesta: firmas, vidas por nombre y el resto del lenguaje

*English below: [Proposal: signatures, named lifetimes and the rest of the language](#proposal-signatures-named-lifetimes-and-the-rest-of-the-language).*

Estado: **propuesta, sin programar**. Javier aprueba la sintaxis antes de
programarla. La parte 1 (firmas y vidas) entra en la 6.30 con el revisor
Flujo. La parte 2 es diseño para la 6.33 y la 6.34.

Todo se apoya en lo que el lenguaje ya tiene: anotaciones `x: numero` y
`): texto` (4.2), `Resultado`, `Opción`, `?` y `coincidir` (5.0), `enum`
con casos exigidos (6.0), `interfaz`, `abstracto`, `privado` (6.24),
`comptime`, `&`, `&mut`, `mover` (6.27).

**Una diferencia con tu mensaje:** escribiste `-> &Texto de x, y`. C-Forge
ya escribe el tipo de retorno con dos puntos (`funcion f(a: numero): texto`)
y hay 3.064 funciones de la stdlib que lo usan. Propongo mantener `:`.
Cambiar a `->` rompería todo ese código sin ganar nada.

---

# Parte 1 — Firmas y vidas por nombre (6.30)

## 1.1 La firma completa

```cfv
funcion nombre(p1: Tipo, p2: &mut Tipo, mover p3: Tipo): TipoRetorno de p1 { … }
```

| En la firma | Significa | En la llamada | En Rust |
|---|---|---|---|
| `x: T` | prestado para leer (decisión del 17-12) | `f(x)` | `x: &T` |
| `x: &mut T` | prestado para modificar | `f(&mut x)` | `x: &mut T` |
| `mover x: T` | la función se lo queda | `f(mover x)` | `x: T` |
| `x: numero`, `texto`, `booleano` | se copia (los textos son inmutables y compartidos, 5B) | `f(x)` | `x: i64`, `&str` |

- La forma vieja `funcion f(&mut c, datos)` se sigue aceptando;
  `cforge migrar` la pasa a `c: &mut Cliente`.
- **Retorno:** `: T` entrega un valor nuevo (un dueño o un escalar);
  `: &T` y `: &mut T` entregan un préstamo. Sin `:` la función no retorna
  nada.
- **Tipos:** `numero`, `entero`, `decimal`, `booleano`, `texto`, `?T`,
  `lista<T>`, `mapa<K, V>`, una clase, un `enum`, una interfaz,
  `funcion(A, &mut B): R` y `cualquiera`. `lista` sola es
  `lista<cualquiera>`. Un valor `cualquiera` es dinámico y el revisor lo
  trata como dueño (la regla segura).
- **Métodos:** `funcion area(): numero` presta `esto` para leer;
  `mut funcion agregar(x: T)` lo presta para modificar;
  `mover funcion cerrar()` lo consume.

El revisor revisa cada cuerpo contra su firma y cada llamada contra la
firma del llamado. No deduce nada entre funciones.

## 1.2 Vidas: tres reglas automáticas y la palabra `de`

Cuando una función retorna un préstamo, hay que saber de qué parámetro
viene. Reglas automáticas, en orden:

1. **Un solo candidato.** Si exactamente un parámetro puede ser el origen,
   viene de él. Candidato es un parámetro prestado que no es escalar ni
   texto.
2. **`esto`.** En un método, viene de `esto`.
3. **Si no:** se escribe `de`.

```cfv
funcion mas_larga(x: lista<numero>, y: lista<numero>): &lista<numero> de x, y
```

`de x, y` dice: el resultado se puede usar mientras `x` **y** `y` sigan
vivos y sin modificar. `de x` dice que solo depende de `x`; `y` queda libre
apenas termina la llamada. En inglés, `from x, y`.

La regla 1 es más generosa que la de Rust: Rust cuenta todas las
referencias, también `&str`; aquí los textos y los números no cuentan,
porque se copian.

**`de` en otros lugares:**

| Dónde | Ejemplo | En Rust |
|---|---|---|
| Un dueño que lleva préstamos dentro | `funcion leer(d: Datos): Lector de d` | `fn leer<'a>(d: &'a Datos) -> Lector<'a>` |
| Un parámetro que guarda a otro | `funcion guardar(c: &mut Caja de x, x: Dato)` | `fn guardar<'a>(c: &mut Caja<'a>, x: &'a Dato)` |
| Una función anónima que se retorna | `funcion contador(l: lista): funcion(): numero de l` | `fn contador<'a>(l: &'a Vec<i64>) -> impl Fn() -> i64 + 'a` |
| Algo que vive todo el programa | `funcion tabla(): &lista<texto> de siempre` | `-> &'static [&'static str]` |

## 1.3 Clases que guardan préstamos

```cfv
clase Lector { datos: &Datos  pos: numero }
```

No se escribe nada más. El compilador le da a la clase una vida implícita:
un `Lector` no puede vivir más que los `Datos` que mira. Es `Lector<'a>`.

Solo si una clase guarda préstamos de **dos orígenes que deben poder vivir
distinto**, se nombran:

```cfv
clase Cruce de izq, der {
    a: &Tabla de izq
    b: &Indice de der
}
funcion cruzar(t: Tabla, i: Indice): Cruce de t, i     // izq = t, der = i, en orden
```

Es `Cruce<'izq, 'der>`. Sin nombres, los dos campos comparten una vida (la
más corta), que es lo correcto casi siempre.

## 1.4 Dentro de una función

Nada se anota. Las variables locales toman su tipo de lo que se les asigna,
y las funciones anónimas deducen de su cuerpo si leen, modifican o consumen
lo que capturan (hecho en la causa 6).

## 1.5 Interfaces y tipos de función

```cfv
interfaz Fuente {
    funcion siguiente(): ?&Fila        // regla 2: viene de esto
    mut funcion saltar(n: numero)
}
sea filtro: funcion(Fila): booleano = funcion(f) { retornar f.edad > 18 }
sea tabla: mapa<texto, funcion(&mut Estado, Evento)> = {}
```

Un método de interfaz tiene firma completa; cada clase que la implementa se
revisa contra esa firma. Un tipo de función lleva sus modos y su retorno, y
se conserva en variables, listas, mapas, campos y parámetros. Solo
`cualquiera` cae en la regla segura (cada argumento no escalar se mueve).

## 1.6 Mensajes

```
error[E0046]: no se sabe de qué parámetro viene lo que retorna «elegir»
  --> tienda.cfv:12
   12 | funcion elegir(a: lista<Item>, b: lista<Item>, n: numero): &Item {
      |                                                            ^^^^^ puede venir de «a» o de «b»
   = el cuerpo retorna de «a» (línea 14) y de «b» (línea 15)
   = arreglo: escribe «: &Item de a, b»      (cforge migrar lo escribe solo)
```

## 1.7 Diez ejemplos comparados con Rust

| # | C-Forge | Rust |
|---|---|---|
| 1 | `funcion primero(l: lista<T>): &T` | `fn primero<T>(l: &[T]) -> &T` |
| 2 | `funcion mas_larga(x: lista<T>, y: lista<T>): &lista<T> de x, y` | `fn mas_larga<'a, T>(x: &'a Vec<T>, y: &'a Vec<T>) -> &'a Vec<T>` |
| 3 | `funcion buscar(tabla: lista<Fila>, clave: texto): ?&Fila` | `fn buscar<'a>(tabla: &'a [Fila], clave: &str) -> Option<&'a Fila>` |
| 4 | `funcion elegir(a: Mapa, plantilla: Config): &Valor de a` | `fn elegir<'a, 'b>(a: &'a Mapa, plantilla: &'b Config) -> &'a Valor` |
| 5 | `clase Lector { datos: &Datos }` | `struct Lector<'a> { datos: &'a Datos }` |
| 6 | `funcion leer(d: Datos): Lector` (regla 1) | `fn leer<'a>(d: &'a Datos) -> Lector<'a>` |
| 7 | `funcion nombre(): &texto` (método) | `fn nombre(&self) -> &str` |
| 8 | `funcion guardar(c: &mut Caja de x, x: Dato)` | `fn guardar<'a>(c: &mut Caja<'a>, x: &'a Dato)` |
| 9 | `funcion sumador(l: lista<numero>): funcion(numero): numero` (regla 1) | `fn sumador<'a>(l: &'a [i64]) -> impl Fn(i64) -> i64 + 'a` |
| 10 | `funcion aplicar(f: funcion(Fila): &Campo, t: lista<Fila>): lista<&Campo> de t` | `fn aplicar<'a, F>(f: F, t: &'a [Fila]) -> Vec<&'a Campo> where F: for<'b> Fn(&'b Fila) -> &'b Campo` |

En los ejemplos 1, 3, 5, 6, 7 y 9 no se escribe ninguna vida; en Rust, en 2
de esos 6 tampoco (1 y 7).

## 1.8 Qué cubre y qué no, frente a las vidas de Rust

| Caso de Rust | En C-Forge |
|---|---|
| Elisión (las 3 reglas) | Reglas 1 y 2, más amplias |
| Una vida compartida por varios parámetros (`'a` en `x` e `y`) | `de x, y` |
| Vidas distintas por parámetro (`'a`, `'b`) | `de x` (los demás quedan libres) |
| Estructura con una vida (`S<'a>`) | Implícita |
| Estructura con varias vidas (`S<'a, 'b>`) | `clase S de a, b` |
| `'static` | `de siempre` |
| Guardar un préstamo dentro de un parámetro | `c: &mut Caja de x` |
| Función que retorna una closure que presta (`+ 'a`) | Regla 1 o `de` |
| Vidas en tipos de función (`for<'a> Fn(&'a T) -> &'a U`) | Las reglas 1 y 2 se aplican dentro del tipo de función |
| `T: 'static` para hilos | La regla de tareas: lo capturado va movido o `compartido` |
| **Cotas entre vidas (`'a: 'b`) escritas a mano** | **No.** El compilador usa la intersección. Es raro fuera de bibliotecas de análisis sintáctico sin copia. |
| **Tipos asociados con vida (GAT, iteradores que prestan)** | **No en la 6.30.** Queda para la parte 2 (interfaces con tipos asociados). |
| **Varianza elegida a mano (`PhantomData`)** | **No.** Todo préstamo para leer es covariante y todo `&mut` invariante, como en Rust por defecto. |
| Estructuras que se refieren a sí mismas | No, igual que Rust seguro |

Los tres "no" rechazan programas válidos; ninguno acepta uno inseguro. No
hay demostración formal: la prueba es el oráculo, el modo de verificación y
el motor de propiedad del Fuzz Lab.

## 1.9 Cuánto hay que escribir en la stdlib (medido)

`python3 herramientas/propiedad/medir_firmas.py`, con lo que el revisor
deduce hoy:

| Medida | Funciones |
|---|---|
| Funciones de módulo de la stdlib | 11.941 |
| Ya declaran el tipo de retorno | 3.064 |
| Retornan un préstamo de sus parámetros | 388 (3,2 %) |
| — con un solo candidato hoy (regla 1) | 78 |
| — con dos orígenes o más: escriben `de x, y` sí o sí | **7** |
| — con un origen, pero varios parámetros todavía sin tipo | 303 |

Las 303 son la incógnita: cuando sus parámetros tengan tipo, las que solo
tengan un candidato no lista ni objeto caen en la regla 1. Hoy solo puedo
dar el rango: **entre 7 y 310 funciones escriben `de` (0,06 % a 2,6 %)**.
El número exacto sale cuando `cforge migrar` escriba las firmas. Los
métodos no están contados: van por la regla 2.

Costo de las firmas obligatorias: 11.941 funciones necesitan firma completa
y 3.064 ya tienen el retorno. `cforge migrar` las escribe; lo que deduzca
como `cualquiera` hay que revisarlo a mano.

## 1.10 Transición

Con `--propiedad`, una firma incompleta es aviso; en la 7.0, error.
`cforge migrar` escribe tipos, modos y `de`. `cforge publicar` exige firma
completa en lo público.

---

# Parte 2 — El resto del lenguaje (diseño; se programa en la 6.33 y la 6.34)

Cada punto: sintaxis propuesta, lo que da Rust y por qué quedaría mejor. Son
bocetos para aprobar la dirección; cada uno tendrá su detalle antes de
programarse.

## 2.1 Genéricos

```cfv
funcion maximo<T: Ordenable>(a: T, b: T): T { si (a > b) { retornar a } retornar b }
clase Pila<T> { datos: lista<T> }
clase Matriz<const F: entero, const C: entero> { celdas: lista<decimal> }
```

Se comprueban una vez, contra la restricción, y se generan por tipo (como
Rust). `comptime` sigue para lo que una restricción no expresa.
**Mejor:** el error nombra la restricción que falta en una línea: `«Punto»
no es Ordenable: le falta comparar(otro: Punto): numero`.

## 2.2 Interfaces como traits

```cfv
interfaz Mostrable {
    funcion mostrar(): texto
    funcion depurar(): texto { retornar "<" + esto.mostrar() + ">" }   // por defecto
}
interfaz Contenedor { tipo Elemento   funcion obtener(i: numero): ?&Elemento }
implementar Mostrable para Punto { funcion mostrar(): texto { … } }
funcion imprimir(x: Mostrable)                  // estático: una copia por tipo
funcion imprimir_todo(xs: lista<dinamico Mostrable>)   // dinámico, a pedido
```

**Mejor:** una sola regla de coherencia que cabe en el error: "solo puede
implementar una interfaz para un tipo el paquete que define la interfaz o el
que define el tipo". Rust tiene la misma idea con más excepciones.

## 2.3 Patrones y tuplas

```cfv
sea (x, y) = punto()                             // tupla: (numero, numero)
sea Ok(valor) = leer() sino { retornar nulo }    // sea-sino
coincidir v {
    0 => "cero",
    1..=9 => "un dígito",
    n si n < 0 => "negativo",
    [primero, ..resto] => "lista",
    Forma.Rect(Punto(x, _), ancho) => "anidado",
    _ => "otro"
}
```

Igual que Rust. **Mejor:** cuando falta un caso, el error escribe el caso
que falta, listo para pegar.

## 2.4 Operadores

```cfv
implementar Sumable para Vector { funcion sumar(otro: Vector): Vector { … } }
sea c = a + b
```

Interfaces `Sumable`, `Restable`, `Multiplicable`, `Divisible`, `Comparable`,
`Indexable`. Como `Add` y `Mul`. No se pueden definir operadores nuevos.

## 2.5 Macros y derivar

```cfv
#[derivar(Comparar, Mostrar, Serializar, Copiar, Hash)]
clase Punto { x: numero  y: numero }

comptime funcion medir(c: Codigo): Codigo {
    retornar codigo { sea t = reloj(); $c; mostrar(reloj() - t) }
}
```

Una macro es una función `comptime` normal que recibe y devuelve código; los
nombres que crea no chocan con los del usuario (higiénica). **Mejor:** no
hay un segundo lenguaje (`macro_rules!`) ni un paquete aparte para las
procedurales, y se depuran como cualquier función.

## 2.6 Tareas asíncronas sin un hilo por tarea

`asincrona funcion` y `esperar` ya existen; cambia la implementación: cada
función asíncrona se compila a una máquina de estados, con un planificador
en la stdlib.

**Sin `Pin`, y lo que cuesta:** Rust necesita `Pin` porque sus tareas pueden
vivir en la pila y moverse. Aquí cada tarea se reserva una vez en memoria y
no se mueve nunca. El costo es una reserva por tarea que Rust a veces evita.
La meta de 100.000 tareas con menos memoria y tiempo que tokio hay que
medirla; no la doy por ganada.

## 2.7 Atómicos

```cfv
sea n = atomico<entero>(0)
n.sumar(1)                 // orden más seguro por defecto
n.sumar(1, orden: relajado)
```

## 2.8 Módulos y visibilidad

`publico`, `paquete` y `privado`. Hoy todo es público; cambiar el valor por
defecto a privado rompe código, así que entra con la edición 7.0 y
`cforge migrar` marca `publico` lo que se usa desde fuera.

## 2.9 Reflexión al compilar

```cfv
comptime para campo en campos_de(Punto) { … campo.nombre, campo.tipo … }
```

Rust no la tiene. Es la base de `derivar`.

## 2.10 Lo que no cambia

Bilingüe, enteros sin desborde, los dos modelos de errores (`Resultado` con
`?` y `lanzar`), valores por defecto, textos por caracteres, `comptime`.

---

# Lo que necesito que decidas

1. **`:` para el retorno** (lo que existe) en vez de `->`.
2. **Los modos:** `x: T` presta para leer, `x: &mut T`, `mover x: T`.
3. **`de x, y`** (`from x, y`), también en parámetros (`c: &mut Caja de x`)
   y en retornos de dueños que prestan.
4. **`de siempre`** (`from always`) para lo que vive todo el programa.
5. **`clase Cruce de izq, der`** para los dos orígenes.
6. **`mut funcion` y `mover funcion`** para los métodos.
7. **La dirección de la parte 2**, en particular `implementar … para …`,
   `dinamico`, `sea … sino` y `codigo { … $c … }`.

---

# Proposal: signatures, named lifetimes and the rest of the language

Status: **proposal, not implemented**. Javier approves the syntax before it
is implemented. Part 1 (signatures and lifetimes) goes into 6.30 with the
Flujo checker. Part 2 is design for 6.33 and 6.34.

Everything builds on what the language already has: `x: numero` and
`): texto` annotations (4.2), `Resultado`, `Opción`, `?` and `coincidir`
(5.0), `enum` with exhaustive cases (6.0), `interfaz`, `abstracto`,
`privado` (6.24), `comptime`, `&`, `&mut`, `mover` (6.27).

**One difference from your message:** you wrote `-> &Texto de x, y`.
C-Forge already writes return types with a colon
(`funcion f(a: numero): texto`) and 3,064 stdlib functions use it. I propose
keeping `:`. Switching to `->` would break all that code for no gain.

---

# Part 1 — Signatures and named lifetimes (6.30)

## 1.1 The full signature

```cfv
funcion nombre(p1: Tipo, p2: &mut Tipo, mover p3: Tipo): TipoRetorno de p1 { … }
```

| In the signature | Means | At the call | In Rust |
|---|---|---|---|
| `x: T` | borrowed for reading (decision of 12-17) | `f(x)` | `x: &T` |
| `x: &mut T` | borrowed for writing | `f(&mut x)` | `x: &mut T` |
| `mover x: T` | the function keeps it | `f(mover x)` | `x: T` |
| `x: numero`, `texto`, `booleano` | copied (texts are immutable and shared, 5B) | `f(x)` | `x: i64`, `&str` |

- The old form `funcion f(&mut c, datos)` is still accepted; `cforge migrar`
  rewrites it as `c: &mut Cliente`.
- **Return:** `: T` yields a new value (an owner or a scalar); `: &T` and
  `: &mut T` yield a borrow. Without `:` the function returns nothing.
- **Types:** `numero`, `entero`, `decimal`, `booleano`, `texto`, `?T`,
  `lista<T>`, `mapa<K, V>`, a class, an `enum`, an interface,
  `funcion(A, &mut B): R` and `cualquiera`. Bare `lista` is
  `lista<cualquiera>`. A `cualquiera` value is dynamic and the checker
  treats it as an owner (the safe rule).
- **Methods:** `funcion area(): numero` borrows `esto` for reading;
  `mut funcion agregar(x: T)` borrows it for writing;
  `mover funcion cerrar()` consumes it.

The checker checks each body against its signature and each call against
the callee's signature. Nothing is inferred across functions.

## 1.2 Lifetimes: three automatic rules and the word `de`

When a function returns a borrow, we must know which parameter it comes
from. Automatic rules, in order:

1. **Single candidate.** If exactly one parameter can be the origin, it
   comes from it. A candidate is a borrowed parameter that is neither a
   scalar nor a text.
2. **`esto`.** In a method, it comes from `esto`.
3. **Otherwise:** write `de`.

```cfv
funcion mas_larga(x: lista<numero>, y: lista<numero>): &lista<numero> de x, y
```

`de x, y` says: the result can be used while `x` **and** `y` stay alive and
unmodified. `de x` says it depends only on `x`; `y` is free as soon as the
call ends. In English, `from x, y`.

Rule 1 is more generous than Rust's: Rust counts every reference, including
`&str`; here texts and numbers do not count, because they are copied.

**`de` elsewhere:**

| Where | Example | In Rust |
|---|---|---|
| An owner carrying borrows | `funcion leer(d: Datos): Lector de d` | `fn leer<'a>(d: &'a Datos) -> Lector<'a>` |
| A parameter storing another | `funcion guardar(c: &mut Caja de x, x: Dato)` | `fn guardar<'a>(c: &mut Caja<'a>, x: &'a Dato)` |
| A returned anonymous function | `funcion contador(l: lista): funcion(): numero de l` | `fn contador<'a>(l: &'a Vec<i64>) -> impl Fn() -> i64 + 'a` |
| Something living for the whole program | `funcion tabla(): &lista<texto> de siempre` | `-> &'static [&'static str]` |

## 1.3 Classes holding borrows

```cfv
clase Lector { datos: &Datos  pos: numero }
```

Nothing else is written. The compiler gives the class an implicit lifetime:
a `Lector` cannot outlive the `Datos` it looks at. It is `Lector<'a>`.

Only when a class holds borrows from **two origins that must be able to
live differently** are they named:

```cfv
clase Cruce de izq, der {
    a: &Tabla de izq
    b: &Indice de der
}
funcion cruzar(t: Tabla, i: Indice): Cruce de t, i     // izq = t, der = i, in order
```

That is `Cruce<'izq, 'der>`. Without names both fields share one lifetime
(the shorter), which is right almost always.

## 1.4 Inside a function

Nothing is annotated. Locals take their type from what is assigned to them,
and anonymous functions infer from their body whether they read, mutate or
consume what they capture (done in cause 6).

## 1.5 Interfaces and function types

```cfv
interfaz Fuente {
    funcion siguiente(): ?&Fila        // rule 2: comes from esto
    mut funcion saltar(n: numero)
}
sea filtro: funcion(Fila): booleano = funcion(f) { retornar f.edad > 18 }
sea tabla: mapa<texto, funcion(&mut Estado, Evento)> = {}
```

An interface method has a full signature; every implementing class is
checked against it. A function type carries its modes and return, and is
kept in variables, lists, maps, fields and parameters. Only `cualquiera`
falls under the safe rule (each non-scalar argument is moved).

## 1.6 Messages

```
error[E0046]: cannot tell which parameter the value returned by "elegir" comes from
  --> tienda.cfv:12
   12 | funcion elegir(a: lista<Item>, b: lista<Item>, n: numero): &Item {
      |                                                            ^^^^^ may come from "a" or "b"
   = the body returns from "a" (line 14) and from "b" (line 15)
   = fix: write ": &Item de a, b"      (cforge migrar writes it for you)
```

## 1.7 Ten examples compared with Rust

| # | C-Forge | Rust |
|---|---|---|
| 1 | `funcion primero(l: lista<T>): &T` | `fn primero<T>(l: &[T]) -> &T` |
| 2 | `funcion mas_larga(x: lista<T>, y: lista<T>): &lista<T> de x, y` | `fn mas_larga<'a, T>(x: &'a Vec<T>, y: &'a Vec<T>) -> &'a Vec<T>` |
| 3 | `funcion buscar(tabla: lista<Fila>, clave: texto): ?&Fila` | `fn buscar<'a>(tabla: &'a [Fila], clave: &str) -> Option<&'a Fila>` |
| 4 | `funcion elegir(a: Mapa, plantilla: Config): &Valor de a` | `fn elegir<'a, 'b>(a: &'a Mapa, plantilla: &'b Config) -> &'a Valor` |
| 5 | `clase Lector { datos: &Datos }` | `struct Lector<'a> { datos: &'a Datos }` |
| 6 | `funcion leer(d: Datos): Lector` (rule 1) | `fn leer<'a>(d: &'a Datos) -> Lector<'a>` |
| 7 | `funcion nombre(): &texto` (method) | `fn nombre(&self) -> &str` |
| 8 | `funcion guardar(c: &mut Caja de x, x: Dato)` | `fn guardar<'a>(c: &mut Caja<'a>, x: &'a Dato)` |
| 9 | `funcion sumador(l: lista<numero>): funcion(numero): numero` (rule 1) | `fn sumador<'a>(l: &'a [i64]) -> impl Fn(i64) -> i64 + 'a` |
| 10 | `funcion aplicar(f: funcion(Fila): &Campo, t: lista<Fila>): lista<&Campo> de t` | `fn aplicar<'a, F>(f: F, t: &'a [Fila]) -> Vec<&'a Campo> where F: for<'b> Fn(&'b Fila) -> &'b Campo` |

Examples 1, 3, 5, 6, 7 and 9 write no lifetime at all; in Rust, only 2 of
those 6 (1 and 7) do not.

## 1.8 What is covered and what is not, against Rust lifetimes

| Rust case | In C-Forge |
|---|---|
| Elision (the 3 rules) | Rules 1 and 2, broader |
| One lifetime shared by several parameters (`'a` on `x` and `y`) | `de x, y` |
| Distinct lifetimes per parameter (`'a`, `'b`) | `de x` (the others stay free) |
| Struct with one lifetime (`S<'a>`) | Implicit |
| Struct with several lifetimes (`S<'a, 'b>`) | `clase S de a, b` |
| `'static` | `de siempre` |
| Storing a borrow inside a parameter | `c: &mut Caja de x` |
| Function returning a borrowing closure (`+ 'a`) | Rule 1 or `de` |
| Lifetimes in function types (`for<'a> Fn(&'a T) -> &'a U`) | Rules 1 and 2 apply inside the function type |
| `T: 'static` for threads | The task rule: captures are moved or `compartido` |
| **Hand-written bounds between lifetimes (`'a: 'b`)** | **No.** The compiler uses the intersection. Rare outside zero-copy parsing libraries. |
| **Associated types with a lifetime (GATs, lending iterators)** | **Not in 6.30.** Left for part 2 (interfaces with associated types). |
| **Hand-picked variance (`PhantomData`)** | **No.** Every read borrow is covariant and every `&mut` invariant, as Rust does by default. |
| Self-referential structures | No, same as safe Rust |

The three "no" rows reject valid programs; none accepts an unsafe one. There
is no formal proof: the evidence is the oracle, the verification mode and
the Fuzz Lab ownership engine.

## 1.9 How much must be written in the stdlib (measured)

`python3 herramientas/propiedad/medir_firmas.py`, from what the checker
infers today:

| Measure | Functions |
|---|---|
| Stdlib module functions | 11,941 |
| Already declare the return type | 3,064 |
| Return a borrow of their parameters | 388 (3.2 %) |
| — with a single candidate today (rule 1) | 78 |
| — with two or more origins: must write `de x, y` | **7** |
| — with one origin, but several parameters still untyped | 303 |

The 303 are the unknown: once their parameters have types, those with only
one list-or-object candidate fall under rule 1. Today I can only give the
range: **between 7 and 310 functions write `de` (0.06 % to 2.6 %)**. The
exact number comes when `cforge migrar` writes the signatures. Methods are
not counted: they go by rule 2.

Cost of mandatory signatures: 11,941 functions need a full signature and
3,064 already have the return type. `cforge migrar` writes them; whatever it
infers as `cualquiera` needs a manual look.

## 1.10 Transition

With `--propiedad`, an incomplete signature is a warning; in 7.0, an error.
`cforge migrar` writes types, modes and `de`. `cforge publicar` requires a
full signature on public items.

---

# Part 2 — The rest of the language (design; implemented in 6.33 and 6.34)

Each item: proposed syntax, what Rust offers and why this would be better.
These are sketches to approve the direction; each gets its own detail before
implementation.

## 2.1 Generics

```cfv
funcion maximo<T: Ordenable>(a: T, b: T): T { si (a > b) { retornar a } retornar b }
clase Pila<T> { datos: lista<T> }
clase Matriz<const F: entero, const C: entero> { celdas: lista<decimal> }
```

Checked once, against the bound, and generated per type (like Rust).
`comptime` stays for what a bound cannot express. **Better:** the error
names the missing bound in one line.

## 2.2 Interfaces as traits

```cfv
interfaz Mostrable {
    funcion mostrar(): texto
    funcion depurar(): texto { retornar "<" + esto.mostrar() + ">" }   // default
}
interfaz Contenedor { tipo Elemento   funcion obtener(i: numero): ?&Elemento }
implementar Mostrable para Punto { funcion mostrar(): texto { … } }
funcion imprimir(x: Mostrable)                  // static: one copy per type
funcion imprimir_todo(xs: lista<dinamico Mostrable>)   // dynamic, on request
```

**Better:** a single coherence rule that fits in the error: "only the
package defining the interface or the one defining the type may implement
an interface for a type". Rust has the same idea with more exceptions.

## 2.3 Patterns and tuples

```cfv
sea (x, y) = punto()                             // tuple: (numero, numero)
sea Ok(valor) = leer() sino { retornar nulo }    // let-else
coincidir v {
    0 => "cero",
    1..=9 => "un dígito",
    n si n < 0 => "negativo",
    [primero, ..resto] => "lista",
    Forma.Rect(Punto(x, _), ancho) => "anidado",
    _ => "otro"
}
```

Same as Rust. **Better:** when a case is missing, the error writes the
missing case, ready to paste.

## 2.4 Operators

```cfv
implementar Sumable para Vector { funcion sumar(otro: Vector): Vector { … } }
sea c = a + b
```

Interfaces `Sumable`, `Restable`, `Multiplicable`, `Divisible`,
`Comparable`, `Indexable`. Like `Add` and `Mul`. New operators cannot be
defined.

## 2.5 Macros and derive

```cfv
#[derivar(Comparar, Mostrar, Serializar, Copiar, Hash)]
clase Punto { x: numero  y: numero }

comptime funcion medir(c: Codigo): Codigo {
    retornar codigo { sea t = reloj(); $c; mostrar(reloj() - t) }
}
```

A macro is an ordinary `comptime` function taking and returning code; the
names it creates do not clash with the user's (hygienic). **Better:** no
second language (`macro_rules!`) and no separate package for procedural
macros, and they are debugged like any function.

## 2.6 Async tasks without a thread per task

`asincrona funcion` and `esperar` already exist; the implementation
changes: each async function compiles to a state machine, with a scheduler
in the stdlib.

**No `Pin`, and its cost:** Rust needs `Pin` because its tasks may live on
the stack and move. Here each task is allocated once and never moves. The
cost is one allocation per task that Rust sometimes avoids. The goal of
100,000 tasks with less memory and time than tokio must be measured; I do
not count it as won.

## 2.7 Atomics

```cfv
sea n = atomico<entero>(0)
n.sumar(1)                 // safest ordering by default
n.sumar(1, orden: relajado)
```

## 2.8 Modules and visibility

`publico`, `paquete` and `privado`. Today everything is public; switching
the default to private breaks code, so it comes with edition 7.0 and
`cforge migrar` marks `publico` whatever is used from outside.

## 2.9 Compile-time reflection

```cfv
comptime para campo en campos_de(Punto) { … campo.nombre, campo.tipo … }
```

Rust has none. It is the base of `derivar`.

## 2.10 What does not change

Bilingual, integers without overflow, the two error models (`Resultado`
with `?` and `lanzar`), default values, texts by character, `comptime`.

---

# What I need you to decide

1. **`:` for the return type** (what exists) instead of `->`.
2. **The modes:** `x: T` borrows for reading, `x: &mut T`, `mover x: T`.
3. **`de x, y`** (`from x, y`), also on parameters (`c: &mut Caja de x`) and
   on returns of owners that borrow.
4. **`de siempre`** (`from always`) for what lives for the whole program.
5. **`clase Cruce de izq, der`** for the two origins.
6. **`mut funcion` and `mover funcion`** for methods.
7. **The direction of part 2**, in particular `implementar … para …`,
   `dinamico`, `sea … sino` and `codigo { … $c … }`.
