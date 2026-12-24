# C-Forge — Especificación del lenguaje

Versión del documento: 6.25.0 · Extensión de archivos: **`.cfv`** · CLI: **`cforge`**

Este documento fija la sintaxis oficial de C-Forge y el estado real de cada
pieza. Cada sección lleva una etiqueta:

| Etiqueta | Significado |
|---|---|
| **✅ Disponible** | Funciona en la versión publicada y tiene pruebas en `tests/cfv/`. |
| **🧪 Experimental** | Funciona, pero su API puede cambiar. |
| **🛠️ En desarrollo** | Existe en el núcleo nativo (`bootstrap/`) o en una rama, todavía no en `cforge`. |
| **📐 Diseño** | Sintaxis decidida; falta implementarla. Puede ajustarse antes de publicarse. |

Nada marcado como 📐 debe aparecer en c-forge.org como si ya existiera.

---

## 1. Principios

1. **Un solo binario, cero runtimes externos.** `cforge` ejecuta, prueba,
   formatea y compila. Sin VM, sin intérprete aparte, sin gestor externo.
2. **Bilingüe.** Toda palabra clave existe en español e inglés y se pueden
   mezclar. Los valores y errores siguen el idioma mayoritario del programa.
3. **Seguridad por defecto, control cuando se pide.** Sin comportamiento
   indefinido: recolector de basura, índices comprobados, enteros que no dan
   la vuelta en silencio y `destruir` determinista para los recursos; lo
   inseguro se marca explícitamente (`inseguro { }`).
4. **Lo que escribes es lo que pasa (6.24).** Un tipo anotado, una
   `interfaz`, un `privado` o un `finalmente` se cumplen siempre: si el
   programa no los respeta, es un error con archivo y línea, nunca un
   resultado distinto en silencio.
5. **Lo mejor de cuatro lenguajes:**
   - de **C**: código nativo y acceso directo a librerías C;
   - de **C++**: abstracciones de costo cero y destrucción determinista (RAII);
   - de **C#**: sintaxis limpia, `async`/`await`, errores ergonómicos;
   - de **Java**: tipado estático, portabilidad y biblioteca estándar completa.

---

## 2. Léxico ✅

- Archivos UTF-8 con extensión `.cfv`.
- Comentarios de línea: `// ...`
- Textos entre comillas dobles. `{expresión}` interpola cuando la llave va
  seguida de una letra, `_` o `(` y se cierra en la misma línea
  (`"Hola {nombre}"`, `"{(a + b)}"`); cualquier otra llave es literal, así
  JSON (`"{\"a\": 1}"`) y GLSL (`"main() {"`) no necesitan escapes. Una
  llave doble nunca interpola: `"{{nombre}}"` queda literal (plantillas), y
  tampoco una llave con `:` o `;` dentro (`"a{color:red}"`, `"{a: 1}"`) ni con
  una coma fuera de paréntesis (`"*.{cfv,txt}"`). Tampoco interpola si
  la expresión no tiene sentido ahí: un nombre que no es variable ni función
  conocida o dos nombres seguidos (`"{Binding Nombre}"`, `"{B29F-CA47}"`,
  `"<b>{nombre}</b>"` sin variable `nombre`) quedan literales. `\{` y
  `\}` siguen siendo llaves literales. Escapes: `\n`, `\t`, `\r`, `\0`,
  `\e` (escape, 27), `\"`, `\'`, `\/`, `\\`, `\xHH` (un byte), `\uHHHH` y
  `\u{H…}` (un carácter Unicode, en UTF-8). Cualquier otro escape (`"\q"`)
  es un error de compilación (hasta la 6.23 se quitaba la barra en silencio).
- Los nombres pueden llevar letras con tilde y `ñ` (`sea año = 2026`).
- Números decimales (`42`, `3.14`) y con exponente (`1e5`, `2.5e-3`, `6.02E+23`);
  enteros en otra base (`0xFF`, `0b1010`, `0o17`, hasta 64 bits) y con `_`
  entre cifras (`1_000_000`).
- **Los decimales se muestran completos (6.24):** `mostrar`, `a_texto` y
  `"" + x` dan el texto más corto que vuelve al mismo decimal
  (`1234567.891`, `0.30000000000000004` para `0.1 + 0.2`,
  `0.3333333333333333`). Hasta la 6.23 se cortaban a 6 cifras
  (`1.23457e+06`). Para menos cifras: `redondear(x, 2)`.
- **Decimales IEEE 754 (6.0):** un decimal queda decimal (`1.5 * 2` es `3.0`;
  `0.0 + x` es decimal) y los enteros siguen exactos (`6 / 2` es `3`, `7 / 2`
  es `3.5`). `mostrar(3.0)` muestra `3`, `3.0 == 3` es verdadero y donde se
  espera un entero (`lista[2.0]`, `rango(4.0)`, `subtexto(t, 1.0, 3.0)`) un
  decimal sin parte fraccionaria vale como entero. `a_numero("12")` es el
  entero 12 y `a_numero("12.0")`, el decimal.

### Palabras clave (español ⇄ inglés) ✅

| Español | Inglés |
|---|---|
| `sea` | `let` |
| `funcion` · `retornar` | `function` · `return` |
| `si` · `sino` | `if` · `else` |
| `mientras` · `para` … `en` | `while` · `for` … `in` |
| `romper` · `continuar` | `break` · `continue` |
| `intentar` · `capturar` · `lanzar` | `try` · `catch` · `throw` |
| `clase` · `esto` | `class` · `this` |
| `importar` | `import` |
| `y` · `o` · `no` | `and` · `or` · `not` |
| `verdadero` · `falso` · `nulo` | `true` · `false` · `null` |
| `mostrar` · `afirmar` | `print` · `assert` |
| `extern` | `extern` |

Tras un `.` las palabras no se traducen (`objeto.in` es un campo llamado `in`).

---

## 3. Valores y tipos

### 3.1 Tipos dinámicos actuales ✅

`numero`, `texto`, `booleano`, `lista`, `mapa`, `nulo`, funciones y objetos de
clase.

**Enteros sin límite:** los enteros sin tipo de tamaño fijo (`entero`, o sin
anotar) no se desbordan. (Los de tamaño fijo, `u8` … `i64`, dan error si el
valor no cabe: §3.2.) Si una suma,
resta, multiplicación, `potencia` o un literal no cabe en 64 bits, el
resultado es un entero grande exacto (`potencia(2, 100)`, `30!`,
`123456789012345678901234567890`), y vuelve a ser un entero normal cuando
cabe. División, `%` y `cociente` truncan igual que con enteros chicos. Los
enteros chicos siguen en la ruta rápida; solo se paga por los grandes.
`bits_y`/`bits_o`/`bits_xo` aceptan hasta 62 bits.

**Textos por caracteres ✅ (6.25).** Un texto es UTF-8 y se cuenta por
caracteres (puntos de código Unicode): `longitud("ñandú")` es 5, `"año"[1]`
es `"ñ"` y `para c en t` recorre caracteres. `subtexto`, `subcadena`,
`texto_subcadena`, `texto_indice`, `texto_buscar` y `texto_indice_desde`
usan posiciones en caracteres, y `texto_invertir` no parte un carácter.

```cfv
sea t = "ñandú 🔥"
mostrar(longitud(t))            // 7
mostrar(t[6])                   // 🔥
mostrar(longitud_bytes(t))      // 11
mostrar(byte_en(t, 0))          // 195
```

- **Bytes, cuando se piden:** `longitud_bytes(t)`, `byte_en(t, i)`,
  `subtexto_bytes(t, a, b)`, `texto_indice_bytes(t, x)` y `bytes(t)` (una
  copia como búfer). Un búfer (`bytes_ceros`, `bytes(t)`) y un texto que no
  es UTF-8 válido (datos binarios: un hash, un archivo comprimido) siempre
  van por bytes.
- **`// usar textos_por_bytes`** como línea de un archivo hace que ese
  archivo trate los textos por bytes, como antes de la 6.25: sirve para
  migrar de a poco. Así sigue por dentro la biblioteca estándar: una
  posición que devuelve un módulo de la biblioteca es una posición en bytes.
- Un texto ASCII no cuesta más. En los demás, recorrer en orden (hacia
  adelante o hacia atrás) es un paso por carácter; saltar a una posición
  lejana cuesta lo que haya que caminar desde la última.
- Leer un texto con `byte_en(t, i)` y medirlo o cortarlo con `longitud(t)`
  o `subtexto(t, …)` en la misma función es un error al compilar: son dos
  cuentas distintas (el mensaje dice cuál usar).
- Un carácter es un punto de código: "é" escrita como `e` + tilde suelta son
  dos. `unicode_nfc(t)` (`importar "unicode"`) deja las dos formas iguales, y
  `unicode_grafemas(t)` separa lo que se ve como una letra.

`==` y `!=` comparan listas y mapas por contenido (`[1, [2]] == [1, [2]]`,
`{"a": 1} == {"a": 1}` y `[] == []` son `verdadero`; el orden de las claves
no importa). Los objetos de clase se comparan por identidad, y
`es_mismo(a, b)` (`is_same`) dice si dos valores son el mismo objeto.

### 3.1b Verificación de tipos antes de ejecutar ✅ (4.2)

Las anotaciones se comprueban al compilar (`cforge check`, `build`, `run` y
el LSP), con inferencia local para `sea n = 5` cuando la variable no se
vuelve a asignar. Es tipado gradual: lo que no se conoce (resultado de una
llamada sin anotación, un índice, un campo) sigue siendo dinámico.

```cfv
funcion area(ancho: numero, alto: numero): numero { retornar ancho * alto }
area("dos", 3)        // error de tipos: el argumento 1 de area espera numero y recibe texto
sea n = 5
si (n) { … }          // error de tipos: la condición espera booleano y recibe entero
```

Se comprueban: asignaciones y `sea` anotados, argumentos y valores de
retorno anotados, `+ - * / %` y comparaciones entre tipos incompatibles, y
condiciones o `no` que no son booleanas. `nulo` es compatible con cualquier
tipo (salvo `*T`, `entero` y los de tamaño fijo) y `entero` con `numero`.
Tipos: `entero`, `numero`, `texto`, `booleano`, `lista` (o `T[]`), `mapa`,
`nulo`, `funcion` (también en inglés), los de tamaño fijo (§3.2) y el
nombre de una clase (`p: Punto`: esa clase o una subclase).

**También al ejecutar (6.24).** Lo que el compilador no puede saber (un
valor que sale de una lista, de un mapa o de una llamada sin anotar) se
comprueba al entrar a la función y al retornar: un parámetro o un resultado
anotado nunca lleva otro tipo.

```cfv
funcion gritar(t: texto): texto { retornar t + "!" }
sea datos = [5]
gritar(datos[0])      // error de tipos: el parámetro t espera texto y recibe numero
```

Un nombre de tipo que no existe (`sea edad: entro = 5`) es un error de
compilación (`tipo desconocido: entro` y, si hay uno parecido, `¿quisiste
decir «entero»?`); antes se aceptaba sin comprobar nada. Una función que
declara qué retorna y no tiene ningún `retornar` tampoco compila.

### 3.2 Enteros de tamaño fijo ✅ (6.24)

```cfv
sea edad: u8 = 30
sea x: u8 = 300          // error de compilación: 300 no cabe en u8 (de 0 a 255)
sea n: u8 = 250
n = n + 10               // error al ejecutar, con línea: desbordamiento: 260 no cabe en u8
n = envolver(u8, n + 10) // 4: da la vuelta porque se pidió
n = saturar(u8, n + 300) // 255: el extremo más cercano
cabe(u8, 256)            // falso
```

`i8 i16 i32 i64 u8 u16 u32 u64` (`isize`/`usize` son `i64`/`u64`; `byte` es
`u8`) y `f32`. Las cuentas se hacen con enteros sin límite, así que un
resultado intermedio nunca desborda (`(a + b) / 2` con `a` y `b` de 200 en
`u8` da 200); lo que tiene que caber es **lo que se guarda**: en una
variable, un parámetro, un campo de clase o el resultado de una función con
uno de estos tipos. Si no cabe:

- un literal → error de compilación;
- cualquier otro valor → error al ejecutar (capturable), con archivo, línea
  y pila de llamadas. Nunca da la vuelta ni se corta en silencio.

`envolver(T, v)` (`wrap`) da `v` módulo 2^bits (complemento a dos si `T`
tiene signo), `saturar(T, v)` (`saturate`) el extremo más cercano y
`cabe(T, v)` (`fits`) dice si cabe. Un decimal sin parte fraccionaria vale
como entero (`3.0`); con fracción es un error de tipos. `f32` redondea a
32 bits al guardar. `f64` es `numero`.

Límites: `lista<u8>` y `mapa<texto, i32>` se aceptan pero los elementos no
se comprueban; un campo con tipo fijo se comprueba con `objeto.campo = v`,
no con `objeto["campo"] = v`.

**Cambio (6.24):** hasta la 6.23 estas anotaciones no comprobaban nada
(`sea x: u8 = 300` guardaba 300) y una función `i64` que se salía de 64
bits devolvía un entero grande. Ahora es un error; para el entero sin
límite, `entero` o sin anotar.

**Parámetros `entero` (5.0):** un parámetro anotado `n: entero` se
comprueba una vez al entrar a la función (si llega otro tipo: `error de
tipos: el parámetro n espera entero y recibe …`, capturable) y, si el cuerpo
solo le reasigna enteros, se compila como entero probado. Como un entero
puede ser grande, la aritmética sigue comprobando la etiqueta y el
desborde en línea (sin llamar al runtime). `decimal` / `numero` solo
los verifica `cforge check`.

**Runtime con registros (6.0.7, x86-64):** las funciones del dialecto
nativo (runtime, compilador y bibliotecas del lenguaje) cuyo cuerpo solo usa
enteros, textos literales, `__cargar*`/`__guardar*`, operaciones de bits,
`__reservar_*_rapido` y llamadas a otras funciones se compilan con hasta 7
variables en registros (`rsi`, `rdi`, `r12`, `r8`-`r11`), accesos
`[registro + k]` y comparar-y-saltar. La convención no cambia: antes de cada
llamada las variables vuelven a su casilla del marco (el recolector las ve
en la pila). Lo demás (llamadas al sistema, decimales, funciones internas
sin soporte) se compila como siempre. `CFORGE_TURBO=0` lo desactiva y
`CFORGE_TC_INFORME=1` lista al compilar las funciones que quedan fuera.

**Funciones `i64` con registros (6.0, x86-64):** una función cuyos
parámetros y resultado son todos `i64`, y cuyo cuerpo solo usa enteros
(`+ - * %`, comparaciones, `y/o/no`, `si/sino/mientras/romper/continuar`,
`sea`, asignaciones y llamadas a otras funciones así), se compila con las
variables en registros del procesador, comparar-y-saltar y resto por
constante sin dividir. El resultado es siempre el mismo que en el modo
dinámico: si un argumento no es un entero chico, o si un cálculo se sale de
i64 o divide por cero, la función (que no tiene efectos) se repite con su
forma normal y da el entero grande o el error de siempre. Además:
`retornar f(a) + f(b)` (la misma función) se convierte en un ciclo con
acumulador (la mitad de las llamadas, y `retornar f(n - 1) + x` ya no gasta
pila), y si la función empieza con `si (guarda) { retornar E }`, cada
llamada prueba la guarda antes de llamar. Los parámetros sin tipo se tratan
igual (se supone que llegan enteros y, si no, se repite con la forma
normal), y también las funciones anónimas. Una lista creada dentro de la
función (`[]`, `lista_repetir`, `ordenar`) que no sale de ella se guarda
como enteros sin etiqueta —o bytes, si todo lo que se escribe son
constantes 0..255—, con lectura, escritura, `agregar` y `longitud` en
línea; `ordenar` usa radix en código nativo. También van en turbo los
decimales (en registros `xmm`/`d`, con `raiz`), las listas que llegan como
parámetro (se copian a una lista cruda de enteros o decimales al entrar y,
si se escriben, de vuelta al salir; si un elemento no sirve, se repite con
la forma normal y la lista no se toca), los textos y `bytes` que llegan
como parámetro y solo se leen con `byte_en(t, i)` y `longitud(t)` (entran
sin copia: se leen los bytes del texto; si llega otra cosa, se repite con la
forma normal), más de 6 parámetros y las funciones
chicas de un solo `retornar`, que se copian en línea donde se llaman. Cada
cuenta decimal da lo mismo que la dinámica: una cuenta con un decimal
(literal, `raiz` u otra cuenta decimal) es decimal en las dos y no se vigila;
si solo hay enteros y el resultado podría llegar a 2^52 (donde la dinámica
pasa a enteros exactos o grandes), se vigila y, si llega, se repite con la
forma normal. Funciona en
x86-64 y ARM64 (Linux, macOS, iOS); en WebAssembly, por ahora, se compila
de la forma normal. `CFORGE_TURBO=0` lo desactiva.

### 3.3 Opcionales y punteros seguros ✅

```cfv
sea p: *Nodo = Nodo(1)           // nunca nulo
sea q: ?*Nodo = buscar(p, 3)     // puede ser nulo
si (q) |nodo| { mostrar(nodo.valor) }   // desempaque seguro
si (q != nulo) { mostrar(q.valor) }     // también estrecha q a *Nodo
```

El verificador (en `cforge check`, `build` y el LSP) rechaza antes de ejecutar:
`nulo` u un `?T` sin comprobar donde se espera `*T` (variable, argumento o
retorno), y `q.campo`, `q[i]` o `q(...)` sobre un `?T` fuera de un
`si (q)` / `si (q != nulo)`. La aritmética de punteros solo existe dentro de
`inseguro { ... }`.

### 3.3b comptime ✅

```cfv
sea tabla = comptime(generar_tabla(256))      // se ejecuta al compilar
sea config = comptime {
    sea m = {"version": 42}
    retornar m
}
funcion maximo(comptime T, a: T, b: T): T { ... }
maximo(entero, 3, 9)        // a y b se verifican como entero; el resultado es entero
```

`comptime(expr)` y `comptime { … retornar v }` ejecutan el código al compilar
(con las funciones, clases y constantes anteriores del programa) y lo
reemplazan por un literal: nulo, booleano, número, texto, lista o mapa. Un
error durante la evaluación es un error de compilación. Funciona igual al
compilar para otra plataforma (se ejecuta en la máquina que compila).
`comptime T` recibe un nombre de tipo; los parámetros y el retorno `: T` se
verifican en cada llamada con ese tipo. Dentro de la función, `T` vale el
nombre del tipo (texto).

### 3.4 Resultado, Opción, `?` y `coincidir` ✅ (5.0)

```cfv
funcion dividir(a, b) {
    si (b == 0) { retornar Error("división por cero") }
    retornar Ok(a / b)
}
funcion mitad_mas_uno(a, b) {
    sea q = dividir(a, b)?               // un Error se retorna tal cual
    retornar Ok(q + 1)
}
mostrar(coincidir mitad_mas_uno(8, 0) {
    Ok(v) => "vale " + v,
    Error(e) => "falló: " + e
})
```

`Ok(v)` / `Error(e)` y `Alguno(v)` / `Ninguno` son valores normales (sin
desenrollado de pila ni costo oculto). `valor?` retorna de la función un
`Error` o un `Ninguno` y, si no, entrega lo envuelto. `coincidir` (o
`match`) es una expresión: prueba las ramas en orden con patrones de
variante (`Ok(x)`, `Error(_)`, `Alguno(v)`, `Ninguno`), de valor (`1`,
`"texto"`, `nulo`) o el comodín `_`; una rama puede ser una expresión o un
bloque (que vale `nulo`), y sin rama que coincida vale `nulo`. Las
ligaduras de una rama no salen de ella. `intentar` / `capturar` sigue
disponible para errores lanzados con `lanzar`.

---

### 3.5 `enum` ✅ (6.0)

```cfv
enum Forma {
    Circulo(radio),
    Rect(ancho, alto),
    Vacio
}

funcion area(f) {
    retornar coincidir f {
        Forma.Circulo(r) => 3 * r * r,
        Rect(a, b) => a * b,        // sin "Forma." si el nombre es único
        Vacio => 0
    }
}

mostrar(area(Forma.Rect(3, 4)))     // 12
mostrar(Forma.Circulo(2))           // Forma.Circulo(2)
```

Un `enum` (también `enumeracion`) se declara fuera de las funciones y se
puede usar antes de su declaración. Cada variante lleva datos con nombre o
ninguno; `Enum.Variante(…)` crea el valor (sin datos: `Enum.Variante`), los
datos se leen por nombre (`f.radio`) y dos valores son iguales si tienen la
misma variante y los mismos datos. `tipo_de` da el nombre del enum.

En `coincidir`, el patrón `Enum.Variante(a, b)` (o `Variante(a, b)` si solo
un enum la tiene) liga los datos en orden; `_` ignora uno. Si no hay rama
`_`, el compilador exige todas las variantes: `coincidir: faltan casos de
Forma: Vacio`. También son errores al compilar una variante o una cantidad
de datos que no existen, un caso repetido y mezclar variantes de dos enum.

### 3.6 `simd` ✅ (6.0)

```cfv
sea a = simd_de([1, 2, 3, 4])        // o simd(n) en cero, simd_lleno(n, v)
sea b = simd_lleno(4, 0.5)
sea c = a * b + a                    // de a varios números a la vez
mostrar(simd_punto(c, b))            // producto punto
mostrar(c[0], longitud(c))
```

Un `simd` guarda decimales seguidos en memoria (sin cajas). `+`, `-`, `*` y
`/` entre dos del mismo largo, o con un número, operan elemento a elemento con
instrucciones SIMD (SSE2 en x86-64, NEON en ARM64; en WebAssembly, un bucle
normal). También: `simd_min`, `simd_max`, `simd_raiz`, `simd_suma`,
`simd_punto`, `simd_mezclar(a, b, t)`, `simd_copiar` y `simd_lista`. Se
indexa, se recorre con `para` y se compara como una lista. Para audio,
gráficos y cálculo numérico: sumar dos bloques de 4.096 muestras es unas 140
veces más rápido que con listas. Las sumas largas (`simd_suma`,
`simd_punto`) se agrupan de a 4, así que el último decimal puede diferir de
sumar uno por uno.

## 4. Control de flujo ✅

```cfv
si (n < 0) { mostrar("negativo") } sino { mostrar("no negativo") }

mientras (i < 10) { i = i + 1 }

para fruta en ["manzana", "pera"] { mostrar(fruta) }

intentar { lanzar "fallo" } capturar (e) { mostrar(e) }
```

La recursión demasiado profunda no cierra el programa: da el error
capturable `"desbordamiento de pila: recursión demasiado profunda"` (en el
hilo principal, más de 128.000 niveles en Linux; en los hilos de `tarea()`,
hasta 7 MiB de pila). `retornar` solo se permite dentro de una función.

---

## 5. Funciones ✅

```cfv
funcion factorial(n) {
    si (n <= 1) { retornar 1 }
    retornar n * factorial(n - 1)
}

funcion crear_sumador(base) {
    retornar funcion(valor) { retornar base + valor }   // closure
}
```

Las funciones del programa tienen prioridad sobre las integradas con el mismo
nombre.

Un parámetro con valor por defecto se puede omitir (`funcion f(x, y = 0)`);
omitir uno sin valor por defecto es un error al compilar (6.25).

---

## 6. Clases ✅ y RAII

### 6.1 Clases ✅

```cfv
clase Cuenta {
    sea saldo = 0
    funcion constructor(inicial) { esto.saldo = inicial }
    funcion depositar(monto) { esto.saldo = esto.saldo + monto }
}
```

Los métodos y el constructor aceptan valores por defecto, igual que las
funciones (6.25): con `funcion saludar(prefijo = "Hola")`, `c.saludar()` y
`c.saludar("Chao")` valen; con `funcion constructor(saldo = 0)`,
`Cuenta()` también. Llamar con argumentos de más, o de menos sin valor por
defecto, es un error.

### 6.2 `interfaz`, `abstracto` y `privado` ✅ (6.24)

```cfv
interfaz Forma {
    funcion area()
    funcion escalar(k)
}
clase Circulo implementa Forma {
    privado sea radio = 1
    funcion area() { retornar 3.14159 * esto.radio * esto.radio }
}
// error: la clase Circulo implementa Forma pero le falta el método escalar (1 parámetro)
```

- Una clase que `implementa` una interfaz (ella o un ancestro) tiene que
  definir cada método con la misma cantidad de parámetros; si no, error de
  compilación. Una interfaz puede `extiende` otras. Una clase `abstracto`
  puede dejar métodos sin definir (los exige la primera subclase que no lo
  es) y no se puede instanciar.
- `privado sea x` / `privado funcion f()`: solo el código de esa clase los
  usa. `objeto.x` desde fuera es un error de compilación si la clase del
  objeto se conoce (`sea c = Cuenta()`, `c: Cuenta`) y, si no, un error al
  ejecutar (`«saldo» es privado de la clase Cuenta`). `objeto["x"]` (la
  clave como dato) no se comprueba.

`claves(objeto)` no lista los campos privados, salvo dentro de la clase que
los declara (6.25).

Hasta la 6.23 `interfaz` y `privado` se leían pero no se exigían.

### 6.3 `destruir` (RAII), `mover` y `finalmente` ✅ (6.24)

```cfv
clase Archivo {
    sea descriptor = 0
    funcion constructor(ruta) { esto.descriptor = abrir(ruta) }
    funcion destruir() { cerrar(esto.descriptor) }   // se llama sola
}

funcion procesar() {
    sea log = Archivo("app.log")
    sea datos = Archivo("datos.bin")
    escribir(log, "inicio")
}   // ← datos.destruir() y después log.destruir(), en orden inverso
```

Una variable es **dueña** de su objeto cuando se declara con `sea x =
Clase(…)` o `sea x: Clase = …` y la clase (o un ancestro) tiene `destruir`.
Reglas:

- `destruir` corre al salir del bloque de la variable, en orden inverso de
  creación: por el final, con `retornar`, `romper` o `continuar`, y también
  si un error atraviesa el bloque (después el error sigue su camino). Las
  dueñas del nivel superior se destruyen al terminar el programa.
- Corre **una sola vez por objeto**, aunque dos variables lo compartan.
- `retornar x` entrega el objeto a quien llamó (no se destruye); `mover(x)`
  lo entrega a otra variable, a una lista o a una función y deja `x` en
  `nulo` (usar `x` después en el mismo bloque es un error de compilación).
  Lo que se mueve a algo que no es una dueña ya no se destruye solo.
- Asignarle otro objeto a una dueña destruye primero el que tenía.
- Un parámetro, un campo o un elemento de una lista no son dueños. Si un
  objeto sale del bloque por otra vía (se guarda en una lista sin `mover`,
  lo captura una función anónima), se destruye igual al salir: quien lo
  siga usando ve un objeto ya destruido (sus datos siguen ahí; no es un
  error de memoria).
- `salir()` termina el programa sin correr los `destruir` pendientes.

`intentar { … } finalmente { … }`: el bloque `finalmente` corre siempre
que se sale del `intentar` o de su `capturar`: al terminar, con un error,
y también con `retornar`, `romper` o `continuar` (hasta la 6.23 en esos
tres casos se saltaba).

Un error que nadie captura se informa donde ocurrió (con su pila de
llamadas) y después corren los `destruir` y `finalmente` pendientes.

---


### 6.4 Propiedad y préstamos 🧪 (6.27 y 6.28, vista previa con `--propiedad`)

Opcional hasta la 7.0. Con `--propiedad` (o `memoria = "propiedad"` en
`cforge.toml`) el compilador revisa dueños y préstamos; el diseño completo,
los límites de la vista previa y las mediciones están en
[`PROPIEDAD.md`](PROPIEDAD.md).

**Aprobado el 24 de diciembre de 2026, todavía sin programar** (entra en la
6.30; `PROPIEDAD.md` §18 y [`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md)): la
firma de cada función es el contrato (`x: T` presta para leer, `x: &mut T`
para modificar, `mover x: T` se lo queda; el retorno con `:`); cuando no se
puede saber de qué parámetro viene un préstamo retornado se escribe
`de x, y` (`from x, y`); una clase puede guardar préstamos; `destruir()` no
se llama a mano y `soltar(x)` cierra un objeto antes de tiempo; con
`--verificar-memoria` el programa se detiene si usa un objeto ya liberado.

```cfv
sea a = [1, 2, 3]
sea b = a                       // la lista se mueve a b: usar a es E0026
funcion poner(&mut l) { l.agregar(1) }
poner(&mut b)                   // prestar para modificar se marca en la llamada
sea t = tarea(mover funcion() { retornar longitud(b) })
para linea en lineas(texto) {   // cada línea es una vista, sin copiar
    mostrar(partes(linea, ",").siguiente())
}
mostrar("año nuevo"[0..3])      // vista de un texto o de una lista
sea c = ConstructorTexto()
c.agregar("total: ", 3)
mostrar(c.terminar())
```

- Marcas: `&x`, `&mut x`, `mover x`, `mover funcion`, `mut funcion`.
- Vistas: `x[a..b]`, `x[a..]`, `x[..b]`; los textos cuentan caracteres.
- Iteradores perezosos: `lineas`, `partes`, `caracteres`, `ventanas`,
  `trozos`; `.siguiente()` da el próximo o `nulo`, y `juntar` arma una lista.
- `ConstructorTexto` (`TextBuilder`), `compartido`, `celda`, `debil`,
  `ambito`.
- Errores: E0026 y E0036 a E0043 (`cforge explicar E0036`).
- Sacar un valor con su propiedad, sin copiar (6.30): `eliminar(l, i)` y
  `quitar_ultimo(l)` lo sacan de una lista; `sacar_clave(m, "k")` lo saca
  de un mapa (`nulo` si no está); `intercambiar(l, i, j)` cambia de lugar
  dos elementos. *(English: `eliminar`, `quitar_ultimo` and `sacar_clave`
  take a value out with its ownership; `intercambiar` swaps two elements.)*
- El revisor todavía tiene huecos: están contados, caso por caso, en
  [`AUDITORIA-REVISOR.md`](AUDITORIA-REVISOR.md). El recolector no se quita
  mientras quede uno.
- Sin `--propiedad`: las vistas de listas copian y `&mut` es un error.
- Desde la 6.28: `cforge check --propiedad --todos` da todos los errores
  con su arreglo; el revisor deduce qué devuelve cada función y usa los
  tipos declarados (`sea n: numero = f()`), y lo que queda sin saber se
  trata como un dueño (`--tolerante` lo deja sin seguir, como en la
  6.27); las funciones de la stdlib
  que modifican lo que reciben llevan `&mut`; y `cforge migrar --revisar`
  dice qué cambiar en un programa ([guía](guias/migrar-a-7.md)).

## 7. Módulos ✅

```cfv
// geometria.cfv
funcion area_circulo(r) { retornar 3.14159 * r * r }

// main.cfv
importar "geometria"          // busca geometria.cfv junto al archivo
importar "json"               // o en la biblioteca estándar
mostrar(area_circulo(2))
```

Orden de búsqueda: carpeta del archivo, `./stdlib`, `./cforge_modules`, la
stdlib junto al ejecutable, `~/.cforge/stdlib` y `CFORGE_STDLIB`. Cada módulo
se carga una sola vez.

**`importar "modulo" como alias` ✅ (6.25).** En ese archivo,
`alias.funcion(…)` llama a la función de ese módulo, con su nombre o sin el
prefijo del módulo:

```cfv
importar "json" como js
sea datos = js.parsear("[1, 2, 3]")     // json_parsear
mostrar(js.serializar(datos))           // json_serializar
```

Si el módulo no tiene esa función, es un error al compilar. Los nombres
siguen también en el espacio global (`json_parsear(…)` sigue valiendo):
todavía no hay módulos con nombres privados entre sí.

En el nivel superior, una variable global solo se usa después de su `sea`
(antes valía `nulo` en silencio); dentro de una función no se comprueba,
porque no se sabe cuándo se va a llamar.

---

## 8. Interoperabilidad con C ✅

```cfv
extern "libc"    funcion strlen(s: texto): largo
extern "libm"    funcion pow(base: numero, exp: numero): numero
extern "sqlite3" funcion sqlite3_libversion(): texto

mostrar(strlen("C-Forge"))          // 7
mostrar(pow(2, 10))                 // 1024
mostrar(sqlite3_libversion())       // 3.45.1
```

| Tipo C-Forge | Tipo C |
|---|---|
| `entero` / `int` | `int` |
| `largo` / `long` | `int64_t` |
| `numero` / `number` | `double` |
| `texto` / `string` | `const char*` (entrada) · `char*` copiado (salida) |
| `puntero` / `pointer` | `void*` |
| `booleano` / `bool` | `int` (0 / 1) |
| `vacio` / `void` | `void` |
| `float` / `float32` / `f32` | `float` (32 bits; desde la 6.23 — antes `float` era `double`) |
| una `extern estructura` | el struct, por valor |

Structs de C por valor (6.23):

```cfv
extern estructura Punto { x: double, y: double }
extern "geo" funcion punto_medio(a: Punto, b: Punto): Punto

sea m = punto_medio({"x": 0, "y": 0}, {"x": 4, "y": 2})
mostrar(m.x)                        // 2
```

Campos: `int8` / `entero8`, `int16`, `int32` / `entero`, `int64` / `largo`,
`uint8` / `byte`, `uint16`, `uint32`, `float`, `double` / `numero`,
`puntero` y `bool`, con la alineación de C. Se pasa un mapa u objeto con
esos campos y vuelve un mapa. Va en registros o en memoria según la ABI
(System V, Windows x64, AAPCS64 y RISC-V lp64d), de 1 a 64 bytes.

Variádicas: `...` marca dónde empiezan los argumentos variables (la
llamada declara sus tipos); `printf`, `sprintf`, `snprintf`, `fprintf` y
`scanf` se reconocen solas.

```cfv
extern "libc" funcion sprintf(buf: puntero, fmt: texto, ..., x: numero, n: entero): entero
```

- Usa la ABI de C de cada plataforma: System V AMD64 (Linux, macOS Intel),
  AAPCS64 (macOS Apple Silicon) y Microsoft x64 (Windows).
- `"libc"` y `"libm"` se resuelven solos; para otras librerías, nombre corto o
  ruta.
- Límites (generados desde `capabilities.json` por `site/generar.cfv`; no
  editar a mano):

<!-- limites:c-ffi -->
- Parámetros: sin límite práctico; los que no caben en registros (System V: 6 enteros y 8 decimales; AAPCS64: 8 y 8; Windows: 4) van por la pila.
- Structs de C por valor: de 1 a 64 bytes; campos escalares (enteros de 8 a 64 bits, `float`, `double`, punteros, `bool`), otros structs adentro y arreglos `tipo[n]`. Todavía no uniones dentro del struct (por puntero, sí).
- Callbacks de C (desde la 6.25.0): `c_callback(f)` da un puntero de C a una función con nombre del programa (hasta 4 parámetros enteros o punteros; devuelve un entero). Por ahora solo en x86-64 (Linux, macOS Intel y Windows x64); en ARM64 y RISC-V es un error al compilar. Solo la pueden llamar hilos de C-Forge (el principal o una tarea); un error lanzado adentro salta por encima de la función de C.
- Punteros de C entre hilos (desde la 6.25.0): un puntero que viene de `extern … : puntero` o de `c_reservar` no pasa a una tarea ni a un canal sin la marca `c_compartido(p)`. Se comprueba al compilar cuando el puntero está en una variable; guardado dentro de una lista, un mapa o un objeto no se detecta.
- Bibliotecas `--lib` y hilos (desde la 6.25.0): varios hilos del sistema corren dentro de la biblioteca a la vez si sus variables de nivel superior (y las de los módulos que importa) no se pueden modificar: números, textos, booleanos, `congelar(…)` o `protegido(…)`, sin reasignar. Si no, la biblioteca atiende de a un hilo (`CFORGE_LIB_INFORME=1` al compilar dice cuál de los dos casos es).
<!-- /limites -->

Structs anidados y arreglos por valor (6.25): un campo puede ser otra
`extern estructura` (declarada antes) o un arreglo `tipo[n]`, también de
structs. Se pasa un mapa con mapas y listas adentro, y así vuelve:

```cfv
extern estructura Punto { x: double, y: double }
extern estructura Segmento { a: Punto, b: Punto, pesos: double[2] }
extern "geo" funcion punto_en(s: Segmento): Punto

sea p = punto_en({"a": {"x": 0, "y": 0}, "b": {"x": 6, "y": 8}, "pesos": [0.75, 0.25]})
```

El struct se aplana campo por campo con los desplazamientos de C, y cada
ABI lo clasifica como manda (octetos de System V, HFA de AAPCS64,
aplanado de RISC-V, tamaño en Windows).

Callbacks (6.25): `c_callback(f)` da el puntero de C de una función con
nombre del programa. C la llama con hasta 4 enteros o punteros y recibe un
entero:

```cfv
extern "libc" funcion qsort(base: puntero, n: largo, tam: largo, cmp: puntero): vacio
funcion comparar(a, b) { retornar c_leer32(a, 0) - c_leer32(b, 0) }
qsort(datos, n, 4, c_callback(comparar))
```

Corre en el hilo que llamó a C (el principal o una tarea), con las reglas
de ese hilo; si la llama un hilo que no creó C-Forge, el programa termina
con un mensaje (para eso está `--lib`). Por ahora solo en x86-64 (Linux,
macOS Intel y Windows x64): en ARM64 y RISC-V es un error al compilar.

Punteros de C y hilos (6.25): un puntero que devolvió una función de C
(`extern … : puntero`) o `c_reservar` no pasa a una tarea ni a un canal sin
decirlo: `c_compartido(p)`. Sin la marca no compila:

```
puntero de C entre hilos: «db» viene de abrir() y pasa a otro hilo sin marca: muchas bibliotecas de C no aceptan el mismo puntero en dos hilos
  Qué hacer: si esa biblioteca lo permite, márcalo al pasarlo: c_compartido(db). Si no, crea el recurso dentro de la tarea
```

En Linux, un programa que usa `extern` crea sus tareas con
`pthread_create` (6.25): cada tarea tiene su propio bloque de libc y
`malloc`, `errno` y compañía funcionan desde varias tareas a la vez (antes
compartían el del hilo principal). RISC-V sigue con `clone`.

📐 Siguiente: `importar c "sqlite3.h"` lee la cabecera y declara las funciones
automáticamente; callbacks en ARM64; uniones.

📐 Puentes con JVM (JNI) y .NET (hosting API): fuera del núcleo, como paquetes
opcionales. El núcleo nunca depende de ellos (`docs/CORE-DIRECTION.md`).

### 8.1 FFI dinámico ✅ (6.0.4)

```cfv
sea h = c_biblioteca("libz.so.1")              // nulo si no está
sea version = c_simbolo(h, "zlibVersion")     // nulo si no existe
mostrar(c_texto(c_llamar(version)))           // 1.3
```

`c_llamar(f, …)` acepta hasta 10 enteros, punteros o textos (`const char*`)
y devuelve el entero o puntero de 64 bits del resultado.

### 8.2 C-Forge como biblioteca (.so, .dll, .dylib) ✅ (6.0.4 · 6.9 · 6.12)

```cfv
#[Exportar]
funcion saludar(nombre: texto): texto { retornar "Hola " + nombre }
```

`cforge build lib.cfv --lib -o libmate.so` (Linux x86-64), `-o mate.dll`
(Windows x64; también escribe `mate.def`, con el que `lib /def:mate.def`
crea la `.lib` de MSVC) o `-o libmate.dylib` (macOS ARM64, nombre de
instalación `@rpath/libmate.dylib`, firmada ad hoc) escribe la biblioteca y
`mate.h`, desde cualquier sistema. Tipos: `entero` → `int64_t`, `entero32` → `int32_t`,
`numero` → `double`, `texto` → `const char*`, `booleano` → `bool`, sin
resultado → `void`. La primera llamada ejecuta el código de nivel superior.
Cada hilo del sistema que entra recibe su propio contexto (pila de 8 MiB,
error y último resultado), anotado para el recolector, y fuera de la
biblioteca no frena al recolector. Un error devuelve 0 y su texto queda en
`mate_error()` del mismo hilo. Los textos devueltos valen hasta la
siguiente llamada de ese hilo.

**Varios hilos a la vez (6.25).** Las variables de nivel superior son de
toda la biblioteca. Si ninguna se puede modificar (cada una guarda un
número, un texto, un booleano, `nulo`, `congelar(…)`, `protegido(…)`, un
canal o un mutex, y no se reasigna; tampoco hay `estatico` en las
funciones), los hilos del sistema corren dentro de la biblioteca a la vez,
sin cerrojo: no comparten nada que se pueda modificar sin candado. Si hay
una lista, un mapa o un objeto sin congelar, o una variable reasignada, la
biblioteca atiende de a un hilo (como en la 6.24.2). `CFORGE_LIB_INFORME=1
cforge build … --lib` dice cuál de los dos casos es. Se admiten
llamadas anidadas (C → biblioteca → C → biblioteca). Las tres son
reubicables (ASLR): la `.so` desde la 6.14 (empieza en la dirección 0, su
código es relativo a rip y los punteros de sus datos llevan
`R_X86_64_RELATIVE`), la `.dll` desde la 6.9.1 (relativa a rip, con
`.reloc`) y la `.dylib`. Con `CFORGE_BASE_SO=0x…` al compilar, la `.so` se
arma como antes, en esa dirección fija. Desde la 6.15 también hay `.dll`
para Windows ARM64 (`--target windows-arm64`) y `.dylib` para macOS Intel
(`--target macos`); sin `--target`, la del equipo si es de ese sistema y, si
no, Windows x64 y macOS ARM64.

### 8.3 Otros lenguajes ✅ (6.0.4)

| Origen | Generar | Usar |
|---|---|---|
| Go | `cforge bindgen go:paquete[@versión]` o una ruta con `go.mod` | `importar "go:paquete"` |
| Zig | `cforge bindgen zig:archivo.zig` | `importar "zig:archivo"` |
| WebAssembly | `cforge bindgen wasm:lib.wasm` | `importar "wasm:lib"` |
| Lua / LuaJIT | — | `importar "lua"` |
| WASI | — | `importar "wasi"` → `wasi_ejecutar(datos, opciones)` |

- **Go:** go/parser lee las funciones y los métodos exportados; una capa cgo
  (`-buildmode=c-shared`) convierte `int*`, `float*`, `bool`, `string`,
  slices de números y de textos, structs (como objetos con
  `paquete_Tipo_liberar`), `error` (error capturable) y `panic`.
- **Zig:** `@typeInfo` lee las funciones `pub` y las de los structs `pub`;
  la capa (`export fn`) convierte enteros con verificación de rango,
  `f32/f64`, `bool`, `[]const u8`, slices de números y textos, structs por
  valor y por puntero, uniones de error (`!T`) y pasa `std.mem.Allocator`
  sola (`std.heap.c_allocator`). Los pánicos de Zig terminan el programa.
- **Lua:** `lua_nuevo`, `lua_ejecutar`, `lua_archivo`, `lua_llamar`,
  `lua_fijar`, `lua_obtener`, `lua_cerrar`; la biblioteca se busca sola o con
  `$CFORGE_LUA`.
- **WebAssembly:** intérprete propio (`huesped`) con la memoria en un búfer
  de bytes; WASI preview 1: argumentos, entorno, stdout/stderr, stdin, reloj,
  aleatorios y `proc_exit`, sin acceso a archivos.

---

## 9. Concurrencia

### 9.1 Tareas ✅ 🧪

```cfv
sea t = tarea(funcion() { retornar 20 + 22 })
mostrar(esperar(t))          // 42
```

### 9.2 `async` / `await` ✅ (5.0)

```cfv
async funcion cuadrado(x) { retornar x * x }
async funcion suma(lista) {
    sea tareas = []
    para v en lista { tareas.agregar(cuadrado(v)) }   // corren en paralelo
    sea total = 0
    para t en tareas { total = total + await t }
    retornar total
}
mostrar(await suma([1, 2, 3]))
```

En español: `asincrona funcion` y `aguardar`. Llamar a una función `async`
devuelve una tarea (9.1) que corre en su propio hilo nativo; `await` la
espera, entrega su resultado y relanza su error si falló (un valor que no es
tarea pasa tal cual). En WebAssembly las tareas corren de forma síncrona al
crearse (sin hilos todavía), con el mismo resultado.

---

### 9.3 Hilos sin carreras de datos ✅ (6.25)

Las tareas corren en paralelo, cada una en su hilo. Para que dos hilos nunca
lean y modifiquen lo mismo a la vez, **a otro hilo solo cruza**:

- un valor simple (número, texto, booleano, nulo), un canal o un protegido;
- un dato **congelado**: `congelar(x)`;
- una **copia**: lo que se envía por un canal;
- lo que va dentro de **`protegido(x)`**.

Cualquier otra cosa (una lista, un mapa, un objeto, un búfer de bytes o una
función que los captura) es un error: al compilar cuando se ve en el código,
y siempre al ejecutar.

```cfv
sea precios = congelar({"pan": 900, "leche": 1200})      // de solo lectura, para todos
sea total = protegido(0)                                    // se modifica con el candado
sea tareas = []
para producto en ["pan", "leche"] {
    tareas.agregar(tarea(funcion() {
        con_bloqueo(total, funcion(v) { retornar v + precios[producto] })
    }))
}
para t en tareas { esperar(t) }
mostrar(valor_protegido(total))                             // 2100
```

**`congelar(x)`** deja `x` de solo lectura para siempre, en profundidad:
todo lo que alcanza (listas dentro de mapas, objetos, las variables que
captura una función) queda congelado. Devuelve `x`. Modificarlo es un error
que dice dónde fue la escritura y dónde se congeló:

```
no se puede modificar un dato congelado (escritura en app.cfv:14; congelado en app.cfv:3)
```

`congelado(x)` dice si un valor se puede compartir tal cual; `copiar(x)`
entrega una copia en profundidad que sí se puede modificar.

**Una tarea trabaja con lo suyo.** La función de una tarea lleva su propia
copia de las variables que captura (cada una tiene que poder cruzar) y no
puede asignarlas: el resultado se devuelve con `retornar` y se recibe con
`esperar`. Lo que la tarea crea es suyo; cuando termina, su resultado pasa a
quien la espera.

```
la tarea de app.cfv:9 usa «datos» (creada en app.cfv:4), que es una lista sin congelar:
dos hilos no pueden compartirla así. Usa congelar(datos) para leerla desde varios hilos,
protegido(datos) para modificarla, o pásala por un canal
```

**Canales.** `canal_enviar(c, v)` envía lo congelado y lo simple tal cual, y
todo lo demás como copia en profundidad: quien envía sigue con el suyo.

**`protegido(x)`** guarda un valor con su candado. El valor vive aparte:

- `con_bloqueo(p, f)` llama `f(valor)` con el candado tomado y devuelve lo
  que devuelve `f`;
- lo que entra (el valor inicial, lo que se guarda dentro) y lo que sale (lo
  que devuelve `f`, lo que `f` guarda en una variable o en una lista de
  fuera) es una copia, salvo lo simple y lo congelado: ninguna referencia a
  lo de adentro queda fuera del candado;
- si el valor es simple o está congelado y `f` devuelve algo distinto de
  `nulo`, ese es el nuevo valor (`funcion(v) { retornar v + 1 }`); una
  lista, un mapa o un objeto se modifican dentro de `f`;
- `valor_protegido(p)` entrega una copia del valor y `fijar_protegido(p, v)`
  lo reemplaza.

**Variables globales.** El código de nivel superior corre en el hilo
principal. Una tarea solo puede leer una global que el programa no reasigna
y que guarda un valor simple, congelado o un protegido; nunca puede
asignarla. Una global que cambia y que usan las tareas va en `protegido`.

**Búferes de bytes.** Un texto no se modifica; un búfer (`bytes_ceros(n)`,
`bytes_bufer(n)`, `bytes_copia(t)`) sí, y por eso cruza como una lista:
congelado, copiado o en protegido. Con hilos en marcha, `bytes_fijar` y
compañía solo aceptan búferes.

**`paralelo(f, lista)`** reparte la lista entre 8 hilos: cada elemento tiene
que poder cruzar y cada hilo devuelve su parte.

**Al compilar** se rechaza lo que se ve en el código de `tarea`, `hilo`,
`paralelo` y las funciones `async`:

- una tarea que modifica algo de fuera (una variable, una lista, un alias);
- una función guardada en una variable que hace lo mismo y se lanza después;
- una tarea que llama a un método que modifica su objeto (`esto.campo = …`)
  sobre un objeto de fuera;
- quien lanza la tarea y modifica lo que ella usa antes de `esperar`;
- una función con nombre que corre en otro hilo y modifica una global,
  directamente o a través de las funciones que llama.
- una tarea que lee, directo o a través de las funciones que llama, una
  global que el programa reasigna, o una global con una lista, un mapa o un
  objeto recién creado y sin congelar;
- una tarea que usa una variable local de quien la lanza con una lista, un
  mapa o un objeto sin congelar, y `paralelo(f, [a, b])` con variables así;
- `agregar`, `quitar_ultimo` y compañía, o un método que modifica su
  objeto, sobre algo que cuelga de una variable de fuera
  (`agregar(base["filas"], x)`, `base["p"][0].mover(1)`);
- modificar a mano una tarea guardada (`t["resultado"] = …`).

De los 12 casos prohibidos que ataca el motor de hilos de Fuzz Lab, escritos
directo en la tarea y a través de una función con nombre (24 programas,
`tests/carreras`), el compilador frena 21 (87 %); los otros 3 pasan el dato
por un parámetro y los frena la ejecución. `make carreras-check` comprueba
que ninguno pase sin error.

Lo que el compilador no ve (una función que llega por una lista, un
parámetro, un resultado) lo frena la ejecución con los mismos mensajes. El
mapa de bits que lo sostiene está en `docs/CABECERA.md`.

**Bibliotecas (`--lib`).** Un solo hilo del sistema a la vez dentro de la
biblioteca, como en la 6.24.2.

**Límites.** `borrar_texto(t)` borra un secreto en su lugar aunque otro hilo
lo tenga: es su trabajo. Un `puntero` cruza como número: lo que hay detrás
es de C y lo cuida quien lo usa.

## 10. Ejecución en tiempo de compilación (`comptime`) ✅

Ver §3.3b: `comptime(expr)` y `comptime { … }` se ejecutan al compilar y
quedan como literales; los genéricos `comptime T` se verifican en cada
llamada.

### 10.1 WebAssembly (`--target wasm`) ✅ (6.22)

> Hasta la 6.21 era experimental. Desde la 6.22 las funciones que entran al
> modo turbo se compilan a funciones wasm reales y quedan a 0,9–1,6× de Rust
> wasm en `benchmarks/wasm_js` (CI). El código con listas, decimales u
> objetos todavía corre en la máquina emulada y es más lento; no hay hilos
> reales ni `extern` de C. `cforge bindgen wasm:` (cargar un `.wasm` desde
> C-Forge, § interoperabilidad) sigue experimental.

```sh
cforge build app.cfv --target wasm --release -o app   # app.wasm + app.mjs + app.d.ts
node app.mjs                                          # o en el navegador:
```

```js
import { iniciar } from "./app.mjs";
const cf = await iniciar({ js: { doble: (x) => x * 2 } });   // extern "js"
cf.llamar("mi_funcion", 3);                                  // C-Forge desde JS
```

- El mismo compilador y la misma capa `gen.cfv`: `gen_wasm.cfv` emula la
  máquina virtual en wasm (registros en locales, pila y marcos en la memoria
  lineal, un bloque por etiqueta). El recolector de
  basura, `intentar`/`capturar` y los punteros a funciones funcionan igual.
- `extern "js" funcion f(x: numero): texto` importa funciones de JavaScript
- `extern "npm:paquete" funcion f(...)` importa la función de un paquete npm
  (Node.js: `node_modules`; navegador: empaquetador o esm.sh); `como
  "default"` toma la exportación por defecto.
  (números, enteros, booleanos y textos se convierten solos).
- `importar "navegador"`: DOM, eventos, `nav_animar` (requestAnimationFrame),
  lienzo 2D y `nav_particulas` (miles de partículas con WebGL2).
- `cociente(a, b)` (división entera) y `bits_y/bits_o/bits_xo` se compilan
  en línea: con ellos la física en enteros no crea objetos.
- `tarea()` corre completa al lanzarse (no hay hilos); `extern` de C no
  existe en el navegador (si un módulo de la stdlib declara uno, solo falla
  cuando se llama).
- Modo turbo en wasm (6.22): las funciones que el modo turbo nativo
  acepta (mismo analizador e inferencia) con enteros, booleanas como
  condición y textos o `bytes` leídos con `byte_en` y `longitud` se
  compilan a funciones wasm propias: parámetros y locales `i64`, `block` /
  `loop` / `if`, llamadas directas entre ellas y `retornar f(…) + x` como
  ciclo con acumulador. Si algo no se puede hacer igual (desborde de 64
  bits, división no exacta o por cero, índice fuera del texto, más de 3000
  llamadas anidadas) la llamada se repite con la forma dinámica. Una
  `#[Exportar]` de solo enteros se llama directo desde JavaScript
  (`tbj_nombre`, con números de JavaScript); con otros argumentos o un
  resultado de más de 2^53, por el puente de siempre.
- El resto del código va en funciones wasm de 2048 bloques unidas por un
  trampolín; los saltos hacia adelante dentro de la misma función van
  directos y cada 5000 vueltas se vuelve al trampolín para que V8 cambie a
  la versión optimizada.
- `nav_mostrar_lienzo("#id", lienzo)` pinta en un `<canvas>` un lienzo de
  `graficos.cfv` (2D, 3D por software, texto TrueType). Ejemplo:
  `ejemplos/web/cubo3d`.
- Probado: la suite del lenguaje (menos extern C) y las de gráficos y juego
  dan la misma salida que en nativo, y cada `.wasm` pasa la validación de
  WebAssembly en CI (`tests/wasm/validar.mjs`).

#### Funciones `#[Exportar]` desde JavaScript y TypeScript (6.16)

```sh
cforge build lib.cfv --wasm --release -o app        # = --target wasm
cforge build lib.cfv --npm --release -o mi-paquete  # paquete npm
```

```cfv
#[Exportar]
funcion huella(datos: bytes): texto { retornar hex_de_bytes(sha256_bytes(datos)) }
```

```ts
import { iniciar, ErrorCForge } from "mi-paquete";
const cf = await iniciar();
cf.huella(new Uint8Array([1, 2, 3]));   // string, con tipos en index.d.mts
```

- Cada función `#[Exportar]` del archivo principal queda como método de lo
  que devuelve `iniciar()`, con sus tipos en el `.d.mts`:

  | C-Forge | JavaScript (argumento) | JavaScript (resultado) |
  |---|---|---|
  | `entero` | `number` entero o `bigint` (±2⁶²) | `number` |
  | `numero` | `number` | `number` |
  | `texto` | `string` (UTF-8) | `string` |
  | `bytes` | `Uint8Array`, `ArrayBuffer` o `number[]` | `Uint8Array` (copia) |
  | `booleano` | `boolean` | `boolean` |
  | sin resultado / `nulo` | — | `undefined` |

- `lanzar` o un error del lenguaje dentro de la función llegan como
  `ErrorCForge` con el mismo mensaje; un argumento del tipo equivocado da
  `TypeError` (o `RangeError`) antes de entrar a C-Forge.
- Los textos y bytes se copian a valores del lenguaje al entrar (el
  recolector los ve como cualquier otro) y el resultado se copia al salir:
  la memoria del módulo no queda referenciada desde JavaScript.
- `--npm` deja en la carpeta `texto.wasm`, `index.mjs` (el cargador),
  `index.d.mts` y un `package.json` (`"type": "module"`, `exports` con
  tipos) que no se pisa si ya existe. `--wasm` deja además `app.d.mts`
  junto a `app.d.ts`.
- Límites: una llamada a la vez (una externa de JavaScript no puede volver a
  llamar a una exportada mientras corre otra); `entero` de hasta 62 bits;
  cada llamada por el puente cuesta ~0,3 µs más que una función de
  JavaScript (una de solo enteros del modo turbo, ~0,01 µs).
- Ejemplos: `ejemplos/typescript` (Node.js y navegador). Pruebas:
  `tests/js` (Node.js y Chromium). Rendimiento comparado con JavaScript y
  Rust: `benchmarks/wasm_js`.

### 10.2 Índices opcionales con `??` ✅ (4.4)

`m["clave"] ?? defecto` da `defecto` si la clave no existe (o si el índice
de una lista está fuera de rango, o el contenedor es `nulo`). Sin `??`, una
clave ausente sigue siendo un error.

## 11. Biblioteca estándar

| Módulo | Estado |
|---|---|
| `lista`, `mapa`, `colecciones`, `algoritmos`, `texto`, `matematica`, `numero`, `json`, `fecha`, `regex`, `base64`, `io`, `errores`, `aleatorio` | ✅ |
| `crypto` (§11.1), `db`, `sqlite`, `postgres`, `mysql` (§11.2) | ✅ |
| `imagen`, `graficos`, `fuente`, `modelo`, `juego`, `fisica2d`, `fisica3d`, `audio`, `colision`, `input`, `particulas`, `sdl`, `gl` (§11.3) | ✅ |
| `navegador` (§10.1) | ✅ |
| `red`, `web`, `auth`, `redis` | 🧪 |

### 11.1 Criptografía ✅ (4.4)

Todo en C-Forge (`runtime/cripto.cfv`), sin OpenSSL ni libsodium, y probado
con los vectores oficiales (`tests/cfv/30_cripto.cfv`):

- Resúmenes: SHA-256/384/512, BLAKE2b, BLAKE3 (también con clave y
  `blake3_derivar`). MAC y derivación: HMAC, HKDF, PBKDF2.
- Cifrado autenticado: ChaCha20-Poly1305, XChaCha20-Poly1305, AES-256-GCM.
- Curvas: X25519 (intercambio) y Ed25519 (firmas, con verificación de S < L).
- Contraseñas: Argon2id (RFC 9106) en formato PHC; RSA-OAEP para cifrar con
  claves públicas PEM.
- `comparar_seguro` (tiempo constante), `borrar_texto` (borra secretos).
- API segura (`stdlib/crypto.cfv`): `crypto_cerrar(texto, clave)` /
  `crypto_abrir(caja, clave)` generan el nonce solos, `crypto_hash_contrasena` /
  `crypto_verificar_contrasena`, `crypto_firmar`, `crypto_secreto_compartido`
  y JWT HS256 con comprobación de `exp`.
- Falta una auditoría externa antes de usarlo para banca o datos regulados.

### 11.2 Bases de datos ✅ (4.4)

- SQLite: sentencias preparadas en caché, parámetros `?`, `?1` y `:nombre`,
  BLOB (`db_blob`), `db_cada`, `db_primera`, `db_valor`, transacciones
  anidadas (`db_transaccion_con`, con SAVEPOINT), pool (`db_pool`,
  `db_pool_usar`), WAL y claves foráneas activas. Los nombres de tablas y
  columnas de `db.cfv` se validan (sin inyección por identificadores).
- PostgreSQL (SCRAM-SHA-256) y MySQL 8 / MariaDB (incluida la autenticación
  completa de `caching_sha2_password` con RSA) sin bibliotecas de C.

### 11.3 Gráficos, juegos y audio ✅ (4.4)

Todo en C-Forge (`runtime/medios.cfv` y la stdlib), sin SDL_image, SDL_ttf,
stb ni FreeType; el resultado es igual bit a bit en Linux, macOS, Windows y
WebAssembly (`tests/graficos`, `tests/juego`):

- `imagen`: PNG (todos los tipos, 1–16 bits, paleta, tRNS, Adam7; también
  escribe), JPEG baseline y progresivo (submuestreo, gris, CMYK), BMP;
  `zlib_comprimir`, `gzip_comprimir`, `crc32`.
- `graficos`: lienzo RGBA con antialiasing (rectángulos, círculos, líneas,
  polígonos), imágenes escaladas, y 3D por software: mallas, `camara3d`, luz,
  texturas con corrección de perspectiva, z-buffer y recorte cercano.
- `fuente`: TrueType (cmap 4 y 12, glifos compuestos, kern) y una fuente de
  mapa de bits incorporada. `modelo`: cubo, esfera, plano, cilindro y OBJ.
- `fisica2d`: círculos y polígonos convexos que rotan, SAT con recorte de
  aristas, impulsos con fricción y rebote, raycast. `fisica3d`: esferas,
  cajas alineadas y planos.
- `audio`: WAV, tonos, mezclador (volumen, paneo, tono, bucles, fundidos) y
  salida real por SDL2. `juego`: ventana SDL, lienzo y texto como texturas.
- `gl`: OpenGL 3.3 con texturas y modelos iluminados (`gl_dibujar_modelo`).
- Fuera de alcance por ahora: JPEG aritmético, fuentes OTF/CFF, GPOS,
  OGG/MP3 y rotación de cajas en física 3D.

---

## 12. Herramientas

| Comando | Estado |
|---|---|
| `cforge archivo.cfv`, `run`, `repl`, `check`, `test`, `fmt`, `new`, `init`, `doctor` | ✅ |
| `cforge build archivo.cfv -o app` (compilador 100 % C-Forge, sin gcc ni clang) | ✅ |
| `cforge add usuario/repo[@v1.2.3 \| @^1.2.0 \| @~1.2.0]`, `cforge.toml` y `cforge.lock` con SHA-256 del árbol | ✅ (5.0) |
| `cforge test archivo.cfv --coverage` (cobertura de líneas) | ✅ (5.0) |
| `cforge doc archivo\|carpeta [-o x.md\|x.html]` (desde los comentarios `///`) | ✅ (5.0) |
| LSP completo (diagnósticos, autocompletado, ir a definición) | ✅ |
| `cforge build -g` (DWARF, símbolos y CFI) y `cforge depurar archivo.cfv` (gdb/lldb) en Linux x86-64 y ARM64 | ✅ (6.0) |

### 12.a `cforge revisar` — el linter 🟡 (6.25)

```sh
cforge revisar archivo.cfv|carpeta … [--arreglar] [--idioma es|en]    # también: cforge lint … --fix --lang en
```

Busca errores probables que el compilador deja pasar, sin ejecutar el
programa. Sale con código 1 si queda algún aviso (sirve en CI).

| Regla (en inglés) | Qué avisa | `--arreglar` |
|---|---|---|
| `variable-sin-usar` (`unused-variable`) | una variable de una función que nadie lee (las que empiezan con `_` no) | |
| `parametro-pisado` (`shadowed-parameter`) | `sea x` dentro de una función que ya recibe `x` | |
| `codigo-inalcanzable` (`unreachable-code`) | una sentencia después de `retornar`, `romper` o `continuar` | |
| `capturar-vacio` (`empty-catch`) | `capturar (e) { }` sin nada (con un comentario adentro no avisa) | |
| `comparacion-consigo` (`self-comparison`) | `x == x`, `x < x`… (`x != x` no: así se pregunta por NaN) | |
| `condicion-constante` (`constant-condition`) | `si (verdadero)`, `si (falso)`, `mientras (falso)` | |
| `asignacion-a-si-misma` (`self-assignment`) | la línea `x = x` | borra la línea |
| `importar-repetido` (`duplicate-import`) | el mismo `importar` dos veces | borra la línea |
| `punto-y-coma` (`semicolon`) | `;` al final de la línea | lo quita |
| `espacios-finales` (`trailing-whitespace`) | espacios al final de la línea | los quita |

Una línea con `// revisar: ignorar` (o `// lint: ignore`) no se informa.
Límites: trabaja sobre los tokens de cada archivo, sin tipos ni análisis
entre archivos; no hay archivo de configuración para apagar reglas ni
integración con el LSP todavía.

### 12.b `cforge perfilar` — el profiler 🟡 (6.25, Linux x86-64)

```sh
cforge perfilar programa.cfv [argumentos]      # también: cforge profile
```

Corre el programa y, al terminar (también con `salir()` o con un error),
escribe en la salida de errores cuánto tiempo de CPU se fue en cada función
y cuánta memoria se reservó mientras corría:

```
── cforge perfilar: 1527 ms de CPU en 1548 ms de reloj · 386 muestras ──
   propio    total   memoria   función
   83,6 %   83,6 %  0 KiB     es_primo
   11,6 %   11,6 %  250 MiB   armar_textos
    2,3 %   86,0 %  32 MiB    contar_primos
```

Es un muestreo: un temporizador de CPU del proceso interrumpe al programa
(cada 1 a 4 ms según el kernel) y anota qué función corría (`propio`) y
cuáles la llamaron (`total`, hasta 7 niveles). No cambia el código del
programa y su costo no se alcanza a medir (menos de 5 %). Límites: solo
Linux x86-64; la memoria es aproximada (lo reservado entre dos muestras se
anota a la función que corría en la segunda); una función que dura menos
que el intervalo puede no aparecer; sin gráfico de llamas ni archivo de
salida.

### 12.0 Errores con ubicación ✅ (6.24)

**Al compilar:** archivo, línea y columna, la línea de código con `^` bajo
el lugar exacto y, si hay un nombre parecido, la sugerencia.

```
[C-Forge] cuentas.cfv:3:13: variable desconocida totl
    3 |     mostrar(totl)
      |             ^^^^ ¿quisiste decir «total»?
```

**Al ejecutar:** el mensaje y la pila de llamadas (función, archivo y
línea), en todos los ejecutables (también `--release`), sin costo mientras
no hay error: es una tabla en los datos del programa (unos 10 KB más en un
"hola" de `--release`).

```
[C-Forge] división por cero
    en dividir (calc.cfv:3)
    en promedio (calc.cfv:8)
    en <principal> (calc.cfv:13)
```

- Los mensajes dicen qué pasó con los datos del caso: `índice 7 fuera de
  rango: la lista tiene 2 elementos (índices 0 a 1)`, `clave inexistente
  «nombr»; ¿quisiste decir «nombre»?`, `no se puede llamar al método «f»: el
  valor es nulo`.
- Con recursión sin fin se muestran los 10 marcos de arriba, cuántos hay
  en medio y los 2 de abajo.
- Un fallo de memoria dentro de una función de C (`extern`) ya no es un
  "Segmentation fault" mudo: `fallo de memoria (SIGSEGV): acceso a memoria
  inválida dentro de una función de C (extern)` y la pila de C-Forge que la
  llamó. El proceso termina igual que antes (misma señal o código).
- En un programa escrito en inglés los errores salen en inglés (`division
  by zero`, `at divide (calc.cfv:3)`); al compilar, `CFORGE_IDIOMA=en` o
  `es` lo fija.
- Límites: en WebAssembly no hay pila de llamadas (solo el mensaje); las
  funciones turbo no aparecen como marcos propios; `e` en `capturar (e)`
  sigue siendo el mensaje en español.

### 12.1 Depuración ✅ (6.0)

`cforge build -g archivo.cfv` agrega al ejecutable (Linux x86-64, ARM64 y
RISC-V; macOS Intel y Apple Silicon; Windows x64 y ARM64)
la tabla de líneas, las funciones con sus parámetros y variables, el marco de
cada función (para la pila de llamadas) y un script de gdb que muestra los
valores como C-Forge los imprime (`Forma.Circulo(2)`, `["a", "b"]`,
`{"x": 1.5}`). Con `-g` no se usa el modo turbo, para que cada línea tenga su
propio código. `cforge depurar archivo.cfv [args]` compila así y abre gdb (o
lldb, con su script) listo para `break funcion`, `break archivo.cfv:12`,
`next`, `step`, `bt`, `info locals` y `print`. En VS Code, la extensión
agrega puntos de parada en los `.cfv` y la configuración **C-Forge: depurar
archivo** (usa gdb a través de la extensión C/C++).

---

### 12.2 Plataformas nuevas ✅ (6.0)

- `--target linux-riscv64`: backend RISC-V 64 propio (RV64IMAFD, sin
  instrucciones comprimidas). Pasa las pruebas en qemu y `cforge` se compila
  a sí mismo en RISC-V con el mismo resultado byte por byte. Con `extern`
  de C (ABI lp64d; las variádicas reciben los decimales en registros
  enteros) e información de depuración (`-g`). Sin modo turbo todavía.
- `--target android-arm64` / `android-x64`: ejecutables de consola estáticos
  (adb shell, Termux); los temporales van a `TMPDIR` o `/data/local/tmp`.
  Sin empaquetado como APK.
- `--target windows-arm64`: PE32+ ARM64 reubicable (ASLR) con el backend
  AArch64; se prueba en CI en Windows 11 ARM.
- Los ejecutables de Linux separan el código (lectura y ejecución) de los
  datos (lectura y escritura).

## 13. Camino al compilador 100 % C-Forge

✅ **Cumplido.** `cforge` es un compilador escrito en C-Forge que emite código
máquina directo (x86-64 y AArch64) y se compila a sí mismo. El intérprete en
C++ (`cforgev.cpp`) y el Stage 0 en C++ se retiraron del repositorio: la
semilla `bootstrap/semilla/cforge-linux-x64` es el punto de partida (ver
`docs/BOOTSTRAP.md`), como Go se compila con Go.

Estado del núcleo nativo (`bootstrap/`):

- ✅ Frontend escrito en `.cfv` que se compila a sí mismo (Stage 2 = Stage 3).
- ✅ Backends directos ELF x64, Mach-O ARM64 y PE x64 para el subconjunto Core:
  variables, aritmética, condiciones, ciclos, funciones, listas y textos de
  tamaño conocido, objetos, métodos, interfaces, módulos, excepciones,
  ownership y RAII.

Lo que falta en los backends directos para compilar el propio compilador:

1. **Valores dinámicos en tiempo de ejecución:** listas y textos que crecen
   (`agregar`, concatenación en ciclos) y mapas con claves no conocidas al
   compilar.
2. **Montículo (heap) propio:** asignador sobre `mmap` / `VirtualAlloc`, sin
   libc.
3. **Llamadas a funciones con recursión profunda** y objetos que viven más allá
   del ámbito que los creó.
4. **Entrada/salida por llamadas al sistema:** leer y escribir archivos y
   argumentos del programa.
5. **Formato de números decimales** (`a_texto(3.5)`).
6. **Despacho de métodos por nombre** y `cualquiera` en tiempo de ejecución.

### Avance: backend nativo con runtime propio (Linux x86-64) ✅

`bootstrap/nativo/x64_nativo.cfv` es un backend nuevo, escrito en C-Forge, que
genera ELF estáticos **sin libc, sin enlazador y sin ensamblador**. A diferencia
de los backends Core anteriores, tiene marcos de pila por función (recursión
real) y un runtime escrito en C-Forge sobre intrínsecos mínimos:

| Archivo | Contenido |
|---|---|
| `runtime/sys_linux.cfv` | Única capa que conoce el sistema: `read`, `write`, `open`, `close`, `mmap`, `munmap`, `exit`, argumentos. Portar = escribir `sys_macos.cfv` / `sys_windows.cfv`. |
| `runtime/mem.cfv` | Asignador propio: arenas de 64 MiB con `mmap` + listas libres por clase (16 B – 32 KiB); bloques grandes con `mmap`/`munmap` directo. |
| `runtime/str.cfv` | Textos que crecen, concatenación, rebanado, comparación, enteros → texto. |
| `runtime/vec.cfv` | Listas dinámicas con verificación de límites. |
| `runtime/io.cfv` | `mostrar`, lectura y escritura de archivos, argumentos. |
| `runtime/f64.cfv` | Decimales → texto. |

Intrínsecos del dialecto nativo: `__syscall`, `__cargar64`, `__cargar8`,
`__guardar64`, `__guardar8`, `__y_bits`, `__o_bits`, `__xo_bits`,
`__desplazar_izq`, `__desplazar_der`, `__globales`, `__argc`, `__argv`,
`__f64_desde_entero`, `__f64_a_entero`, `__f64_suma`, `__f64_resta`,
`__f64_mul`, `__f64_div`, `__f64_menor`.

Primer hito de autoalojamiento: `tests/nativo/05_lexer.cfv` es el lexer de
C-Forge compilado por este backend; produce exactamente los mismos tokens que
el lexer Core sobre las fuentes del compilador (`make nativo-check`, en CI).

### Hito: compilador autoalojado (Linux x86-64) ✅

`bootstrap/nativo/cforge_self.cfv` es un compilador de una sola pasada escrito
en el dialecto nativo: el parser de descenso recursivo emite código x86-64
mientras lee los tokens, sin árbol de sintaxis, y empaqueta el ELF.

`make autoalojado-check` (en CI):

1. `x64_nativo` construye **Stage 1** a partir de `runtime/*.cfv`,
   `lexer.cfv` y `cforge_self.cfv`.
2. Stage 1 se compila a sí mismo → **Stage 2**, con entorno vacío.
3. Stage 2 se compila a sí mismo → **Stage 3**.
4. Stage 2 y Stage 3 son idénticos byte por byte (≈48 KB, estáticos, sin
   libc). Stage 3 vuelve a compilar y pasar todas las pruebas nativas.

Desde Stage 1 en adelante no interviene C++, libc, enlazador ni ensamblador.
C++ queda solo en Stage 0, el paso de arranque.

### Bloque 1: listas y mapas en el compilador autoalojado ✅

`cforge_self` compila ahora el lenguaje dinámico (`--dinamico`) con valores
etiquetados de 64 bits, igual que el intérprete:

| Valor | Representación |
|---|---|
| `nulo` | 0 |
| `falso` / `verdadero` | 2 / 4 |
| entero | n·2 + 1 (impar), rango [-2^62, 2^62) |
| entero grande | caja `[12][signo, n, cifras en base 10^9]` |
| texto, lista, mapa, flotante | caja `[tipo][dato]` |

- `runtime/map.cfv`: tabla hash FNV-1a con direccionamiento abierto,
  crecimiento ×2 con 2/3 de carga, lápidas para borrar.
- `runtime/dyn.cfv`: operadores, indexación, `para … en`, `mostrar`,
  `longitud`, `agregar`, `claves`, `tiene_clave`, `a_texto`, `a_numero`,
  `piso`, `lista_rango`, etc. Las claves se recorren en orden, como en el
  intérprete.
- Sintaxis nueva en el compilador: `[..]`, `{..}`, `x[i]`, `x[i][j] = v`,
  `x.metodo(..)`, `para x en c`, `romper`, `continuar`, `+= -= *= /= %=`,
  `sino si`, flotantes literales, `nulo` e `importar "modulo"`.

```sh
cforge-self -o prog --stdlib stdlib runtime/{sys_linux,mem,str,vec,io,f64,map}.cfv \
    --puente runtime/dyn.cfv --dinamico prog.cfv
```

Verificado en CI: `tests/nativo/06_colecciones.cfv` produce exactamente la
salida del intérprete, y `tests/cfv/03, 06, 10 y 16` (colecciones y sus
bibliotecas) pasan compiladas a ELF sin libc. Estado de la suite completa:
7 de 25 pruebas ya compilan nativas; el resto espera los bloques 2 a 4
(clases, closures, errores, `extern`, más funciones de la biblioteca).

### Bloque 2: clases, estructuras, métodos e inglés en el compilador autoalojado ✅

- `clase X [extiende P] [implementa I] { sea campo = v  funcion metodo(..) {..} }`,
  `estructura P { x: numero  y: numero }` (constructor posicional),
  `interfaz`, `abstracto`, `privado`/`publico`/`estatico`.
- Una instancia es un mapa con `"__clase"` (igual que el intérprete). Los
  campos se inicializan desde el padre hacia la clase hija; `Nombre(args)`
  llama a `constructor` propio o heredado.
- Métodos: despacho dinámico por la tabla de clases que el compilador deja en
  el ejecutable (`call rax`), subiendo por la cadena de herencia;
  `super.metodo(..)` se resuelve al compilar. Si el valor no es una instancia,
  `x.f(a)` equivale a `f(x, a)` (por ejemplo `lista.agregar(v)`).
- Asignación a campos e índices encadenados: `esto.a["k"].b = v`, también con
  `+= -= *= /= %=`.
- Palabras clave en inglés (`class`, `function`/`func`/`fn`, `let`/`var`, `if`,
  `else`, `for`, `in`, `return`, `true`, `false`, `null`, `this`/`self`, …) y
  nombres de funciones en inglés (`append`, `length`, `upper`, …). Si el
  programa está escrito mayormente en inglés, los valores se imprimen en
  inglés (`true`, `null`).
- Los errores de compilación indican `archivo.cfv:línea`.

### Bloque 3: funciones anónimas, globales y errores en el compilador autoalojado ✅

- `funcion(x) { ... }` como valor, con captura por referencia: si una función
  contiene funciones anónimas, sus variables viven en celdas del heap
  (`mem.cfv`) y los cierres las comparten. `sea f = funcion(..) { f(..) }`
  permite recursión. Las funciones con nombre también son valores.
- Las variables de nivel superior son globales visibles desde las funciones.
- `intentar { } capturar (e) { } finalmente { }` y `lanzar valor`: el runtime
  guarda `rsp`/`rbp`/destino y `lanzar` restaura ese marco. Los errores del
  lenguaje (división por cero, índice inválido, `afirmar`) se pueden capturar.
  `retornar`, `romper` y `continuar` cierran los bloques `intentar` abiertos.
  A diferencia del intérprete, `capturar` recibe el valor lanzado tal cual
  (no convertido a texto).
- `a ?? b`, argumentos faltantes = `nulo`, `runtime/lenguaje.cfv` (biblioteca
  del lenguaje en C-Forge: `mapear`, `filtrar`, `reducir`, `tarea`, `esperar`).

### Bloque 4A: biblioteca estándar nativa ✅ (24 de 25 pruebas)

- `runtime/biblioteca.cfv` (modo puente, sin libc): matemática con series
  propias (`seno`, `coseno`, `tangente`, `arcoseno`, `arccoseno`,
  `arcotangente`, `exponencial`, `logaritmo`, `potencia`, `raiz` con `sqrtsd`,
  `redondear`, `absoluto`, `minimo`, `maximo`, `aleatorio`), texto
  (`texto_reemplazar`, `texto_dividir`, `texto_unir`, `texto_recortar`,
  `subtexto`, `contiene`, `caracter`, UTF-8), Base64, URL, SHA-256 y MD5,
  archivos, tiempo con `clock_gettime` (UTC), `sys_info` con
  `sched_getaffinity`, rutas, `insertar`/`eliminar`.
- `runtime/lenguaje.cfv` (C-Forge completo): JSON (`json_serializar`,
  `json_bonito`, `json_parsear` con escapes `\u`, exponentes) y un motor de
  expresiones regulares con retroceso (clases, grupos, alternativas,
  cuantificadores `* + ? {m,n}`, anclas).
- Interpolación de textos `"Hola {nombre}"`, `si(c, a, b)` perezoso y números
  impresos como el intérprete (6 cifras significativas, `%g`).
- Los módulos importados se ejecutan antes que el archivo que los importa.
- Diferencias con el intérprete: `md5` da el MD5 real (el intérprete devolvía
  SHA-256) y `fecha_ahora` usa UTC.

### Bloque 4B: `extern` nativo con enlace dinámico ELF ✅ (25 de 25 pruebas)

`extern "libc" funcion strlen(s: texto): largo` hace que `cforge_self` genere
un ELF dinámico por sí mismo, sin `gcc` ni `ld`:

- encabezados `PT_INTERP` (`/lib64/ld-linux-x86-64.so.2`), `PT_LOAD` y
  `PT_DYNAMIC`; tablas `DT_NEEDED`, `.dynstr`, `.dynsym`, `.hash` y
  relocaciones `R_X86_64_GLOB_DAT` hacia una GOT, con `DT_BIND_NOW`;
- símbolos débiles: si un símbolo no existe, la declaración lanza un error
  capturable que lo nombra;
- envolturas con la ABI System V AMD64: enteros en `rdi rsi rdx rcx r8 r9`,
  flotantes en `xmm0`–`xmm7`, pila alineada a 16, `al` = registros vectoriales;
- tipos: `entero` (32 bits), `largo`/`puntero` (64), `numero` (double),
  `texto` (`char*`), `booleano`, `nulo`;
- `"libc"` → `libc.so.6`, `"libm"` → `libm.so.6`, `"sqlite3"` →
  `libsqlite3.so`, o una ruta `.so`.

Los programas sin `extern` siguen siendo estáticos y sin libc.

### Bloque 5: `cforge` 100 % C-Forge en Linux ✅

- `bootstrap/nativo/cforge_cli.cfv` es el comando `cforge` oficial en Linux
  x86-64: `cforge archivo.cfv`, `run`, `build [-o]`, `check`, `--version`.
  Compila a un ELF nativo y lo ejecuta (`fork` + `execve` + `wait4`). El
  runtime va incrustado (`embebido.cfv`, generado por `embeber.cfv`), así el
  binario (~236 KB, estático, sin libc) no depende de archivos externos; la
  biblioteca estándar se busca en `$CFORGE_STDLIB` o junto al ejecutable.
- Cadena: semilla → s1 → s2 → **s2 = s3** (`make cforge-nativo`).
- **Semilla** `bootstrap/semilla/cforge-linux-x64` (+ SHA-256): reconstruye
  `cforge` sin compiladores en el `PATH`; `make semilla-check` comprueba que
  reproduce exactamente al compilador actual.
- Releases: `cforge` nativo para Linux (x64, ARM64), Windows x64 y macOS
  (Apple Silicon, Intel). Desde 4.1 los 35 módulos de `stdlib/` cargan con el
  compilador nativo (red y HTTPS, SQLite, OpenGL 3.3, crypto, …).

**Cobertura actual del compilador nativo:** 25/25 pruebas de `tests/cfv`,
32/32 ejemplos del sitio y 22/22 programas de `ejemplos/`.

### Sprint 22/22: `ejemplos/` completo con el compilador nativo ✅

- **`extern` genérico:** cualquier biblioteca compartida (`"SDL2"`,
  `"sqlite3"`, `"ssl"`, una ruta `.so`), resuelta con `dlopen`/`dlsym` en el
  primer uso (búsqueda `lib<nombre>.so*` con `getdents64`). Si falta la
  biblioteca o el símbolo, el error es capturable. Declaraciones repetidas
  reutilizan la primera. Intrínseco `__ccall` para punteros a funciones C.
- **Concurrencia real:** `tarea(f)`/`hilo(f)` crean hilos con `clone` (pila
  propia de 8 MiB alineada, con su pila de manejadores de errores);
  `esperar(t[, ms])` usa `futex` sobre `CLONE_CHILD_CLEARTID` y relanza el
  error del hilo. `canal_nuevo/enviar/recibir/tam/cerrar` y
  `mutex_crear/bloquear/desbloquear` con `futex`. El asignador de memoria se
  protege con `xchg` atómico. El proceso termina con `exit_group`.
- **Servidor HTTP** (`servidor_http_escuchar/solicitud/responder/cerrar`)
  con syscalls de sockets; lee el cuerpo según `Content-Length`. Escucha solo
  en `127.0.0.1` salvo que se pida otra dirección
  (`servidor_http_escuchar_en("0.0.0.0", 8080)` o `CFORGE_HTTP_HOST`), no
  agrega CORS por su cuenta y `servidor_http_responder_con(id, estado, cuerpo,
  tipo, cabeceras)` envía cabeceras propias (rechaza saltos de línea).
  Atiende una solicitud a la vez por servidor: para producción expuesta a
  internet, `web_compartir` (un servidor por hilo) y un proxy inverso (nginx
  o Caddy) delante. Ver `docs/guias/servidor-web.md`.
- **SDL2** (`runtime/sdl.cfv`, escrito en C-Forge sobre `extern`): se incluye
  solo si el programa usa `sdl_`; SDL2_ttf/SDL2_image opcionales.
- **Sintaxis:** `x?.campo`, ternario `c ? a : b`, `expr?` (propaga un
  Resultado con error u Opción vacía), genéricos `<T>` en clases, funciones,
  tipos e instancias, parámetros por defecto y variádicos (`...resto`),
  `inseguro { }` con punteros `@x`, `*(p + i)` verificados, atributos
  `#[Ruta("/r", "POST")]` con `rutas_compiladas()`, `.longitud`,
  importaciones relativas al archivo que importa.
- Verificación sin el intérprete: `tests/nativo/ejemplos.sh` compara con
  `ejemplos/salidas/` (generadas con el intérprete de referencia), prueba el
  servidor con `curl` y el ciclo de SDL.

### Windows x86-64 (PE64) 100 % C-Forge ✅

- `cforge build archivo.cfv --target windows` (o `-o x.exe --target windows`
  en el modo de bajo nivel) genera ejecutables PE32+ x86-64 desde cualquier
  plataforma: una sección RWX con código, datos y la tabla de importaciones
  (IAT de `kernel32.dll`, `ws2_32.dll`), ImageBase fija sin relocaciones.
- `__winapi("dll", "Función", args…)`: llamadas con la ABI x64 de Windows
  (rcx/rdx/r8/r9, 32 bytes de sombra, pila alineada).
- `runtime/sys_windows.cfv` (archivos, memoria con `VirtualAlloc`,
  argumentos de `GetCommandLineA`, procesos con `CreateProcessA`, entorno) y
  `runtime/sys_windows_ext.cfv` (tiempo, `Sleep`, directorios, hilos con
  `CreateThread` y un trampolín que cambia a la pila propia del hilo, red con
  Winsock, `LoadLibraryA`/`GetProcAddress`). `extern` usa la ABI de Windows;
  `"libc"`/`"libm"` → `msvcrt.dll`, `"SDL2"` → `SDL2.dll`.
- El runtime y la biblioteca acceden al sistema solo mediante funciones
  `sys_*` (`sys_linux*.cfv` / `sys_windows*.cfv`), elegidas por plataforma.
- CI en Windows real (`windows-nativo.yml`): `cforge.exe` se compila a sí
  mismo y **Stage 2 = Stage 3 = el `.exe` compilado de forma cruzada desde
  Linux**, byte por byte; 25/25 `tests/cfv`, 32/32 ejemplos del sitio y
  22/22 `ejemplos/` (servidor HTTP con Winsock, SDL2).

### macOS x86-64 (Mach-O) 100 % C-Forge ✅

- `cforge build archivo.cfv --target macos` genera ejecutables Mach-O x86-64
  desde Linux, Windows o macOS: `__PAGEZERO`, `__TEXT` (r-x), `__DATA`
  (datos, punteros de libSystem y globales) y `__LINKEDIT` con las
  instrucciones de enlace de `dyld` (`LC_DYLD_INFO_ONLY`), `LC_MAIN` y
  `LC_LOAD_DYLIB /usr/lib/libSystem.B.dylib`. Carga fija en 0x400000.
- `__libsistema("función", args…)`: llamada SysV a una función de
  libSystem (la interfaz estable de macOS; no se usan syscalls directas).
- `runtime/sys_macos.cfv` (archivos, `mmap`, argumentos y entorno que entrega
  `dyld` a la entrada, `fork`/`execve`/`waitpid`, `_NSGetExecutablePath`) y
  `runtime/sys_macos_ext.cfv` (`clock_gettime`, `usleep`, `opendir`/`readdir`,
  hilos con `pthread_create` y el trampolín de pila propia, sockets BSD,
  `dlopen`/`dlsym`). `extern` usa SysV; `"libc"`/`"libm"` →
  `libSystem.B.dylib`, `"SDL2"` → `libSDL2.dylib`.
- CI en macOS real (`macos-nativo.yml`, Intel y Apple Silicon con Rosetta 2):
  **Stage 2 = Stage 3 = el Mach-O compilado de forma cruzada desde Linux**,
  byte por byte; 25/25 `tests/cfv`, 32/32 ejemplos del sitio y 22/22
  `ejemplos/` (servidor HTTP, hilos, SDL2 de Homebrew).

### Gestor de paquetes (`cforge.toml`) ✅

```toml
[paquete]
nombre = "mi_app"
version = "0.1.0"
principal = "principal.cfv"

[dependencias]
json = "usuario/repo@v1.2"     # rama, etiqueta o nada (rama por defecto)
```

- `cforge nuevo nombre` (también `cforge new` y `cforge init [nombre]`) crea
  `cforge.toml`, `principal.cfv` y `.gitignore`.
- `cforge build` muestra `✓ salida · 33,8 KB · nativo` (o la plataforma con
  `--target`); `--bytes` da el formato anterior `✓ salida (N bytes)` y
  `--json`, `{"salida", "bytes", "tipo"}`.
- `cforge add usuario/repo[@ref] [--como alias]` descarga el paquete de
  GitHub (clon superficial con `git`) a la caché global
  `$CFORGE_HOME/paquetes/usuario/repo/ref` (por defecto `~/.cforge`), lo
  agrega a `[dependencias]` y escribe `cforge.lock` con el commit exacto de
  cada dependencia, también de las transitivas. `cforge remove alias` y
  `cforge install` (descarga lo que falte) completan el ciclo.
- `importar "alias"` carga el archivo principal del paquete (`principal` de
  su `cforge.toml`, o `repo.cfv`, `lib.cfv`, `principal.cfv`);
  `importar "alias/modulo"` carga `modulo.cfv` del paquete. Orden de
  búsqueda: archivo local, paquetes del proyecto, biblioteca estándar.
- `cforge run`, `build` y `check` sin archivo usan el `principal` del
  proyecto (buscando `cforge.toml` hacia arriba desde el directorio actual).
- `CFORGE_GIT_BASE` cambia el origen de las descargas (p. ej. un espejo o
  `file://` para pruebas: `tests/paquetes/prueba.sh`).

### `cforge fmt` y servidor de lenguaje (`cforge lsp`) ✅

- `cforge fmt [--check] [--stdout] [rutas]`: formatea en el lugar (sin
  rutas, todos los `.cfv` del proyecto). Sangría de 4 espacios por grupo
  abierto (un nivel por línea), continuación de expresiones, un espacio tras
  las comas, `si (`, `} sino {`, sin espacios finales y como máximo una
  línea en blanco seguida. No toca textos, comentarios ni la alineación de
  los comentarios. Conserva los tokens y es idempotente (probado con los
  234 `.cfv` del repositorio).
- `cforge lsp`: servidor LSP por stdio escrito en C-Forge. Diagnósticos con
  la línea exacta (ejecuta `cforge check --contenido … --diagnosticos …`
  con el texto sin guardar), autocompletado (documento, importaciones,
  paquetes, biblioteca del lenguaje y palabras clave), ir a la definición,
  información al pasar el cursor y formateo.
- Extensión de VS Code (`herramientas/vscode-cforgev`): cliente del LSP con
  `vscode-languageclient`; el CI publica el `.vsix` como artefacto.

### Apple: Xcode, iOS y Objective-C ✅

- `cforge build archivo.cfv --lib [-o libx.a | x.o] [--target T]` con
  `T` = `macos-arm64`, `ios-arm64` o `ios-sim-arm64`: Mach-O objeto ARM64
  (relocaciones `PAGE21`/`PAGEOFF12`/`UNSIGNED`, símbolos `_nombre`) dentro
  de un archivo estático `.a` (`__.SYMDEF SORTED`) y la cabecera C `x.h`.
- Se exportan las funciones marcadas con `#[Exportar]`; sus tipos salen de
  las anotaciones: `entero` → `int64_t`, `entero32` → `int32_t`, `numero` →
  `double`, `texto` → `const char *`, `booleano` → `bool`, sin resultado →
  `void`. Cada envoltura (ABI AAPCS64) usa su propia pila del lenguaje de
  8 MiB; la primera llamada ejecuta el código de nivel superior; en el
  archivo estático `.a` (sin recolector) las llamadas se siguen
  serializando con un cerrojo.
- `cforge xcode-init [X.xcodeproj]`: regla de compilación de Xcode para
  `*.cfv` (Cmd + B / Cmd + R: `cforge build --lib` según `PLATFORM_NAME`),
  `CForge/CForge-Bridging-Header.h` para Swift, `HEADER_SEARCH_PATHS` y
  `CForge/CForge.xclangspec` (resaltado; Xcode no tiene soporte oficial para
  lenguajes de terceros, se instala en `~/Library/Developer/Xcode/Specifications`).
- `importar "apple"` (`stdlib/apple.cfv`): `objc_clase`, `objc_sel`,
  `objc_enviar(objeto, "selector:", args…)`, `ns_texto`, `texto_de_ns`,
  `lista_de_ns` sobre `objc_getClass`, `sel_registerName` y `objc_msgSend`.
- `extern "lib" funcion nombre(...): tipo como "símbolo"` declara varias
  firmas del mismo símbolo C. Los `puntero`/`largo` que no caben en un entero
  del lenguaje (tagged pointers de ARM64) viajan exactos en una caja.

### Capa intermedia y backend AArch64 ✅

- El compilador no emite bytes de máquina: pide operaciones de una máquina de
  pila (`bootstrap/nativo/gen.cfv`) que traduce cada backend:
  `gen_x64.cfv` (x86-64) y `gen_a64.cfv` (AArch64). La refactorización no
  cambió un solo byte de la salida x86-64 (228 binarios de referencia).
- AArch64: la pila del lenguaje vive en `x28` con el mismo marco que x86-64
  (`[x29 + 16]` = argumentos) y `sp` queda alineado a 16 para llamar a C;
  saltos condicionales de largo alcance (condición inversa + `b`).
- `--target macos-arm64`: Mach-O PIE en `0x100000000`, páginas de 16 KiB,
  `rebase` de `dyld` para los punteros de datos y **firma ad-hoc**
  `LC_CODE_SIGNATURE` (CodeDirectory 0x20400 con el SHA-256 de cada página,
  calculado por un SHA-256 escrito en C-Forge). `codesign -v` la acepta.
- `--target linux-arm64`: ELF AArch64 con `runtime/sys_linux_arm64*.cfv`
  (con `extern` desde 6.0); `make linux-arm64-check` lo valida con qemu.
- CI en Apple Silicon real: **Stage 2 = Stage 3 = el Mach-O ARM64 compilado
  de forma cruzada desde Linux y desde Windows**, byte por byte; 25/25
  `tests/cfv`, 32/32 ejemplos del sitio y 22/22 `ejemplos/` (SDL2 incluido).

**Alcance:** el compilador autoalojado compila el lenguaje C-Forge completo
(clases, mapas, listas, cierres, excepciones, hilos, `extern`) a ELF, PE y
Mach-O. Desde 4.1 la biblioteca estándar está completa (HTTP/HTTPS, TCP, UDP,
DNS, SQLite, OpenGL 3.3, HMAC y AES). Pendiente: WebSocket real, un recolector
de basura para cadenas temporales y `cforge repl`.
