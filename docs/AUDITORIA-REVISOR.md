# Auditoría del revisor de préstamos

*English below.*

**Fecha:** 24 de diciembre de 2026 (segunda medición, con la causa 6 cerrada) · **Compilador:** rama `v630-recolector`
(sobre C-Forge 6.29.0) · **Decisión vigente:** opción A, un revisor completo
como el de Rust, sin contador en cada valor (`docs/PROPIEDAD.md`).

> **Regla de oro.** El recolector no se quita mientras exista un solo hueco
> conocido o posible en el revisor. Esta tabla es la lista de huecos
> conocidos (la primera medición, el 24 de diciembre, dio 37 cerrados de
> 114); que quede en cero es necesario, no suficiente (ver «Lo que
> esta auditoría no demuestra»).

## Resumen

Un **caso** es una forma en que un valor que no es un número, un texto ni un
booleano puede quedar en dos lugares, o seguir en uso después de que su
dueño terminó. Cada caso tiene dos programas en
`tests/propiedad/auditoria/`:

- `ID.mal.cfv`: **debe fallar** con `--propiedad`. Si compila, es un hueco:
  al liberar sin recolector sería un uso después de liberar o una doble
  liberación.
- `ID.bien.cfv`: el mismo programa con su arreglo. **Debe compilar** y
  ejecutarse, para comprobar que no se rechaza código válido.

Los corre `python3 herramientas/propiedad/auditoria.py`; con `--check`
forma parte de `make propiedad-check`: un caso cerrado no se puede reabrir.

<!-- >>> tabla-es -->
| Grupo | Casos | Cerrados | Abiertos |
|---|---:|---:|---:|
| Asignaciones | 9 | 8 | 1 |
| Índices: l[i] y m["k"] | 9 | 9 | 0 |
| Campos: o.campo y esto.x | 5 | 5 | 0 |
| Parámetros y retornos | 11 | 3 | 8 |
| Métodos y constructores | 7 | 2 | 5 |
| Closures: captura y cuerpo | 9 | 8 | 1 |
| Listas y mapas literales | 5 | 5 | 0 |
| para / en | 5 | 5 | 0 |
| coincidir, enums y Resultado | 3 | 3 | 0 |
| lanzar / capturar | 4 | 4 | 0 |
| Tareas, hilos y funciones asíncronas | 6 | 4 | 2 |
| Canales | 2 | 2 | 0 |
| Funciones como valores y llamadas dinámicas (§9) | 5 | 0 | 5 |
| Herencia, interfaces y genéricos | 4 | 0 | 4 |
| Destructores | 3 | 3 | 0 |
| Globales y nivel superior | 4 | 3 | 1 |
| Vistas e iteradores | 3 | 2 | 1 |
| Préstamos explícitos (& y &mut) | 8 | 6 | 2 |
| Ciclos y autorreferencias | 3 | 3 | 0 |
| compartido, celda y comptime | 3 | 1 | 2 |
| Módulos y funciones de la biblioteca | 5 | 1 | 4 |
| Expresiones | 2 | 2 | 0 |
| FFI: memoria de C | 2 | 2 | 0 |
| Punteros de inseguro { } | 2 | 0 | 2 |
| simd | 2 | 2 | 0 |
| WebAssembly | 2 | 2 | 0 |
| Bibliotecas --lib (C llama a C-Forge) | 2 | 2 | 0 |
| **Total** | **125** | **87** | **38** |

### Asignaciones

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| A01 | Asignar una lista a otra variable y seguir usando la primera | cerrado (E0026) | uso después de liberar o doble liberación | E0382 (use of moved value) | `A01.mal.cfv` |
| A02 | Guardar una variable en un campo y seguir usándola | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `A02.mal.cfv` |
| A03 | Un elemento sobrevive a su lista (la lista se reemplaza) | cerrado (E0038, E0043) | uso después de liberar o doble liberación | E0506 (assign to borrowed) | `A03.mal.cfv` |
| A04 | Una global recibe un local dentro de una función y el local se sigue usando | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `A04.mal.cfv` |
| A05 | Guardar una variable en un mapa por clave y seguir usándola | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `A05.mal.cfv` |
| A06 | Guardar una variable en una posición de una lista y seguir usándola | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `A06.mal.cfv` |
| A07 | Asignar con una expresión condicional y seguir usando el original | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `A07.mal.cfv` |
| A08 | Usar una variable después de `mover` | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `A08.mal.cfv` |
| A09 | Una variable declarada «: numero» recibe una lista leída de un mapa y se guarda en otra lista | **abierto** | uso después de liberar o doble liberación | E0308 (el tipo declarado no coincide) / E0507 | `A09.mal.cfv` |

### Índices: l[i] y m["k"]

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| B01 | agregar(b, a[0]): el mismo elemento en dos listas | cerrado (E0043) | uso después de liberar o doble liberación | E0507 (cannot move out of index) | `B01.mal.cfv` |
| B02 | n["x"] = m["k"]: el mismo valor en dos mapas | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `B02.mal.cfv` |
| B03 | Tomar un elemento y después reemplazarlo en la lista | cerrado (E0036, E0043) | uso después de liberar o doble liberación | E0507 / E0506 | `B03.mal.cfv` |
| B04 | l[0] = l[1]: el mismo elemento dos veces en la misma lista | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `B04.mal.cfv` |
| B05 | m["a"] = m["b"]: el mismo valor en dos claves | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `B05.mal.cfv` |
| B06 | Un elemento anidado guardado en otra estructura | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `B06.mal.cfv` |
| B07 | Quitar de la lista mientras se tiene prestado otro elemento | cerrado (E0036) | uso después de liberar o doble liberación | E0502 | `B07.mal.cfv` |
| B08 | Intercambiar dos elementos con una variable temporal | cerrado (E0036, E0043) | uso después de liberar o doble liberación | E0507 (se usa swap) | `B08.mal.cfv` |
| B09 | Pasar un elemento a una función que se queda con él | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `B09.mal.cfv` |

### Campos: o.campo y esto.x

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| C01 | agregar(l, p.datos): el campo queda también en una lista | cerrado (E0043) | uso después de liberar o doble liberación | E0507 (cannot move out of field behind reference) / E0382 | `C01.mal.cfv` |
| C02 | q.datos = p.datos: dos objetos con el mismo campo | cerrado (E0039, E0043) | uso después de liberar o doble liberación | E0382 (partial move, then use) | `C02.mal.cfv` |
| C03 | Un campo sobrevive a su objeto | cerrado (E0038, E0043) | uso después de liberar o doble liberación | E0505 / E0597 | `C03.mal.cfv` |
| C04 | esto.a = esto.b dentro de un método | cerrado (E0039, E0043) | uso después de liberar o doble liberación | E0507 | `C04.mal.cfv` |
| C05 | Mover un campo y seguir usando el objeto entero | cerrado (E0026) | uso después de liberar o doble liberación | E0382 (use of partially moved value) | `C05.mal.cfv` |

### Parámetros y retornos

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| D01 | Una función guarda su parámetro en una global | **abierto** | uso después de liberar o doble liberación | E0521 / lifetime error (borrowed data escapes) | `D01.mal.cfv` |
| D02 | Una función retorna un elemento de su parámetro y el llamador suelta la lista | **abierto** | uso después de liberar o doble liberación | E0506 / E0597 | `D02.mal.cfv` |
| D03 | Una función retorna su propio parámetro (identidad) y hay dos dueños | cerrado (E0036) | uso después de liberar o doble liberación | E0506 / E0502 | `D03.mal.cfv` |
| D04 | Una función mete su parámetro dos veces en lo que retorna | **abierto** | uso después de liberar o doble liberación | E0382 / E0507 | `D04.mal.cfv` |
| D05 | La misma variable como &mut y como lectura en una llamada | **abierto** | uso después de liberar o doble liberación | E0502 | `D05.mal.cfv` |
| D06 | Dos &mut de la misma variable en una llamada | **abierto** | uso después de liberar o doble liberación | E0499 | `D06.mal.cfv` |
| D07 | Retornar un préstamo de una variable local | cerrado (E0038) | uso después de liberar o doble liberación | E0515 | `D07.mal.cfv` |
| D08 | Un parámetro prestado se guarda dentro de otro parámetro | **abierto** | uso después de liberar o doble liberación | lifetime error (E0621) | `D08.mal.cfv` |
| D09 | Modificar un parámetro prestado solo para leer | cerrado (E0037) | uso después de liberar o doble liberación | E0596 | `D09.mal.cfv` |
| D10 | Un valor por defecto mutable compartido entre llamadas | **abierto** | uso después de liberar o doble liberación | no aplica (Rust no tiene valores por defecto) | `D10.mal.cfv` |
| D11 | Una función llena con &mut un mapa del llamador y el llamador guarda ese elemento en otra lista | **abierto** | uso después de liberar o doble liberación | E0507 (no se puede sacar un valor de un préstamo) | `D11.mal.cfv` |

### Métodos y constructores

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| E01 | Un método guarda su parámetro sin `mover` | **abierto** | uso después de liberar o doble liberación | lifetime error | `E01.mal.cfv` |
| E02 | Un método retorna un campo y el objeto se suelta | **abierto** | uso después de liberar o doble liberación | E0505 / E0597 | `E02.mal.cfv` |
| E03 | Un método modifica `esto` sin ser `mut funcion` | **abierto** | regla | E0596 | `E03.mal.cfv` |
| E04 | Llamar a un método que modifica mientras se recorre el campo | **abierto** | iterador inválido | E0502 | `E04.mal.cfv` |
| E05 | Usar un objeto después de un método que lo consume | **abierto** | uso después de liberar o doble liberación | E0382 | `E05.mal.cfv` |
| E06 | Un método guarda `esto` en una global | cerrado (E0043) | uso después de liberar o doble liberación | lifetime error | `E06.mal.cfv` |
| E07 | El constructor guarda su parámetro sin `mover` | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `E07.mal.cfv` |

### Closures: captura y cuerpo

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| F01 | Una closure captura un local y sale de la función | cerrado (E0045) | uso después de liberar o doble liberación | E0373 (closure may outlive the current function) | `F01.mal.cfv` |
| F02 | Uso después de mover dentro del cuerpo de una closure | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `F02.mal.cfv` |
| F03 | Intercambio con temporal dentro del cuerpo de una closure (heapsort) | cerrado (E0036, E0037) | uso después de liberar o doble liberación | E0507 | `F03.mal.cfv` |
| F04 | Una closure modifica lo que captura mientras se recorre | cerrado (E0036) | iterador inválido | E0502 | `F04.mal.cfv` |
| F05 | Usar una variable después de moverla a una closure | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `F05.mal.cfv` |
| F06 | Una closure que entrega lo que capturó, llamada dos veces (FnOnce) | cerrado (E0026, E0043) | uso después de liberar o doble liberación | E0382 (FnOnce called twice) / E0507 | `F06.mal.cfv` |
| F07 | Una closure guardada en un campo captura un local que termina | cerrado (E0039, E0045) | uso después de liberar o doble liberación | E0373 / E0597 | `F07.mal.cfv` |
| F08 | Una closure guarda su parámetro en lo que captura | **abierto** | uso después de liberar o doble liberación | lifetime error | `F08.mal.cfv` |
| F09 | Dos closures que modifican la misma variable capturada | cerrado (E0036) | regla | E0499 | `F09.mal.cfv` |

### Listas y mapas literales

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| G01 | [v, v]: la misma lista dos veces en un literal | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `G01.mal.cfv` |
| G02 | {"a": v, "b": v}: el mismo valor en dos claves | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `G02.mal.cfv` |
| G03 | [v] y después seguir usando v | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `G03.mal.cfv` |
| G04 | Un literal con un elemento de otra lista | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `G04.mal.cfv` |
| G05 | Un literal de mapa con un campo de un objeto | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `G05.mal.cfv` |

### para / en

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| H01 | para x en a { agregar(b, x) }: los elementos quedan en dos listas | cerrado (E0043) | uso después de liberar o doble liberación | E0507 / tipos (&T no es T) | `H01.mal.cfv` |
| H02 | Modificar la lista mientras se recorre | cerrado (E0036) | iterador inválido | E0502 | `H02.mal.cfv` |
| H03 | Usar la lista después de `para x en mover l` | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `H03.mal.cfv` |
| H04 | La variable del bucle se guarda afuera y la lista se suelta | cerrado (E0038) | uso después de liberar o doble liberación | E0597 / E0506 | `H04.mal.cfv` |
| H05 | Recorrer un mapa y guardar sus valores en otra estructura | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `H05.mal.cfv` |

### coincidir, enums y Resultado

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| I01 | El dato de una variante se guarda en otra estructura | cerrado (E0043) | uso después de liberar o doble liberación | E0507 (move out of borrowed content) | `I01.mal.cfv` |
| I02 | Envolver una variable en una variante y seguir usándola | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `I02.mal.cfv` |
| I03 | Sacar el valor de un Ok dos veces | cerrado (E0036, E0037) | uso después de liberar o doble liberación | E0382 | `I03.mal.cfv` |

### lanzar / capturar

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| J01 | lanzar v y seguir usando v al capturar | cerrado (E0026) | uso después de liberar o doble liberación | no aplica (panic con payload movido: E0382) | `J01.mal.cfv` |
| J02 | Un valor movido dentro de `intentar` se usa en `capturar` | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `J02.mal.cfv` |
| J03 | El error capturado se guarda y también se relanza | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `J03.mal.cfv` |
| J04 | `finalmente` usa un valor que el bloque ya movió | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `J04.mal.cfv` |

### Tareas, hilos y funciones asíncronas

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| K01 | Usar una lista después de dársela a una tarea | cerrado (E0026, E0039) | uso después de liberar o doble liberación | E0382 / E0373 | `K01.mal.cfv` |
| K02 | Una tarea captura un local sin mover | cerrado (E0039) | uso después de liberar o doble liberación | E0373 | `K02.mal.cfv` |
| K03 | Una tarea modifica una global sin candado | cerrado (E0026, E0039) | uso después de liberar o doble liberación | E0133 (static mut es unsafe) / Sync | `K03.mal.cfv` |
| K04 | El resultado de una tarea es un préstamo de algo del llamador | **abierto** | uso después de liberar o doble liberación | E0373 / lifetime | `K04.mal.cfv` |
| K05 | Una función asíncrona usa su parámetro mientras el llamador lo modifica | **abierto** | uso después de liberar o doble liberación | E0502 / Send | `K05.mal.cfv` |
| K06 | Un error de propiedad dentro del cuerpo de una tarea (lo encontró combinar.py) | cerrado (E0026) | uso después de liberar o doble liberación | E0382 (el cuerpo de una closure se revisa igual en cualquier lugar) | `K06.mal.cfv` |

### Canales

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| L01 | Usar un valor después de enviarlo por un canal | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `L01.mal.cfv` |
| L02 | Enviar por un canal un elemento de una lista | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `L02.mal.cfv` |

### Funciones como valores y llamadas dinámicas (§9)

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| N01 | Llamar a través de una lista de funciones a una que duplica su parámetro | **abierto** | uso después de liberar o doble liberación | E0382 (los tipos fn conservan la firma) | `N01.mal.cfv` |
| N02 | Una función que se queda con su parámetro, llamada por una variable | **abierto** | uso después de liberar o doble liberación | E0382 (la firma viaja con el tipo fn) | `N02.mal.cfv` |
| N03 | Una función guardada en un mapa modifica su parámetro prestado para leer | **abierto** | uso después de liberar o doble liberación | E0596 | `N03.mal.cfv` |
| N04 | Una función recibida como parámetro guarda lo que se le pasa | **abierto** | uso después de liberar o doble liberación | lifetime (la firma Fn(&T) no deja guardar) | `N04.mal.cfv` |
| N05 | Un método llamado sobre un valor de tipo desconocido guarda su parámetro | **abierto** | uso después de liberar o doble liberación | lifetime (dyn Trait conserva la firma) | `N05.mal.cfv` |

### Herencia, interfaces y genéricos

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| P01 | Un método heredado guarda su parámetro | **abierto** | uso después de liberar o doble liberación | lifetime error | `P01.mal.cfv` |
| P02 | Un método de interfaz guarda su parámetro (despacho dinámico) | **abierto** | uso después de liberar o doble liberación | lifetime error | `P02.mal.cfv` |
| P03 | Una función genérica (comptime T) retorna su parámetro y hay dos dueños | **abierto** | uso después de liberar o doble liberación | E0382 | `P03.mal.cfv` |
| P04 | super.metodo guarda el parámetro | **abierto** | uso después de liberar o doble liberación | lifetime error | `P04.mal.cfv` |

### Destructores

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| Q01 | destruir() guarda `esto` en una global (el objeto revive) | cerrado (E0043) | uso después de liberar o doble liberación | no se puede: Drop recibe &mut self | `Q01.mal.cfv` |
| Q02 | Llamar a destruir() a mano y dejar que se llame al salir | cerrado (E0046) | destructor dos veces | E0040 (explicit destructor call) | `Q02.mal.cfv` |
| Q03 | destruir() guarda un campo en una global | cerrado (E0043) | uso después de liberar o doble liberación | E0507 / E0509 | `Q03.mal.cfv` |

### Globales y nivel superior

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| R01 | Una función suelta la global mientras el llamador tiene un elemento | cerrado (E0043) | uso después de liberar o doble liberación | E0133 (static mut) / E0502 | `R01.mal.cfv` |
| R02 | Una función retorna la global: dos variables dueñas de lo mismo | cerrado (E0043) | uso después de liberar o doble liberación | E0507 (cannot move out of static) | `R02.mal.cfv` |
| R03 | Una función modifica la global mientras se recorre | **abierto** | iterador inválido | E0133 / E0502 | `R03.mal.cfv` |
| R04 | Una global guardada dentro de otra global | cerrado (E0043) | uso después de liberar o doble liberación | E0507 | `R04.mal.cfv` |

### Vistas e iteradores

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| T01 | Modificar una lista mientras hay una vista de ella | cerrado (E0036) | iterador inválido | E0502 | `T01.mal.cfv` |
| T02 | Una vista de un local sale de la función | cerrado (E0038) | uso después de liberar o doble liberación | E0515 | `T02.mal.cfv` |
| T03 | Una vista guardada en una global | **abierto** | uso después de liberar o doble liberación | E0597 | `T03.mal.cfv` |

### Préstamos explícitos (& y &mut)

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| X01 | Un préstamo de un elemento sobrevive a que se reemplace la lista | cerrado (E0038) | uso después de liberar o doble liberación | E0506 | `X01.mal.cfv` |
| X02 | Modificar la lista mientras vive un préstamo de un elemento | cerrado (E0036) | uso después de liberar o doble liberación | E0502 | `X02.mal.cfv` |
| X03 | Usar la variable mientras vive un &mut de ella | cerrado (E0036) | uso después de liberar o doble liberación | E0499 / E0502 | `X03.mal.cfv` |
| X04 | Un préstamo de un campo sobrevive a su objeto | cerrado (E0038) | uso después de liberar o doble liberación | E0505 | `X04.mal.cfv` |
| X05 | Un préstamo de un elemento de una global sobrevive a que una función la vacíe | **abierto** | uso después de liberar o doble liberación | E0133 / E0502 | `X05.mal.cfv` |
| X06 | Guardar un préstamo en un campo que vive más que lo prestado | cerrado (E0039) | uso después de liberar o doble liberación | E0597 | `X06.mal.cfv` |
| X07 | Una closure retornada captura un parámetro prestado | cerrado (E0038) | uso después de liberar o doble liberación | E0373 / lifetime | `X07.mal.cfv` |
| X08 | Guardar un &mut recibido y seguir usando el original | **abierto** | uso después de liberar o doble liberación | E0499 / lifetime | `X08.mal.cfv` |

### Ciclos y autorreferencias

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| Z01 | Un objeto se guarda a sí mismo en un campo | cerrado (E0026) | uso después de liberar o doble liberación | E0382 / E0505 | `Z01.mal.cfv` |
| Z02 | Padre e hijo se guardan uno al otro | cerrado (E0026) | uso después de liberar o doble liberación | E0382 (hace falta Rc/Weak) | `Z02.mal.cfv` |
| Z03 | Una closure guardada en un campo captura `esto` | cerrado (E0039) | uso después de liberar o doble liberación | autorreferencia: E0597 / hace falta Pin o Weak | `Z03.mal.cfv` |

### compartido, celda y comptime

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| S01 | Modificar un `compartido` sin `celda` | **abierto** | regla | E0596 (Rc<T> no da &mut) | `S01.mal.cfv` |
| S02 | Un compartido(celda(…)) cruza a otro hilo | cerrado (E0040) | uso después de liberar o doble liberación | E0277 (Rc<RefCell> no es Send) | `S02.mal.cfv` |
| S03 | Una tabla de comptime entregada dos veces y modificada | **abierto** | uso después de liberar o doble liberación | E0507 / E0596 (const y static son inmutables) | `S03.mal.cfv` |

### Módulos y funciones de la biblioteca

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| M01 | Una función de la stdlib guarda lo que recibe (cola_encolar) | **abierto** | uso después de liberar o doble liberación | E0382 (push toma el valor) | `M01.mal.cfv` |
| M02 | filtrar() devuelve una lista con los mismos elementos | **abierto** | uso después de liberar o doble liberación | tipos: iter().filter() da &T; hace falta cloned() | `M02.mal.cfv` |
| M03 | mapear() con una función que devuelve su parámetro | **abierto** | uso después de liberar o doble liberación | tipos: map(\|x\| x) sobre &T da &T | `M03.mal.cfv` |
| M04 | a + b: una lista nueva con los mismos elementos | cerrado (E0043) | uso después de liberar o doble liberación | tipos: concat exige Clone | `M04.mal.cfv` |
| M05 | ordenar() devuelve una lista con los mismos elementos | **abierto** | uso después de liberar o doble liberación | sort es en el lugar; sorted exige Clone | `M05.mal.cfv` |

### Expresiones

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| U02 | Una función retorna uno de dos parámetros y el llamador modifica ese | cerrado (E0036) | uso después de liberar o doble liberación | E0502 | `U02.mal.cfv` |
| U04 | m["k"] ?? [] entrega el valor del mapa y el mapa se suelta | cerrado (E0038) | uso después de liberar o doble liberación | E0507 / E0505 | `U04.mal.cfv` |

### FFI: memoria de C

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| O01 | Usar memoria de C después de liberarla, fuera de `inseguro` | cerrado (E0026) | uso después de liberar (C) | solo en unsafe | `O01.mal.cfv` |
| O02 | Liberar dos veces la misma memoria de C | cerrado (E0026) | doble liberación (C) | solo en unsafe | `O02.mal.cfv` |

### Punteros de inseguro { }

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| Y01 | Leer a través de un puntero (*p) fuera de `inseguro` | **abierto** | uso después de liberar o doble liberación | E0133 (dereference of raw pointer is unsafe) | `Y01.mal.cfv` |
| Y02 | Un puntero a un local sale de la función | **abierto** | uso después de liberar o doble liberación | se permite crear el puntero; usarlo es unsafe y es comportamiento indefinido | `Y02.mal.cfv` |

### simd

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| V01 | Un simd asignado a otra variable y modificado por la primera | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `V01.mal.cfv` |
| V02 | El mismo simd guardado dos veces en una lista | cerrado (E0026) | uso después de liberar o doble liberación | E0382 | `V02.mal.cfv` |

### WebAssembly

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| W01 | El revisor también corre al compilar para WebAssembly | cerrado (error al compilar) | uso después de liberar o doble liberación | E0382 (el mismo en todos los destinos) | `W01.mal.cfv` |
| W02 | En WebAssembly las tareas corren al crearse, pero las reglas son las mismas | cerrado (error al compilar) | uso después de liberar o doble liberación | E0382 / E0373 | `W02.mal.cfv` |

### Bibliotecas --lib (C llama a C-Forge)

| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |
|---|---|---|---|---|---|
| O03 | Una función exportada de una biblioteca --lib recibe una lista de C como dueña (mover) y la guarda | cerrado (error al compilar) | uso después de liberar o doble liberación | extern "C" no acepta Vec<T> (improper_ctypes) | `O03.mal.cfv` |
| O04 | Una función exportada de una biblioteca --lib recibe una lista de C y la guarda | cerrado (error al compilar) | uso después de liberar o doble liberación | extern "C" no acepta Vec<T> (improper_ctypes) | `O04.mal.cfv` |

<!-- <<< tabla-es -->

## Las causas

Los casos se explican por ocho faltas del revisor. Cerrar una cierra
varios casos a la vez. **La causa 6 está cerrada**; las demás siguen
abiertas.

| # | Falta | Casos |
|---|---|---|
| 1 | **Un parámetro prestado se puede guardar o devolver como si fuera propio.** Los parámetros se prestan por defecto, pero dentro de la función nada impide `agregar(global, x)`, `esto.items = x`, `retornar [x, x]` o `retornar l[0]`. Vale igual para `esto`, para un `&mut` recibido y para lo que recibe una closure (F08). | D01, D02, D04, D08, E01, E02, E06, E07, F08, N04, P01, P02, P03, P04, Q01, Q03, R02, R04, X08, M01 |
| 2 | **Un elemento o un campo escrito directamente como argumento no se revisa.** `sea x = a[0]` da E0043, pero `agregar(b, a[0])`, `[a[0]]`, `{"d": p.datos}`, `canal_enviar(c, a[0])`, `mover a[0]` y `m["k"] ?? []` pasan. | B01, B06, B09, C01, C05, G04, G05, H05, L02, U04 |
| 3 | **Meter una variable en una lista, un mapa, una variante o un error no la consume.** Después de `[v]`, `{"a": v}`, `Ok(l)` o `lanzar v`, la variable se sigue pudiendo usar, y puede entrar dos veces. | G01, G02, G03, I02, J01 |
| 4 | **La variable de un `para` y lo que liga `coincidir` o `capturar` son préstamos, pero se pueden guardar.** | H01, H04, I01, I03, J03 |
| 5 | **Un préstamo no queda atado a su dueño cuando el dueño se reemplaza, o cuando otra función lo cambia.** `sea x = &a[0]` y después `a = []`; una función que vacía o hace crecer una global mientras el llamador la recorre; un método que modifica mientras se recorre su campo. Incluye que un método modifique `esto` sin ser `mut funcion`. | X01, X04, X05, E03, E04, R03, T03 |
| 6 | **Closures (cerrada).** El revisor distingue la función anónima que solo lee, la que modifica y la que entrega lo que capturó (se llama una sola vez), como `Fn`, `FnMut` y `FnOnce`. Sin `mover` es un préstamo de lo que captura y no puede salir ni guardarse en un campo; con `mover funcion` se lo lleva. Sus parámetros se siguen en el cuerpo. Error nuevo: E0045. | cerrados: F01, F03, F04, F05, F06, F07, F09, X07, Z03 |
| 7 | **Llamadas que pierden la firma.** A través de una variable, una lista o un mapa de funciones, de un valor de tipo desconocido o de una interfaz, se pierden `mover` y `&mut`. Tampoco se comparan los argumentos de una misma llamada entre sí (`f(&mut l, l)`). Las funciones del runtime que devuelven una lista con los mismos elementos (`filtrar`, `mapear`, `ordenar`, `a + b`) no están marcadas. | N01, N02, N03, N05, D05, D06, M02, M03, M04, M05 |
| 8 | **Consumos que no se registran y casos sueltos.** `mover funcion`, `para x en mover l`, mover un campo, `finalmente`, el resultado de una tarea, una función asíncrona, un valor por defecto, una tabla de `comptime`, `compartido` sin `celda`, llamar a `destruir()` a mano, la memoria de C y los punteros (`*p` fuera de `inseguro`, un puntero a un local que sale de la función). | E05, H03, J04, K04, K05, D10, S01, S03, Q02, O01, O02, Y01, Y02 |

**Rechazos de código válido: 0.** El que había (K02: una tarea con
`mover funcion` creada dentro de una función daba E0027) está arreglado.

## Combinaciones

Una forma que el revisor rechaza suelta puede pasar dentro de otra.
`python3 herramientas/propiedad/combinar.py` escribe 14 errores de
propiedad que el revisor ya rechaza (los núcleos) dentro de 22 lugares del
lenguaje (los contextos: función, método, constructor, `destruir`,
closure, closure dentro de un método, `si`, `mientras`, `para`,
`intentar`, `capturar`, `finalmente`, tarea, función asíncrona,
`inseguro`…) y exige que las 308 combinaciones sigan fallando. No
ejecuta nada: es un oráculo estático.

- La primera corrida encontró **13 huecos, todos en el mismo lugar**: el
  cuerpo de la función de una tarea no se revisaba. Está cerrado y quedó
  como el caso K06.
- Hoy: 308 de 308 cerradas. Con `--check` entra en `make
  propiedad-check`.
- Lo que no cubre: combinaciones de dos formas *abiertas*, ni programas
  que solo fallan al ejecutarse. Para eso hacen falta el motor de
  propiedad de Fuzz Lab con el modo de verificación del runtime.

## Comparación con Rust

La columna «Rust» de cada tabla dice con qué error rechaza Rust el
programa equivalente. Lo que Rust tiene y C-Forge todavía no:

| En Rust | En C-Forge hoy |
|---|---|
| Mover (E0382) en toda expresión: argumentos, literales, `return`, variantes | Solo en `sea b = a`, asignaciones y `mover` explícito |
| No se puede mover desde un índice ni desde un campo prestado (E0507) | Solo en `sea x = a[0]` (E0043) |
| Préstamos atados a su dueño y NLL (E0502, E0505, E0506, E0597) | Dentro de una función, entre variables; no al reemplazar al dueño ni a través de llamadas |
| Los `&mut` de una misma llamada se comparan (E0499) | No |
| Lifetimes en las firmas: lo prestado no puede escapar | Las firmas dicen `mover` y `&mut`, pero el cuerpo no se comprueba contra ellas |
| Closures `Fn`, `FnMut` y `FnOnce`, y captura por préstamo o por `move` (E0373) | `mover funcion` existe; lo demás no se comprueba |
| Los tipos de función conservan la firma | Se pierde al pasar por una variable |
| `Send` y `Sync` | E0027 y E0040 cubren parte; falta el resultado de una tarea y las funciones asíncronas |
| `static mut` solo en `unsafe` | Las globales se modifican desde cualquier función |
| `Drop` no se puede llamar a mano (E0040) y recibe `&mut self` | `destruir()` se puede llamar a mano y puede guardar `esto` |
| Punteros crudos solo en `unsafe` | `c_reservar` y `c_liberar` se usan fuera de `inseguro` |

Lo que Rust rechaza y aquí se acepta a propósito: nada. Lo que aquí es
más simple a propósito: los textos son inmutables y compartidos (decisión
5B), así que copiarlos no cuesta y no tienen dueño único.

## Lo que esta auditoría no demuestra

- **Es una lista de casos, no una demostración.** Recorre las
  construcciones de `docs/SPEC.md` (asignaciones, índices, campos,
  funciones, métodos, closures, literales, bucles, `coincidir`, errores,
  hilos, canales, llamadas dinámicas, herencia, interfaces, genéricos,
  destructores, globales, vistas, `compartido`, módulos y FFI), pero una
  combinación de dos formas puede abrir un hueco que ninguna abre sola.
  Eso lo buscan el motor de propiedad de Fuzz Lab y el modo de
  verificación del runtime, que todavía no existen.
- **Agregados en la segunda medición:** `simd` (V01, V02: cerrados, se
  mueve como una lista), WebAssembly (W01, W02: cerrados, el revisor corre
  igual con `--target wasm`), bibliotecas `--lib` (O03: cerrado, una
  función exportada solo recibe números, booleanos y textos) y punteros
  de `inseguro` (Y01, Y02: **abiertos**; `*p` se puede usar fuera de
  `inseguro` y un puntero a un local puede salir de la función).
- **Sigue sin probar:** el texto que una biblioteca `--lib` le devuelve a
  C (vale hasta la siguiente llamada del hilo: es una regla para quien
  escribe el C, fuera del revisor) y lo que pasa del lado de JavaScript en
  WebAssembly.
- **`copiar()` es profunda:** se comprobó al ejecutar (copiar una lista de
  listas no comparte las de adentro).
- Tres casos abiertos (E03, F09 y S01) rompen una regla sin ser por sí
  solos un error de memoria; se cuentan igual, porque combinados con otros
  lo son.

## El plan para cerrarlos

En este orden, midiendo en cada paso cuántos casos quedan y cuántos errores
aparecen en la stdlib:

1. ~~Causa 6 (closures), empezando por el cuerpo: el caso de `heapsort`.~~
   Hecho.
2. Causas 2 y 3: toda expresión que entrega un valor que no es escalar es
   un movimiento o un préstamo, también como argumento y dentro de un
   literal.
3. Causas 1 y 4: comprobar el cuerpo de cada función contra su firma. Lo
   prestado no se guarda ni se devuelve como propio.
4. Causa 5: atar cada préstamo a su dueño, y registrar qué globales
   modifica cada función.
5. Causa 7: una llamada de la que no se conoce la firma trata cada
   argumento que no es escalar como un movimiento; si después se usa, es un
   error con el arreglo (`copiar`, o declarar el tipo de la función).
6. Causa 8, caso por caso.

Los errores nuevos son avisos con `--propiedad` y errores recién en la 7.0.

---

# Borrow checker audit

**Date:** December 24, 2026 · **Compiler:** branch `v630-recolector` (on
C-Forge 6.29.0) · **Decision in force:** option A, a complete checker like
Rust's, with no counter in every value (`docs/PROPIEDAD.md`).

> **Golden rule.** The garbage collector is not removed while a single
> known or possible hole exists in the checker. This table lists the known
> holes; reaching zero is necessary, not sufficient.

## Summary

A **case** is one way a value that is not a number, a text or a boolean can
end up in two places, or stay in use after its owner ended. Each case has
two programs in `tests/propiedad/auditoria/`:

- `ID.mal.cfv` **must fail** with `--propiedad`. If it compiles, it is a
  hole: freeing without a collector would be a use after free or a double
  free.
- `ID.bien.cfv` is the same program with its fix. It **must compile** and
  run, to check that valid code is not rejected.

`python3 herramientas/propiedad/auditoria.py` runs them; with `--check` it
is part of `make propiedad-check`: a closed case cannot be reopened.

<!-- >>> tabla-en -->
| Group | Cases | Closed | Open |
|---|---:|---:|---:|
| Assignments | 9 | 8 | 1 |
| Indexing: l[i] and m["k"] | 9 | 9 | 0 |
| Fields: o.campo and esto.x | 5 | 5 | 0 |
| Parameters and returns | 11 | 3 | 8 |
| Methods and constructors | 7 | 2 | 5 |
| Closures: capture and body | 9 | 8 | 1 |
| List and map literals | 5 | 5 | 0 |
| para / en (for loops) | 5 | 5 | 0 |
| coincidir (match), enums and Result | 3 | 3 | 0 |
| lanzar / capturar (throw / catch) | 4 | 4 | 0 |
| Tasks, threads and async functions | 6 | 4 | 2 |
| Channels | 2 | 2 | 0 |
| Functions as values and dynamic calls (§9) | 5 | 0 | 5 |
| Inheritance, interfaces and generics | 4 | 0 | 4 |
| Destructors | 3 | 3 | 0 |
| Globals and top level | 4 | 3 | 1 |
| Views and iterators | 3 | 2 | 1 |
| Explicit borrows (& and &mut) | 8 | 6 | 2 |
| Cycles and self-references | 3 | 3 | 0 |
| compartido, celda and comptime | 3 | 1 | 2 |
| Modules and library functions | 5 | 1 | 4 |
| Expressions | 2 | 2 | 0 |
| FFI: C memory | 2 | 2 | 0 |
| inseguro { } pointers | 2 | 0 | 2 |
| simd | 2 | 2 | 0 |
| WebAssembly | 2 | 2 | 0 |
| --lib libraries (C calling C-Forge) | 2 | 2 | 0 |
| **Total** | **125** | **87** | **38** |

### Assignments

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| A01 | Assign a list to another variable and keep using the first | closed (E0026) | use after free or double free | E0382 (use of moved value) | `A01.mal.cfv` |
| A02 | Store a variable in a field and keep using it | closed (E0026) | use after free or double free | E0382 | `A02.mal.cfv` |
| A03 | An element outlives its list (the list is replaced) | closed (E0038, E0043) | use after free or double free | E0506 (assign to borrowed) | `A03.mal.cfv` |
| A04 | A global receives a local inside a function and the local is still used | closed (E0026) | use after free or double free | E0382 | `A04.mal.cfv` |
| A05 | Store a variable in a map by key and keep using it | closed (E0026) | use after free or double free | E0382 | `A05.mal.cfv` |
| A06 | Store a variable in a list slot and keep using it | closed (E0026) | use after free or double free | E0382 | `A06.mal.cfv` |
| A07 | Assign through a conditional expression and keep using the original | closed (E0026) | use after free or double free | E0382 | `A07.mal.cfv` |
| A08 | Use a variable after `mover` | closed (E0026) | use after free or double free | E0382 | `A08.mal.cfv` |
| A09 | A variable declared ": numero" receives a list read from a map and is stored in another list | **open** | use after free or double free | E0308 (el tipo declarado no coincide) / E0507 | `A09.mal.cfv` |

### Indexing: l[i] and m["k"]

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| B01 | agregar(b, a[0]): the same element in two lists | closed (E0043) | use after free or double free | E0507 (cannot move out of index) | `B01.mal.cfv` |
| B02 | n["x"] = m["k"]: the same value in two maps | closed (E0043) | use after free or double free | E0507 | `B02.mal.cfv` |
| B03 | Take an element and then replace it in the list | closed (E0036, E0043) | use after free or double free | E0507 / E0506 | `B03.mal.cfv` |
| B04 | l[0] = l[1]: the same element twice in one list | closed (E0043) | use after free or double free | E0507 | `B04.mal.cfv` |
| B05 | m["a"] = m["b"]: the same value under two keys | closed (E0043) | use after free or double free | E0507 | `B05.mal.cfv` |
| B06 | A nested element stored in another structure | closed (E0043) | use after free or double free | E0507 | `B06.mal.cfv` |
| B07 | Remove from the list while another element is borrowed | closed (E0036) | use after free or double free | E0502 | `B07.mal.cfv` |
| B08 | Swap two elements through a temporary variable | closed (E0036, E0043) | use after free or double free | E0507 (se usa swap) | `B08.mal.cfv` |
| B09 | Pass an element to a function that keeps it | closed (E0043) | use after free or double free | E0507 | `B09.mal.cfv` |

### Fields: o.campo and esto.x

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| C01 | agregar(l, p.datos): the field also ends up in a list | closed (E0043) | use after free or double free | E0507 (cannot move out of field behind reference) / E0382 | `C01.mal.cfv` |
| C02 | q.datos = p.datos: two objects with the same field | closed (E0039, E0043) | use after free or double free | E0382 (partial move, then use) | `C02.mal.cfv` |
| C03 | A field outlives its object | closed (E0038, E0043) | use after free or double free | E0505 / E0597 | `C03.mal.cfv` |
| C04 | esto.a = esto.b inside a method | closed (E0039, E0043) | use after free or double free | E0507 | `C04.mal.cfv` |
| C05 | Move a field and keep using the whole object | closed (E0026) | use after free or double free | E0382 (use of partially moved value) | `C05.mal.cfv` |

### Parameters and returns

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| D01 | A function stores its parameter in a global | **open** | use after free or double free | E0521 / lifetime error (borrowed data escapes) | `D01.mal.cfv` |
| D02 | A function returns an element of its parameter and the caller drops the list | **open** | use after free or double free | E0506 / E0597 | `D02.mal.cfv` |
| D03 | A function returns its own parameter (identity) and there are two owners | closed (E0036) | use after free or double free | E0506 / E0502 | `D03.mal.cfv` |
| D04 | A function puts its parameter twice into what it returns | **open** | use after free or double free | E0382 / E0507 | `D04.mal.cfv` |
| D05 | The same variable as &mut and as a read in one call | **open** | use after free or double free | E0502 | `D05.mal.cfv` |
| D06 | Two &mut of the same variable in one call | **open** | use after free or double free | E0499 | `D06.mal.cfv` |
| D07 | Return a borrow of a local variable | closed (E0038) | use after free or double free | E0515 | `D07.mal.cfv` |
| D08 | A borrowed parameter is stored inside another parameter | **open** | use after free or double free | lifetime error (E0621) | `D08.mal.cfv` |
| D09 | Modify a parameter borrowed only for reading | closed (E0037) | use after free or double free | E0596 | `D09.mal.cfv` |
| D10 | A mutable default value shared across calls | **open** | use after free or double free | no aplica (Rust no tiene valores por defecto) | `D10.mal.cfv` |
| D11 | A function fills a caller's map through &mut and the caller stores that element in another list | **open** | use after free or double free | E0507 (no se puede sacar un valor de un préstamo) | `D11.mal.cfv` |

### Methods and constructors

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| E01 | A method stores its parameter without `mover` | **open** | use after free or double free | lifetime error | `E01.mal.cfv` |
| E02 | A method returns a field and the object is dropped | **open** | use after free or double free | E0505 / E0597 | `E02.mal.cfv` |
| E03 | A method modifies `esto` without being `mut funcion` | **open** | rule | E0596 | `E03.mal.cfv` |
| E04 | Call a mutating method while iterating the field | **open** | invalid iterator | E0502 | `E04.mal.cfv` |
| E05 | Use an object after a method that consumes it | **open** | use after free or double free | E0382 | `E05.mal.cfv` |
| E06 | A method stores `esto` in a global | closed (E0043) | use after free or double free | lifetime error | `E06.mal.cfv` |
| E07 | The constructor stores its parameter without `mover` | closed (E0026) | use after free or double free | E0382 | `E07.mal.cfv` |

### Closures: capture and body

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| F01 | A closure captures a local and leaves the function | closed (E0045) | use after free or double free | E0373 (closure may outlive the current function) | `F01.mal.cfv` |
| F02 | Use after move inside a closure body | closed (E0026) | use after free or double free | E0382 | `F02.mal.cfv` |
| F03 | Swap through a temporary inside a closure body (heapsort) | closed (E0036, E0037) | use after free or double free | E0507 | `F03.mal.cfv` |
| F04 | A closure mutates what it captures while it is being iterated | closed (E0036) | invalid iterator | E0502 | `F04.mal.cfv` |
| F05 | Use a variable after moving it into a closure | closed (E0026) | use after free or double free | E0382 | `F05.mal.cfv` |
| F06 | A closure that hands out what it captured, called twice (FnOnce) | closed (E0026, E0043) | use after free or double free | E0382 (FnOnce called twice) / E0507 | `F06.mal.cfv` |
| F07 | A closure stored in a field captures a local that ends | closed (E0039, E0045) | use after free or double free | E0373 / E0597 | `F07.mal.cfv` |
| F08 | A closure stores its parameter in what it captures | **open** | use after free or double free | lifetime error | `F08.mal.cfv` |
| F09 | Two closures that mutate the same captured variable | closed (E0036) | rule | E0499 | `F09.mal.cfv` |

### List and map literals

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| G01 | [v, v]: the same list twice in a literal | closed (E0026) | use after free or double free | E0382 | `G01.mal.cfv` |
| G02 | {"a": v, "b": v}: the same value under two keys | closed (E0026) | use after free or double free | E0382 | `G02.mal.cfv` |
| G03 | [v] and then keep using v | closed (E0026) | use after free or double free | E0382 | `G03.mal.cfv` |
| G04 | A literal with an element of another list | closed (E0043) | use after free or double free | E0507 | `G04.mal.cfv` |
| G05 | A map literal with a field of an object | closed (E0043) | use after free or double free | E0507 | `G05.mal.cfv` |

### para / en (for loops)

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| H01 | para x en a { agregar(b, x) }: elements end up in two lists | closed (E0043) | use after free or double free | E0507 / tipos (&T no es T) | `H01.mal.cfv` |
| H02 | Modify the list while iterating it | closed (E0036) | invalid iterator | E0502 | `H02.mal.cfv` |
| H03 | Use the list after `para x en mover l` | closed (E0026) | use after free or double free | E0382 | `H03.mal.cfv` |
| H04 | The loop variable is stored outside and the list is dropped | closed (E0038) | use after free or double free | E0597 / E0506 | `H04.mal.cfv` |
| H05 | Iterate a map and store its values in another structure | closed (E0043) | use after free or double free | E0507 | `H05.mal.cfv` |

### coincidir (match), enums and Result

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| I01 | A variant's payload is stored in another structure | closed (E0043) | use after free or double free | E0507 (move out of borrowed content) | `I01.mal.cfv` |
| I02 | Wrap a variable in a variant and keep using it | closed (E0026) | use after free or double free | E0382 | `I02.mal.cfv` |
| I03 | Take the value out of an Ok twice | closed (E0036, E0037) | use after free or double free | E0382 | `I03.mal.cfv` |

### lanzar / capturar (throw / catch)

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| J01 | lanzar v and keep using v when catching | closed (E0026) | use after free or double free | no aplica (panic con payload movido: E0382) | `J01.mal.cfv` |
| J02 | A value moved inside `intentar` is used in `capturar` | closed (E0026) | use after free or double free | E0382 | `J02.mal.cfv` |
| J03 | The caught error is stored and also rethrown | closed (E0026) | use after free or double free | E0382 | `J03.mal.cfv` |
| J04 | `finalmente` uses a value the block already moved | closed (E0026) | use after free or double free | E0382 | `J04.mal.cfv` |

### Tasks, threads and async functions

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| K01 | Use a list after handing it to a task | closed (E0026, E0039) | use after free or double free | E0382 / E0373 | `K01.mal.cfv` |
| K02 | A task captures a local without moving it | closed (E0039) | use after free or double free | E0373 | `K02.mal.cfv` |
| K03 | A task mutates a global without a lock | closed (E0026, E0039) | use after free or double free | E0133 (static mut es unsafe) / Sync | `K03.mal.cfv` |
| K04 | A task result is a borrow of something from the caller | **open** | use after free or double free | E0373 / lifetime | `K04.mal.cfv` |
| K05 | An async function uses its parameter while the caller mutates it | **open** | use after free or double free | E0502 / Send | `K05.mal.cfv` |
| K06 | An ownership error inside a task body (found by combinar.py) | closed (E0026) | use after free or double free | E0382 (el cuerpo de una closure se revisa igual en cualquier lugar) | `K06.mal.cfv` |

### Channels

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| L01 | Use a value after sending it through a channel | closed (E0026) | use after free or double free | E0382 | `L01.mal.cfv` |
| L02 | Send a list element through a channel | closed (E0043) | use after free or double free | E0507 | `L02.mal.cfv` |

### Functions as values and dynamic calls (§9)

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| N01 | Call through a list of functions one that duplicates its parameter | **open** | use after free or double free | E0382 (los tipos fn conservan la firma) | `N01.mal.cfv` |
| N02 | A function that keeps its parameter, called through a variable | **open** | use after free or double free | E0382 (la firma viaja con el tipo fn) | `N02.mal.cfv` |
| N03 | A function stored in a map mutates a parameter borrowed for reading | **open** | use after free or double free | E0596 | `N03.mal.cfv` |
| N04 | A function received as a parameter stores what it is given | **open** | use after free or double free | lifetime (la firma Fn(&T) no deja guardar) | `N04.mal.cfv` |
| N05 | A method called on a value of unknown type stores its parameter | **open** | use after free or double free | lifetime (dyn Trait conserva la firma) | `N05.mal.cfv` |

### Inheritance, interfaces and generics

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| P01 | An inherited method stores its parameter | **open** | use after free or double free | lifetime error | `P01.mal.cfv` |
| P02 | An interface method stores its parameter (dynamic dispatch) | **open** | use after free or double free | lifetime error | `P02.mal.cfv` |
| P03 | A generic function (comptime T) returns its parameter and there are two owners | **open** | use after free or double free | E0382 | `P03.mal.cfv` |
| P04 | super.metodo stores the parameter | **open** | use after free or double free | lifetime error | `P04.mal.cfv` |

### Destructors

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| Q01 | destruir() stores `esto` in a global (the object comes back) | closed (E0043) | use after free or double free | no se puede: Drop recibe &mut self | `Q01.mal.cfv` |
| Q02 | Call destruir() by hand and let it run again on exit | closed (E0046) | destructor runs twice | E0040 (explicit destructor call) | `Q02.mal.cfv` |
| Q03 | destruir() stores a field in a global | closed (E0043) | use after free or double free | E0507 / E0509 | `Q03.mal.cfv` |

### Globals and top level

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| R01 | A function drops the global while the caller holds an element | closed (E0043) | use after free or double free | E0133 (static mut) / E0502 | `R01.mal.cfv` |
| R02 | A function returns the global: two variables own the same thing | closed (E0043) | use after free or double free | E0507 (cannot move out of static) | `R02.mal.cfv` |
| R03 | A function mutates the global while it is being iterated | **open** | invalid iterator | E0133 / E0502 | `R03.mal.cfv` |
| R04 | A global stored inside another global | closed (E0043) | use after free or double free | E0507 | `R04.mal.cfv` |

### Views and iterators

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| T01 | Modify a list while a view of it exists | closed (E0036) | invalid iterator | E0502 | `T01.mal.cfv` |
| T02 | A view of a local leaves the function | closed (E0038) | use after free or double free | E0515 | `T02.mal.cfv` |
| T03 | A view stored in a global | **open** | use after free or double free | E0597 | `T03.mal.cfv` |

### Explicit borrows (& and &mut)

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| X01 | A borrow of an element outlives the replacement of the list | closed (E0038) | use after free or double free | E0506 | `X01.mal.cfv` |
| X02 | Mutate the list while a borrow of an element is alive | closed (E0036) | use after free or double free | E0502 | `X02.mal.cfv` |
| X03 | Use the variable while a &mut of it is alive | closed (E0036) | use after free or double free | E0499 / E0502 | `X03.mal.cfv` |
| X04 | A borrow of a field outlives its object | closed (E0038) | use after free or double free | E0505 | `X04.mal.cfv` |
| X05 | A borrow of a global's element outlives a function that empties it | **open** | use after free or double free | E0133 / E0502 | `X05.mal.cfv` |
| X06 | Store a borrow in a field that outlives what is borrowed | closed (E0039) | use after free or double free | E0597 | `X06.mal.cfv` |
| X07 | A returned closure captures a borrowed parameter | closed (E0038) | use after free or double free | E0373 / lifetime | `X07.mal.cfv` |
| X08 | Store a received &mut and keep using the original | **open** | use after free or double free | E0499 / lifetime | `X08.mal.cfv` |

### Cycles and self-references

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| Z01 | An object stores itself in one of its fields | closed (E0026) | use after free or double free | E0382 / E0505 | `Z01.mal.cfv` |
| Z02 | Parent and child store each other | closed (E0026) | use after free or double free | E0382 (hace falta Rc/Weak) | `Z02.mal.cfv` |
| Z03 | A closure stored in a field captures `esto` | closed (E0039) | use after free or double free | autorreferencia: E0597 / hace falta Pin o Weak | `Z03.mal.cfv` |

### compartido, celda and comptime

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| S01 | Mutate a `compartido` without `celda` | **open** | rule | E0596 (Rc<T> no da &mut) | `S01.mal.cfv` |
| S02 | A compartido(celda(…)) crosses to another thread | closed (E0040) | use after free or double free | E0277 (Rc<RefCell> no es Send) | `S02.mal.cfv` |
| S03 | A comptime table handed out twice and mutated | **open** | use after free or double free | E0507 / E0596 (const y static son inmutables) | `S03.mal.cfv` |

### Modules and library functions

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| M01 | A stdlib function stores what it receives (cola_encolar) | **open** | use after free or double free | E0382 (push toma el valor) | `M01.mal.cfv` |
| M02 | filtrar() returns a list with the same elements | **open** | use after free or double free | tipos: iter().filter() da &T; hace falta cloned() | `M02.mal.cfv` |
| M03 | mapear() with a function that returns its parameter | **open** | use after free or double free | tipos: map(\|x\| x) sobre &T da &T | `M03.mal.cfv` |
| M04 | a + b: a new list with the same elements | closed (E0043) | use after free or double free | tipos: concat exige Clone | `M04.mal.cfv` |
| M05 | ordenar() returns a list with the same elements | **open** | use after free or double free | sort es en el lugar; sorted exige Clone | `M05.mal.cfv` |

### Expressions

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| U02 | A function returns one of two parameters and the caller mutates that one | closed (E0036) | use after free or double free | E0502 | `U02.mal.cfv` |
| U04 | m["k"] ?? [] yields the map's value and the map is dropped | closed (E0038) | use after free or double free | E0507 / E0505 | `U04.mal.cfv` |

### FFI: C memory

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| O01 | Use C memory after freeing it, outside `inseguro` | closed (E0026) | use after free (C) | solo en unsafe | `O01.mal.cfv` |
| O02 | Free the same C memory twice | closed (E0026) | double free (C) | solo en unsafe | `O02.mal.cfv` |

### inseguro { } pointers

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| Y01 | Read through a pointer (*p) outside `inseguro` | **open** | use after free or double free | E0133 (dereference of raw pointer is unsafe) | `Y01.mal.cfv` |
| Y02 | A pointer to a local leaves the function | **open** | use after free or double free | se permite crear el puntero; usarlo es unsafe y es comportamiento indefinido | `Y02.mal.cfv` |

### simd

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| V01 | A simd assigned to another variable and modified through the first | closed (E0026) | use after free or double free | E0382 | `V01.mal.cfv` |
| V02 | The same simd stored twice in a list | closed (E0026) | use after free or double free | E0382 | `V02.mal.cfv` |

### WebAssembly

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| W01 | The checker also runs when compiling to WebAssembly | closed (compile error) | use after free or double free | E0382 (el mismo en todos los destinos) | `W01.mal.cfv` |
| W02 | In WebAssembly tasks run when created, but the rules are the same | closed (compile error) | use after free or double free | E0382 / E0373 | `W02.mal.cfv` |

### --lib libraries (C calling C-Forge)

| Case | What it does | State | If it compiled | Rust | Test |
|---|---|---|---|---|---|
| O03 | An exported function of a --lib library receives a list from C as its owner (mover) and stores it | closed (compile error) | use after free or double free | extern "C" no acepta Vec<T> (improper_ctypes) | `O03.mal.cfv` |
| O04 | An exported function of a --lib library receives a list from C and stores it | closed (compile error) | use after free or double free | extern "C" no acepta Vec<T> (improper_ctypes) | `O04.mal.cfv` |

<!-- <<< tabla-en -->

## Root causes

| # | What is missing | Cases |
|---|---|---|
| 1 | **A borrowed parameter can be stored or returned as if owned.** Parameters are borrowed by default, but nothing inside the function stops `agregar(global, x)`, `esto.items = x`, `retornar [x, x]` or `retornar l[0]`. The same holds for `esto`, for a received `&mut` and for what a closure receives. | D01, D02, D04, D08, E01, E02, E06, E07, F08, N04, P01, P02, P03, P04, Q01, Q03, R02, R04, X08, M01 |
| 2 | **An element or field written directly as an argument is not checked.** `sea x = a[0]` gives E0043, but `agregar(b, a[0])`, `[a[0]]`, `{"d": p.datos}`, `canal_enviar(c, a[0])`, `mover a[0]` and `m["k"] ?? []` pass. | B01, B06, B09, C01, C05, G04, G05, H05, L02, U04 |
| 3 | **Putting a variable into a list, map, variant or error does not consume it.** | G01, G02, G03, I02, J01 |
| 4 | **The loop variable of `para` and what `coincidir` or `capturar` bind are borrows, yet they can be stored.** | H01, H04, I01, I03, J03 |
| 5 | **A borrow is not tied to its owner when the owner is replaced, or when another function changes it.** Includes a method mutating `esto` without being `mut funcion`. | X01, X04, X05, E03, E04, R03, T03 |
| 6 | **Closures (closed).** The checker tells apart the anonymous function that only reads, the one that mutates and the one that hands out what it captured (callable once), like `Fn`, `FnMut` and `FnOnce`. Without `mover` it is a borrow of what it captures and cannot leave or be stored in a field; with `mover funcion` it takes it. Its parameters are tracked in the body. New error: E0045. | closed: F01, F03, F04, F05, F06, F07, F09, X07, Z03 |
| 7 | **Calls that lose the signature.** Through a variable, a list or map of functions, a value of unknown type or an interface, `mover` and `&mut` are lost. Arguments of one call are not compared with each other. Runtime functions returning a list with the same elements (`filtrar`, `mapear`, `ordenar`, `a + b`) are not marked. | N01, N02, N03, N05, D05, D06, M02, M03, M04, M05 |
| 8 | **Unrecorded consumption and one-off cases.** `mover funcion`, `para x en mover l`, moving a field, `finalmente`, a task result, an async function, a default value, a `comptime` table, `compartido` without `celda`, calling `destruir()` by hand, C memory and pointers (`*p` outside `inseguro`, a pointer to a local leaving the function). | E05, H03, J04, K04, K05, D10, S01, S03, Q02, O01, O02, Y01, Y02 |

**Rejections of valid code: 0.** The one there was (K02: a task with
`mover funcion` created inside a function gave E0027) is fixed.

## Combinations

A form the checker rejects on its own may slip through inside another.
`python3 herramientas/propiedad/combinar.py` writes 14 ownership errors
the checker already rejects (the kernels) inside 22 places of the language
(the contexts: function, method, constructor, `destruir`, closure, closure
inside a method, `si`, `mientras`, `para`, `intentar`, `capturar`,
`finalmente`, task, async function, `inseguro`…) and requires all 308
combinations to keep failing. It runs nothing: it is a static oracle.

- The first run found **13 holes, all in the same place**: the body of a
  task's function was not checked. It is closed and became case K06.
- Today: 308 of 308 closed. With `--check` it is part of `make
  propiedad-check`.
- Not covered: combinations of two *open* forms, and programs that only
  fail when run. Those need the Fuzz Lab ownership engine with the runtime
  verification mode.

## Compared with Rust

The "Rust" column says which error Rust gives for the equivalent program.
What Rust has and C-Forge does not yet: moves in every expression (E0382),
no moving out of an index or a borrowed field (E0507), borrows tied to
their owner with NLL (E0502, E0505, E0506, E0597), comparing the `&mut`s
of one call (E0499), lifetimes in signatures so borrowed data cannot
escape, `Fn` / `FnMut` / `FnOnce` closures (E0373), function types that
keep the signature, full `Send` / `Sync`, `static mut` only in `unsafe`,
no explicit destructor calls (E0040), and raw pointers only in `unsafe`.
Nothing Rust rejects is accepted here on purpose. Texts are immutable and
shared by design (decision 5B).

## What this audit does not prove

- **It is a list of cases, not a proof.** It walks the constructs of
  `docs/SPEC.md`, but a combination of two forms may open a hole neither
  opens alone. That is the job of the Fuzz Lab ownership engine and the
  runtime verification mode, which do not exist yet.
- **Added in the second measurement:** `simd` (V01, V02: closed),
  WebAssembly (W01, W02: closed, the checker runs the same with `--target
  wasm`), `--lib` libraries (O03: closed, an exported function only takes
  numbers, booleans and texts) and `inseguro` pointers (Y01, Y02:
  **open**).
- **Still untested:** the text a `--lib` library returns to C, and the
  JavaScript side of WebAssembly.
- **`copiar()` is deep** (checked at run time).
- Three open cases (E03, F09, S01) break a rule without being a memory
  error on their own; they are counted because combined with others they
  are.

## Plan to close them

1. ~~Cause 6 (closures), starting with the body: the `heapsort` case.~~
   Done.
2. Causes 2 and 3: every expression yielding a non-scalar value is a move
   or a borrow, also as an argument and inside a literal.
3. Causes 1 and 4: check each function body against its signature.
4. Cause 5: tie each borrow to its owner, and record which globals each
   function mutates.
5. Cause 7: a call with an unknown signature treats each non-scalar
   argument as a move; using it afterwards is an error with its fix.
6. Cause 8, case by case.

New errors are warnings with `--propiedad` and become errors in 7.0.
