# Diseño: el revisor de préstamos sobre un árbol («Flujo»)

*English below: [Design: the borrow checker over a tree ("Flujo")](#design-the-borrow-checker-over-a-tree-flujo).*

Estado: **aprobado el 24 de diciembre de 2026**, sin programar. Cambio
sobre la propuesta original: el revisor **no deduce entre funciones**. La
firma de cada función es el contrato
([`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md), parte 1): se revisa cada cuerpo
contra su firma y cada llamada contra la firma del llamado. Donde este
documento dice «resumen», léase «firma declarada»; lo que se deduce del
cuerpo sirve para comprobarla y para que `cforge migrar` la escriba.

## 1. Por qué

El revisor actual (unas 3.400 líneas en `cforge_self.cfv`) recorre la lista
de palabras del programa y reconoce formas (`sea x = …`, `f(x)`, `x.campo =`).
No tiene un árbol ni un grafo de flujo. Dos consecuencias medidas:

- 70 de los 122 casos de la auditoría están abiertos, y la mayoría son
  formas que el recorrido no mira (un argumento, un literal, el cuerpo de
  un método).
- Supone "es un número" cuando ve una cuenta o una comparación. Con esas
  suposiciones apagadas (`CFORGE_PROPIEDAD_SUPONER=0`): la stdlib pasa de
  2.016 errores en 161 módulos a 2.824 en 183, falla 1 de los 50 programas
  de `tests/propiedad/compila` y ninguno de los 122 `.bien.cfv`.

## 2. Las tres capas

```
palabras ──► árbol (AST) ──► nombres y clases ──► Flujo ──► análisis ──► errores
 (lexer)      (analizador)     (resolución)      (bajada)                 │
                                                                          └► puntos de liberación
```

En la 6.30 el generador de código **no cambia**: sigue leyendo las palabras.
El árbol y Flujo los usan el revisor, el modo de verificación y, después, el
optimizador. Así el riesgo queda acotado: si el revisor nuevo falla, el
programa compilado es el mismo de hoy.

### 2.1 El árbol

Un analizador por descenso recursivo que arma un nodo por cada construcción.
Los nodos van en vectores planos (clase, primera y última palabra, hijos),
sin objetos, para que cueste poca memoria.

- Declaraciones: módulo, `importar`, función, clase, método, constructor,
  `destruir`, interfaz, variante, global, `extern`, `comptime`.
- Sentencias: `sea`/`const`, asignación (simple y compuesta), `si`/`sino`,
  `mientras`, `para … en`, `coincidir` con sus patrones,
  `intentar`/`capturar`/`finalmente`, `lanzar`, `retornar`, `romper`,
  `continuar`, `inseguro`, bloque.
- Expresiones: literal, nombre, campo, índice, llamada, llamada a método,
  operadores, `??`, lista, mapa, variante, función anónima (con o sin
  `mover`), `&`, `&mut`, `mover`, `copiar`, `tarea`, `esperar`.

Cada nodo guarda sus palabras de inicio y fin: los mensajes siguen apuntando
a la línea y columna exactas.

**Riesgo principal:** que el analizador nuevo y el generador (que lee las
palabras) entiendan distinto un mismo programa. Dos pruebas lo cierran:

1. El analizador acepta los 1.535 archivos `.cfv` del repositorio.
2. Ida y vuelta: del árbol se vuelven a escribir las palabras y tienen que
   ser idénticas a las originales, archivo por archivo.

### 2.2 Nombres y clases

Una pasada que resuelve cada nombre (local, parámetro, captura, global,
función, clase, módulo) y le da una clase a cada valor:

| Clase | Qué es | Al usarlo |
|---|---|---|
| Escalar | número, booleano, `nulo` | se copia |
| Texto | texto (no se puede modificar) | se copia |
| Dueño | lista, mapa, objeto, función anónima con capturas, `MemoriaC` | se mueve |
| Préstamo | `&x`, `&mut x`, parámetro sin `mover` | vive mientras se use |
| Compartido | `compartido` | se copia la referencia, con sus reglas |

**Regla segura:** lo que no se sabe es Dueño. La clase sale solo de hechos:
el tipo declarado, un literal, un constructor, la tabla del runtime o la
firma de la función llamada. Se eliminan las suposiciones por uso.

### 2.3 Flujo

Una función, método, constructor, `destruir` o función anónima se baja a
un grafo de bloques básicos, como la MIR de Rust.

- **Locales:** numerados. Incluyen parámetros, variables, temporales (cada
  subexpresión que entrega un Dueño tiene el suyo) y el valor de retorno.
- **Lugares:** un local más un camino: `.campo`, `[k]` con índice
  constante, `[*]` con índice no constante, `*` (lo prestado).
  `p.datos[0]` es `p → .datos → [0]`.
- **Operandos:** `copiar(lugar)`, `mover(lugar)`, constante.
- **Sentencias:**
  - `lugar = valor`, donde el valor es un operando, `prestar(lugar, leer)`,
    `prestar(lugar, modificar)`, un agregado (lista, mapa, objeto, variante,
    función anónima con sus capturas) o una operación de escalares;
  - `nace(local)` y `muere(local)`;
  - `soltar(lugar)`: **el punto de liberación**, explícito.
- **Terminadores:** `ir`, `si`, `coincidir`, `llamar(f, argumentos, destino,
  bloque siguiente, bloque de error)`, `retornar`, `lanzar`, `inalcanzable`.

Toda llamada tiene dos salidas: la normal y la de error. La de error va al
`capturar` que la envuelve o a un bloque de limpieza que suelta lo vivo y
sigue lanzando. Así `intentar`, `finalmente`, `romper` dentro de un `para`
y una excepción a mitad de una expresión quedan resueltos por construcción,
no por casos.

Cuando un valor se mueve solo en una rama, la bajada agrega una **bandera
de soltado** (un local booleano) y el `soltar` del final la consulta.

## 3. Los análisis

En este orden, todos sobre el grafo:

1. **Inicialización y movimientos.** Flujo de datos hacia adelante sobre
   lugares: qué está movido con seguridad y qué quizá. Usar algo movido es
   E0026. Mover desde un índice o un campo de algo prestado es E0043.
2. **Vida.** Flujo hacia atrás: en qué puntos se vuelve a usar cada local.
3. **Préstamos, sin alcance léxico (NLL).** El algoritmo del RFC 2094 de
   Rust: cada préstamo tiene una región, que es un conjunto de puntos del
   grafo; las asignaciones y llamadas ponen restricciones entre regiones;
   se resuelve por punto fijo. Un préstamo está activo en un punto si su
   región lo contiene. Cada acceso (leer, modificar, mover, soltar) se
   compara con los préstamos activos sobre lugares que se pisan
   (`p.a` y `p.b` no se pisan; `l[0]` y `l[*]` sí). Con préstamos en dos
   fases, para que `l.agregar(l.largo())` siga compilando.
4. **Salida.** Un préstamo no sale de la función ni se guarda en algo que
   viva más que su dueño (E0038, E0039, E0045).
5. **Resumen de cada función.** C-Forge no tiene anotaciones de vida, así
   que la firma completa se deduce del cuerpo:
   - por parámetro: solo lee · modifica · consume;
   - de qué parámetros toma prestado el retorno, o si entrega un Dueño;
   - qué parámetro queda guardado dentro de cuál;
   - qué globales lee y cuáles modifica (decisión A3);
   - si puede lanzar.

   Los resúmenes se calculan de abajo hacia arriba por el grafo de llamadas;
   la recursión, por punto fijo. Lo declarado (`&mut`, `mover`, tipo de
   retorno) se comprueba contra el cuerpo: es la causa 1 de la auditoría.

## 4. Cada construcción del lenguaje

| Construcción | Cómo queda en Flujo |
|---|---|
| **Función anónima** | Un agregado con sus capturas. El modo de cada captura sale del cuerpo: leer es `prestar(leer)`, modificar es `prestar(modificar)`, consumir es `mover`; `mover funcion` mueve todo. Su resumen dice si se puede llamar muchas veces sin efecto, muchas con efecto o una sola (como `Fn`, `FnMut`, `FnOnce`). |
| **Método** | Una función cuyo primer parámetro es `esto`, prestado para leer o para modificar según el cuerpo o la declaración. |
| **Constructor** | `esto` nace sin iniciar; al final se entrega como Dueño. Leer un campo antes de asignarlo es error. |
| **`destruir`** (B1) | `esto` prestado para modificar; ni `esto` ni sus campos salen. Llamarlo a mano es error. `soltar(x)` es un `soltar` explícito que además deja `x` movido. |
| **Interfaz** | Cada método de interfaz tiene firma completa, como un trait de Rust; cada clase que la implementa se revisa contra esa firma. |
| **Genéricos (`comptime`)** | El revisor corre después de expandir: cada instancia se revisa con sus tipos reales. |
| **Tarea** | Una función anónima que cruza de hilo: lo que captura tiene que ir movido, ser `compartido` o ser un canal. Un préstamo que cruza es E0027. Con esto las 24 carreras se rechazan al compilar. |
| **Canal** | `canal_enviar(c, x)` mueve `x`; `canal_recibir` entrega un Dueño. |
| **Llamada dinámica** | Si el destino tiene firma (variable, lista, mapa, campo o parámetro con funciones conocidas), se usa la unión de los resúmenes posibles. Si de verdad no se sabe: cada argumento no escalar se mueve, puede modificar cualquier global y entrega un Dueño. |
| **Globales** (A3) | Un lugar más. Llamar a una función que modifica una global mientras esa global está prestada es error. |
| **`inseguro`, `*p`, memoria de C** | Los punteros crudos no se siguen. Fuera de `inseguro`, usarlos es aviso con `--propiedad` y error en la 7.0 (C1). `MemoriaC` es un Dueño normal (C2). |
| **FFI y `--lib`** | Una función `extern` sin firma declarada es una llamada dinámica. Lo exportado con `--lib` entrega y recibe Dueños solo con `mover`. |

## 5. Los puntos de liberación

`soltar(lugar)` aparece en Flujo donde muere un Dueño no movido: al final de
su bloque, en cada `retornar`, `romper`, `continuar`, en la salida de error y
al reasignar. Es una tabla (palabra del programa → locales a soltar, con su
bandera) que el generador consulta. Tiene dos usuarios:

- **Modo de verificación** (`--verificar-memoria`), con el recolector
  funcionando: en cada punto, en vez de liberar, se marca el objeto como
  muerto (un bit de su cabecera) y se anota dónde. Cada acceso a un campo,
  un índice o un método comprueba el bit; si está puesto, el programa se
  detiene con "se usa un objeto que murió en ARCHIVO:LÍNEA". Marcarlo dos
  veces también detiene. Como el recolector sigue, la memoria no se reusa y
  nada se corrompe.
- **Quitar el recolector:** los mismos puntos, liberando de verdad.

El motor de propiedad del Fuzz Lab genera programas, los compila con
`--propiedad --verificar-memoria` y los ejecuta: un programa aceptado que se
detiene por un objeto muerto es un hueco del revisor, y pasa a ser un caso
de la auditoría.

## 6. El oráculo y los dos revisores en paralelo

- `CFORGE_REVISOR=viejo` (por defecto al empezar) · `nuevo` · `ambos`.
- Con `ambos` corren los dos y se comparan código de error y línea. Las
  diferencias se listan; no cambian el resultado.
- `make propiedad-check` exige del nuevo: 122 casos, 308 combinaciones y 50
  programas válidos con el mismo resultado o mejor, ningún caso cerrado
  reabierto y 0 rechazos de código válido.
- El viejo se borra cuando el nuevo cierra todo lo que el viejo cierra y la
  comparación sobre la stdlib no deja ninguna diferencia sin explicar.

## 7. Para el optimizador

Flujo es la base que pide el optimizador de IR: de locales a SSA es una
pasada estándar; el análisis de escape usa los préstamos y los resúmenes;
insertar funciones en línea usa el grafo de llamadas ya armado. Lo que el
optimizador agregará después es generar código desde Flujo en vez de desde
las palabras. Eso no entra en la 6.30.

## 8. Cuánto trabajo es

Tamaños estimados en líneas de C-Forge (dialecto nativo); el revisor actual
tiene unas 3.400.

| Etapa | Qué entrega | Líneas | Prueba de cierre |
|---|---|---|---|
| 1 | Analizador y árbol | 3.500 | 1.535 archivos aceptados, ida y vuelta idéntica |
| 2 | Nombres y clases, con la regla segura | 1.500 | Mismas clases que el revisor viejo donde este las sabe |
| 3 | Bajada a Flujo (con errores y banderas de soltado) | 3.000 | Volcado legible (`cforge flujo archivo.cfv`) y pruebas por construcción |
| 4 | Movimientos y vida | 1.000 | Casos de E0026 y E0043 del oráculo |
| 5 | Préstamos NLL, salida y resúmenes | 2.500 | Oráculo completo en modo `ambos` |
| 6 | Mensajes paso a paso, ES/EN, `migrar` | 1.500 | `tests/explicar`, `tests/migrar` |
| 7 | Modo de verificación y motor del Fuzz Lab | 1.000 | 0 en suite, stdlib, ejemplos y benchmarks |
| 8 | Cerrar las causas que queden y borrar el viejo | — | 0 abiertos |

Total: unas 14.000 líneas, cuatro veces el revisor actual. Es el cambio más
grande del compilador desde que se compila a sí mismo. Las etapas 1 a 3 no
cierran ningún caso por sí solas; los casos empiezan a cerrarse en la 4.

### Riesgos

- **La stdlib va a dar más errores antes de dar menos.** Con la regla segura
  ya medí 2.824. El arreglo es declarar tipos en la stdlib, no relajar la
  regla.
- **Tiempo de compilación.** Hoy el revisor tarda 31,8 s sobre toda la
  stdlib. Meta: no más que eso. Se mide en cada etapa.
- **Tamaño de `cforge`.** Crece; el "hola" no (el revisor no va en los
  programas).
- **El generador sigue sobre palabras.** La tabla de puntos de liberación
  une los dos mundos. Si esa unión resulta frágil, lo aviso con números
  antes de quitar el recolector.

## 9. Decidido (24 de diciembre de 2026)

1. **Firmas obligatorias en todas las funciones**, no solo en lo publicado.
   Con `--propiedad`, una firma incompleta es aviso; en la 7.0, error.
2. **La opción** se llama `--verificar-memoria` (`--verify-memory`).
3. **Reporte al cerrar cada etapa**, con su prueba de cierre, el tiempo del
   revisor sobre la stdlib (meta: no más de 31,8 s), los errores de la
   stdlib y la tabla de la auditoría.

## 10. Etapa 1 cerrada: el analizador y el árbol (24 de diciembre de 2026)

`bootstrap/nativo/arbol.cfv` (unas 1.500 líneas, bastante menos de las 3.500
estimadas: la gramática del generador resultó más regular de lo previsto).
Reproduce la gramática del generador de código sobre las palabras originales
del programa, con las marcas de propiedad. No cambia qué programas compilan:
solo corre con `CFORGE_ARBOL=1`.

**Prueba de cierre** (`python3 herramientas/propiedad/arbol_corpus.py --check`,
parte de `make propiedad-check`, y un paso en el CI de Linux ARM64, macOS
Intel, macOS Apple Silicon y Windows x64):

1. **Aceptación.** De los 1.539 archivos `.cfv` del repositorio, 1.523 arman
   su árbol. 7 se rechazan y el compilador también los rechaza (son pruebas
   de errores de sintaxis). 9 no llegan al árbol porque no son programas
   sueltos: importan un módulo que no existe en el repositorio o hay que
   generarles un enlace antes. Las fuentes del compilador y del runtime, que
   tampoco son programas sueltos, se analizan compilando el compilador para
   Linux, Windows y macOS.
2. **Ida y vuelta.** Cada nodo vuelve a escribir sus palabras a partir de su
   estructura (no de su tramo), y el resultado se compara palabra por
   palabra con el original. Idéntico en los 1.523 y en las tres listas de
   fuentes del compilador.
3. **Comparación con el generador.** La ida y vuelta prueba que el árbol no
   pierde palabras, no que las agrupe como el generador. Por eso el
   generador anota dónde empieza cada sentencia que compila y de dónde a
   dónde llega cada expresión, y se comprueba que el árbol tiene lo mismo.
   En todo el repositorio: 4,9 millones de sentencias y 12,4 millones de
   expresiones, todas iguales (los números son altos porque cada programa
   incluye el runtime).

**Lo que esta prueba no cubre:**

- El generador solo compila las funciones que el programa usa, así que la
  comparación del punto 3 cubre el código alcanzable de cada programa.
- Las funciones que compila el modo turbo (casi todo el compilador y el
  runtime) no pasan por el generador general: en ellas solo valen los
  puntos 1 y 2.
- Quedan como tramos sin analizar por dentro (se guardan tal cual): los
  tipos anotados, los `enum`, las interfaces, los `extern`, los atributos
  `#[…]` y los patrones de `coincidir` que empiezan con un nombre. La etapa
  2 los necesita y los abre.
- Los textos con `{expresión}` dentro son una hoja: lo interpolado todavía
  no se analiza.

### Lo que la gramática de hoy acepta y sorprende

Encontrado al reproducir el generador. **No se cambió nada:** cambiarlo
cambia qué programas compilan, y eso lo decide Vemoris. `tests/arbol/` fija
lo que hacen hoy.

| Programa | Qué hace hoy | Por qué |
|---|---|---|
| `sea x = l` y en la línea siguiente `[1]` | `x` vale `l[1]` | Un `[` después de una expresión siempre es un índice, aunque esté en otra línea |
| `sea h = g` y en la línea siguiente `(3)` | `h` vale `g(3)` | Un nombre seguido de `(` siempre es una llamada, aunque esté en otra línea. (Después de cualquier otra expresión, la llamada sí exige la misma línea) |
| `retornar` y en la línea siguiente `5` | retorna 5 | `retornar` solo queda vacío ante `}` o `;` |
| `sea b = a` y en la línea siguiente `-2` | `b` vale `a - 2` | Un operador binario al principio de una línea continúa la expresión anterior |

**Decidido el 25 de diciembre de 2026 (cambio 8 de la 7.0,
`COMPATIBILIDAD.md`):** una línea termina la sentencia, salvo dentro de
paréntesis o corchetes abiertos o si termina en un operador o una coma.
Aviso desde la 6.30 y error en la 7.0. Medido con
`python3 herramientas/propiedad/uniones.py` sobre los 1.539 archivos: las
cuatro formas de la tabla no aparecen en ningún archivo fuera de
`tests/arbol/`; hay 7 líneas que empiezan con otro operador (`+`), 4 en
`stdlib/auth.cfv` y 3 en `site/generar.cfv`, y ninguna que empiece con `.`.

Además, dos decisiones del generador dependen de qué nombres existen y no
solo de la forma: `Nombre<T>(…)` se lee como genérico solo si `Nombre` no es
una variable, y un patrón de `coincidir` que empieza con un nombre es una
variante o un valor según si ese nombre es una variable. El árbol guarda las
dos formas sin decidir; se resuelven en la etapa 2, que conoce los nombres.

### Tiempo

El árbol y sus dos comprobaciones solo corren con `CFORGE_ARBOL=1`.
`cforge check` sobre los 486 módulos de la stdlib: 110 s sin el árbol y 164 s
con el árbol, la ida y vuelta y la comparación.

**Corrección del método:** el «31,8 s» de los reportes anteriores no lo pude
reproducir. Medido ahora de la misma forma en los dos puntos
(`python3 herramientas/propiedad/portar_stdlib.py`, tiempo total, dos
corridas alternadas): 46,1 y 46,8 s en el commit del reporte anterior
(`4d107fd`), y 47,5 y 49,0 s ahora. Esa es la medida que se sigue usando.

## 11. Etapa 2, primera parte: tipos, declaraciones y nombres (26 de diciembre de 2026)

**Sin tramos sin abrir.** Los tipos anotados, `enum`, los patrones de
`coincidir`, las cabeceras de función y de clase, `extern`, las interfaces y
los atributos ya son nodos (clases 55 a 66 de `arbol.cfv`). Medido sobre los
190 módulos de `stdlib/`: de 1.104 tramos opacos con 17.825 palabras a 0.

**Nombres** (`bootstrap/nativo/nombres.cfv`). Una pasada resuelve cada nombre
y lo deja anotado en su nodo: local, parámetro, captura, global, función,
clase, enum, externa, `esto` o «no se declara en el programa». También decide
las dos formas que el árbol guardaba sin decidir: `Nombre<T>(…)` y el patrón
que es un nombre solo.

**Prueba de cierre de esta parte:** con `CFORGE_ARBOL=1` el generador anota
cada nombre que resuelve y se coteja con la pasada nueva, también cuando lo
resuelve lejos de donde está escrito (al guardar en `nombre = valor`, al
cerrar una función anónima, al dar el valor por defecto a un parámetro) o
dentro de un texto. `python3 herramientas/propiedad/arbol_corpus.py --check`
exige 0 distintos y 0 sin cotejar. Medido el 27 de diciembre de 2026 sobre
1.547 archivos: 1.367 comparados, con 15.766.788 nombres resueltos igual que
el generador, 0 distintos y 0 sin cotejar; 7.587.684 sentencias y 19.475.466
expresiones agrupadas igual. Los otros 180 no son programas que compilen
solos (164 pruebas de errores y fuentes del compilador, que se analizan
aparte; 7 que el compilador rechaza; 9 sin árbol).

Lo que este cotejo encontró y quedó corregido:

- **Textos con interpolación.** `"hola {nombre}"` usa la variable `nombre`.
  Que un `{…}` interpole depende de los nombres (si no hay tal variable o
  función, queda como texto), así que se decide en esta pasada con las
  mismas reglas del generador, y el generador anota cada interpolación que
  abre para comprobar que son las mismas. Cada expresión abierta tiene su
  propio árbol, colgado del nodo del texto.
- **Funciones asíncronas.** El generador reescribe
  `async funcion f(…) { cuerpo }` como
  `funcion f(…) { retornar tarea(funcion() { cuerpo }) }`. El árbol se arma
  ahora sobre esa misma forma: el cuerpo corre en otro hilo y captura los
  parámetros. Las palabras que agrega la reescritura (4 expresiones por
  función) no se comparan una por una: figuran como «sin comparar».
- **Módulos que no compilan solos** (los de `stdlib/` con `&mut`): se
  comparan importándolos (292) o con el revisor de préstamos encendido.

Reglas que el cotejo obligó a escribir, porque el generador ya las tenía:

- Una variable global tapa a una función del mismo nombre.
- En el dialecto nativo del compilador, un `sea` de lo más alto es un local
  del arranque, no un global.
- Una función con nombre no ve las variables de la función que la rodea; una
  anónima sí, y eso es una captura.
- En `sea f = funcion(…) { … }`, `f` ya existe dentro de la función.
- `esto` es un parámetro más del método (y se captura como cualquier otro).

**Corrección a la herramienta:** `arbol_corpus.py` contaba como bueno un
archivo en el que el compilador se detenía después de armar el árbol y antes
de la comparación con el generador, y también los módulos de `stdlib/` que
no compilan solos (401: usan `&mut` y piden el revisor de préstamos). Ahora
exige la comparación, compara esos módulos importándolos y
`tests/arbol/prueba.sh` comprueba con dos compiladores de mentira que la
herramienta falla si el compilador se detiene antes.

## 12. Etapa 2, segunda parte: la clase de cada valor (27 de diciembre de 2026)

`bootstrap/nativo/clases.cfv` le da su clase a cada variable que se declara,
solo con hechos: el tipo anotado, un literal, un constructor, la tabla del
runtime, el tipo de retorno declarado de la función llamada o, si no lo
declara, lo que entregan todos sus `retornar`. Lo demás es Dueño por la
regla segura.

Dos reglas que salieron al escribirla, porque el lenguaje es dinámico:

- `sea x = nulo` no dice qué va a guardar `x`: es Dueño por la regla segura.
- Una variable que más abajo recibe un valor de otra clase (`sea c = 1` y
  después `c = lista`) es Dueño por la regla segura. Se repite hasta que
  nada cambie.

**Prueba de cierre:** con `--propiedad` y `CFORGE_ARBOL=1` el revisor viejo
anota la clase de cada variable que declara y se compara por la palabra
donde se declara. Lo que no puede pasar es que el viejo diga «dueña» y la
pasada nueva diga «se copia». Medido sobre los 167 módulos de `stdlib/` en
los que corre el revisor viejo (el preludio se cuenta una vez por módulo):

| El revisor viejo dice | La pasada nueva dice | Declaraciones |
|---|---|---|
| escalar | escalar | 39.028 |
| escalar | Dueño (regla segura) | 43.697 |
| escalar | Préstamo (parámetro sin tipo) | 18.656 |
| texto | texto | 8.420 |
| texto | escalar o Dueño | 6.500 |
| dueña | Dueño | 32.072 |
| dueña | se copia | 15 |
| parámetro prestado | Préstamo | 100.788 |

De los 15 de «dueña → se copia» están revisados los de `gl.cfv` e `io.cfv`:
unos llevan el tipo anotado (`sea contenido: texto = …`) y otros guardan el
identificador que devuelve una función del runtime cuyo cuerpo retorna el
resultado de una llamada a C (`gl3d_shader`, `gl3d_vbo`). En los dos casos
la clase sale de un hecho. Los 2 que aparecen al compilar `libusb.cfv` son
`sea t = si(cond, 32, 0)`: las dos ramas son números.

**Lo que esto anuncia:** el revisor viejo daba por escalares 43.697
declaraciones que con la regla segura son Dueño (suponía por el uso). Cada
una es un posible error de más en las etapas 4 y 5. Bajan con más hechos:
tipos anotados en la biblioteca estándar y la tabla del runtime.

**Tiempo y memoria** (cinco corridas alternadas, programa de 24.000 líneas,
Xeon de 2,30 GHz con 2 núcleos): sin las pasadas 0,223 s y 76 MB; con árbol,
nombres, clases y los cotejos 0,394 s y 137 MB (+77 % y +61 MB). Las clases
se calculan por función y solo se repiten las que llaman a una función que
cambió. Límite propuesto para las 8 etapas: no más de +100 % de tiempo ni
+150 MB en este programa.

## 13. Etapa 3, primera parte: la bajada a Flujo (27 de diciembre de 2026)

`bootstrap/nativo/flujo.cfv` baja cada función de lo más alto del programa a
un grafo de bloques: locales numerados con su clase, lugares (`x.campo`,
`x[0]`, `x[*]`), operandos (`copiar`, `mover`, `prestar`, `prestar para
modificar`, constante), `nace`, `muere`, `soltar` explícito, y los
terminadores `ir`, `si`, `llamar` (con su salida normal y su salida de
error), `retornar` y `lanzar`. Con `CFORGE_ARBOL=flujo CFORGE_FLUJO=nombre`
se vuelca legible; `tests/flujo/basico.cfv` lo comprueba por construcción.

Baja todas las formas del lenguaje: `sea`, asignaciones (también a campos,
elementos y `*a`), `op=`, llamadas, literales, `si`/`sino`, `si |n|`,
`mientras`, `para` (la variable es un préstamo de cada elemento; con `mover`,
el elemento), `romper`, `continuar`, `retornar`, `lanzar`,
`intentar`/`capturar`/`finalmente`, `coincidir` (lo que liga un patrón es un
préstamo de lo que se mira), `??`, `? :`, `si(a, b, c)`, rebanadas y
funciones anónimas (un valor que lleva lo que captura, y su cuerpo como una
función más). También los métodos (con `esto`), el código suelto del
programa, los globales y las capturas como lugares. Un error en una llamada
va a una cadena de bloques que suelta lo vivo y sigue lanzando, o entra al
`capturar` que envuelve.

**Medido** (27 de diciembre de 2026): en los 486 módulos de `stdlib/`, sin
el preludio, 33.790 funciones y 358.197 sentencias bajadas, 0 sin bajar. En
ejemplos, pruebas, benchmarks y sitio, 985 archivos con 0 sin bajar (otros
14 no llegan a compilar por otras razones). `arbol_corpus.py --check` lo
exige: falla si algo queda «SIN BAJAR».

**Detalle de la bajada.** Los temporales están entre los vivos mientras
dura su sentencia y mueren al terminarla; el que todavía guarda un Dueño se
suelta (el resultado de una llamada que nadie recibe). `retornar`, `romper`
y `continuar` corren antes los `finalmente` que tienen abiertos. Un error
dentro de un `intentar` suelta lo que nació adentro y después entra a su
`capturar`. `cforge flujo archivo.cfv [función]` (o `flow`) muestra el grafo
de las funciones del archivo.

**Banderas de soltado: pasan a la etapa 4.** La bajada pone un `soltar` en
cada salida para cada Dueño vivo, se haya movido o no. Cuál de esos `soltar`
no hace nada, cuál suelta siempre y cuál necesita una bandera lo sabe el
análisis de movimientos, que es la etapa 4; Rust hace lo mismo y en ese
orden. Ponerlas antes sería adivinar.

**Pruebas por construcción:** `tests/flujo/basico.cfv` (bucles, movimientos,
la cadena de error), `control.cfv` (`para`, `??`, función anónima,
`intentar`), `area.esperado` (`coincidir`, por la orden `cforge flujo`) y
`detalle.cfv` (un método con `esto`, un global, `finalmente` con `retornar`
adentro y una captura con `mover`). Al revisar a mano el grafo de
`detalle.cfv` salieron dos errores de la bajada, ya corregidos: un error
dentro de un `finalmente` que corre por un `retornar` volvía a entrar a su
propio `intentar`, y un global tenía un lugar en el arranque y otro distinto
en las funciones.

**Tiempo y memoria** (mismo programa y máquina): 0,478 s contra 0,269 s
(+78 %) y 147 MB contra 76 MB (+71 MB), con los cotejos. Se baja solo el
código del lenguaje; el runtime en dialecto nativo no.

---

# Design: the borrow checker over a tree ("Flujo")

Status: **approved on December 24, 2026**, not implemented. Change from
the original proposal: the checker **infers nothing across functions**. Each
function's signature is the contract
([`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md), part 1): each body is checked
against its signature and each call against the callee's. Where this
document says "summary", read "declared signature"; what is inferred from
the body is used to check it and to let `cforge migrar` write it.

## 1. Why

The current checker (about 3,400 lines in `cforge_self.cfv`) walks the
program's token list and recognizes shapes (`sea x = …`, `f(x)`,
`x.campo =`). It has no tree and no control-flow graph. Two measured
consequences:

- 70 of the 122 audit cases are open, most of them shapes the walk never
  looks at (an argument, a literal, a method body).
- It assumes "this is a number" when it sees arithmetic or a comparison.
  With those assumptions off (`CFORGE_PROPIEDAD_SUPONER=0`): the stdlib goes
  from 2,016 errors in 161 modules to 2,824 in 183, 1 of the 50 programs in
  `tests/propiedad/compila` fails and none of the 122 `.bien.cfv`.

## 2. The three layers

```
tokens ──► tree (AST) ──► names and classes ──► Flujo ──► analyses ──► errors
(lexer)     (parser)        (resolution)       (lowering)               │
                                                                        └► release points
```

In 6.30 the code generator **does not change**: it still reads tokens. The
tree and Flujo are used by the checker, the verification mode and, later,
the optimizer. That bounds the risk: if the new checker is wrong, the
compiled program is the same as today.

### 2.1 The tree

A recursive-descent parser building one node per construct. Nodes live in
flat vectors (kind, first and last token, children), no objects, to keep
memory low.

- Declarations: module, `importar`, function, class, method, constructor,
  `destruir`, interface, variant, global, `extern`, `comptime`.
- Statements: `sea`/`const`, assignment (plain and compound), `si`/`sino`,
  `mientras`, `para … en`, `coincidir` and its patterns,
  `intentar`/`capturar`/`finalmente`, `lanzar`, `retornar`, `romper`,
  `continuar`, `inseguro`, block.
- Expressions: literal, name, field, index, call, method call, operators,
  `??`, list, map, variant, anonymous function (with or without `mover`),
  `&`, `&mut`, `mover`, `copiar`, `tarea`, `esperar`.

Each node keeps its first and last token, so messages still point at the
exact line and column.

**Main risk:** the new parser and the generator (which reads tokens)
disagreeing about a program. Two tests close it:

1. The parser accepts the 1,535 `.cfv` files in the repository.
2. Round trip: tokens are written back from the tree and must be identical
   to the original, file by file.

### 2.2 Names and classes

One pass resolving every name (local, parameter, capture, global, function,
class, module) and giving every value a class:

| Class | What it is | When used |
|---|---|---|
| Scalar | number, boolean, `nulo` | copied |
| Text | text (immutable) | copied |
| Owner | list, map, object, capturing anonymous function, `MemoriaC` | moved |
| Borrow | `&x`, `&mut x`, parameter without `mover` | lives while used |
| Shared | `compartido` | reference copied, under its own rules |

**Safe rule:** what is unknown is an Owner. A class comes only from facts:
the declared type, a literal, a constructor, the runtime table or the
callee's signature. Guessing from usage is removed.

### 2.3 Flujo

A function, method, constructor, `destruir` or anonymous function is lowered
to a graph of basic blocks, like Rust's MIR.

- **Locals:** numbered. Parameters, variables, temporaries (every
  subexpression yielding an Owner gets one) and the return value.
- **Places:** a local plus a path: `.field`, `[k]` for a constant index,
  `[*]` for a non-constant one, `*` (the borrowed thing). `p.datos[0]` is
  `p → .datos → [0]`.
- **Operands:** `copy(place)`, `move(place)`, constant.
- **Statements:**
  - `place = value`, where the value is an operand, `borrow(place, read)`,
    `borrow(place, write)`, an aggregate (list, map, object, variant,
    anonymous function with its captures) or a scalar operation;
  - `born(local)` and `dies(local)`;
  - `release(place)`: **the release point**, explicit.
- **Terminators:** `goto`, `if`, `match`, `call(f, arguments, destination,
  next block, error block)`, `return`, `throw`, `unreachable`.

Every call has two exits: normal and error. The error exit goes to the
enclosing `capturar` or to a cleanup block that releases what is live and
keeps throwing. So `intentar`, `finalmente`, `romper` inside a `para` and an
exception in the middle of an expression are handled by construction, not
case by case.

When a value is moved on only one branch, lowering adds a **release flag**
(a boolean local) that the final `release` consults.

## 3. The analyses

In this order, all over the graph:

1. **Initialization and moves.** Forward data flow over places: what is
   definitely moved and what is maybe moved. Using a moved value is E0026.
   Moving out of an index or a field of something borrowed is E0043.
2. **Liveness.** Backward flow: at which points each local is used again.
3. **Borrows, non-lexical (NLL).** The algorithm of Rust's RFC 2094: every
   borrow has a region, a set of graph points; assignments and calls add
   constraints between regions; solved by fixpoint. A borrow is active at a
   point if its region contains it. Each access (read, write, move, release)
   is checked against active borrows on overlapping places (`p.a` and `p.b`
   do not overlap; `l[0]` and `l[*]` do). With two-phase borrows, so
   `l.agregar(l.largo())` keeps compiling.
4. **Escape.** A borrow does not leave the function and is not stored in
   something that outlives its owner (E0038, E0039, E0045).
5. **Per-function summary.** C-Forge has no lifetime annotations, so the
   full signature is inferred from the body:
   - per parameter: only reads · mutates · consumes;
   - which parameters the return value borrows from, or whether it is an
     Owner;
   - which parameter ends up stored inside which;
   - which globals it reads and which it mutates (decision A3);
   - whether it can throw.

   Summaries are computed bottom-up over the call graph; recursion by
   fixpoint. What is declared (`&mut`, `mover`, return type) is checked
   against the body: that is audit cause 1.

## 4. Each language construct

| Construct | In Flujo |
|---|---|
| **Anonymous function** | An aggregate with its captures. Each capture's mode comes from the body: read is `borrow(read)`, mutate is `borrow(write)`, consume is `move`; `mover funcion` moves everything. Its summary says whether it can be called many times without effect, many with effect, or once (like `Fn`, `FnMut`, `FnOnce`). |
| **Method** | A function whose first parameter is `esto`, borrowed for reading or writing according to the body or the declaration. |
| **Constructor** | `esto` is born uninitialized and handed out as an Owner at the end. Reading a field before assigning it is an error. |
| **`destruir`** (B1) | `esto` borrowed for writing; neither `esto` nor its fields leave. Calling it by hand is an error. `soltar(x)` is an explicit `release` that also leaves `x` moved. |
| **Interface** | Each interface method has a full signature, like a Rust trait; every implementing class is checked against it. |
| **Generics (`comptime`)** | The checker runs after expansion: each instance is checked with its real types. |
| **Task** | An anonymous function crossing threads: captures must be moved, `compartido` or a channel. A borrow crossing is E0027. This rejects the 24 races at compile time. |
| **Channel** | `canal_enviar(c, x)` moves `x`; `canal_recibir` yields an Owner. |
| **Dynamic call** | If the target has a signature (variable, list, map, field or parameter holding known functions), the union of possible summaries is used. If truly unknown: every non-scalar argument is moved, any global may be mutated and an Owner is returned. |
| **Globals** (A3) | One more place. Calling a function that mutates a global while that global is borrowed is an error. |
| **`inseguro`, `*p`, C memory** | Raw pointers are not tracked. Outside `inseguro`, using them is a warning with `--propiedad` and an error in 7.0 (C1). `MemoriaC` is a normal Owner (C2). |
| **FFI and `--lib`** | An `extern` function without a declared signature is a dynamic call. What `--lib` exports gives and takes Owners only with `mover`. |

## 5. Release points

`release(place)` appears in Flujo where an unmoved Owner dies: at the end of
its block, at every `retornar`, `romper`, `continuar`, on the error exit and
on reassignment. It is a table (program token → locals to release, with
their flag) that the generator consults. It has two users:

- **Verification mode** (`--verify-memory`), with the collector running: at
  each point, instead of freeing, the object is marked dead (one header bit)
  and the location is recorded. Every field, index or method access checks
  the bit; if set, the program stops with "using an object that died at
  FILE:LINE". Marking twice also stops. Since the collector keeps running,
  memory is not reused and nothing is corrupted.
- **Removing the collector:** the same points, really freeing.

The Fuzz Lab ownership engine generates programs, compiles them with
`--propiedad --verify-memory` and runs them: an accepted program that stops
on a dead object is a hole in the checker, and becomes an audit case.

## 6. The oracle and both checkers side by side

- `CFORGE_REVISOR=viejo` (default at first) · `nuevo` · `ambos`.
- With `ambos` both run and error code and line are compared. Differences
  are listed; they do not change the result.
- `make propiedad-check` requires of the new one: 122 cases, 308
  combinations and 50 valid programs with the same result or better, no
  closed case reopened and 0 rejections of valid code.
- The old one is deleted when the new one closes everything the old one
  closes and the stdlib comparison leaves no unexplained difference.

## 7. For the optimizer

Flujo is the base the IR optimizer needs: locals to SSA is a standard pass;
escape analysis uses borrows and summaries; inlining uses the call graph
already built. What the optimizer adds later is generating code from Flujo
instead of from tokens. That is not part of 6.30.

## 8. How much work

Estimated sizes in lines of C-Forge (native dialect); the current checker is
about 3,400.

| Stage | Delivers | Lines | Closing test |
|---|---|---|---|
| 1 | Parser and tree | 3,500 | 1,535 files accepted, identical round trip |
| 2 | Names and classes, with the safe rule | 1,500 | Same classes as the old checker where it knows them |
| 3 | Lowering to Flujo (with error exits and release flags) | 3,000 | Readable dump (`cforge flujo file.cfv`) and per-construct tests |
| 4 | Moves and liveness | 1,000 | Oracle cases for E0026 and E0043 |
| 5 | NLL borrows, escape and summaries | 2,500 | Full oracle in `ambos` mode |
| 6 | Step-by-step messages, ES/EN, `migrar` | 1,500 | `tests/explicar`, `tests/migrar` |
| 7 | Verification mode and Fuzz Lab engine | 1,000 | 0 on suite, stdlib, examples and benchmarks |
| 8 | Close remaining causes and delete the old checker | — | 0 open |

Total: about 14,000 lines, four times the current checker. It is the largest
compiler change since it became self-hosted. Stages 1 to 3 close no case by
themselves; cases start closing at stage 4.

### Risks

- **The stdlib will show more errors before fewer.** With the safe rule I
  already measured 2,824. The fix is declaring types in the stdlib, not
  relaxing the rule.
- **Compile time.** Today the checker takes 31.8 s over the whole stdlib.
  Goal: no more than that. Measured at every stage.
- **Size of `cforge`.** It grows; "hello" does not (the checker is not in
  programs).
- **The generator stays on tokens.** The release-point table joins the two
  worlds. If that join proves fragile, I will report it with numbers before
  removing the collector.

## 9. Decided (December 24, 2026)

1. **Mandatory signatures on every function**, not only published ones.
   With `--propiedad`, an incomplete signature is a warning; in 7.0, an
   error.
2. **The option** is `--verify-memory` (`--verificar-memoria`).
3. **A report at the end of each stage**, with its closing test, the
   checker's time over the stdlib (goal: no more than 31.8 s), the stdlib
   errors and the audit table.

## 10. Stage 1 closed: the parser and the tree (December 24, 2026)

`bootstrap/nativo/arbol.cfv` (about 1,500 lines, well under the 3,500
estimated: the generator's grammar turned out more regular than expected).
It reproduces the code generator's grammar over the program's original
tokens, ownership marks included. It does not change which programs compile:
it only runs with `CFORGE_ARBOL=1`.

**Closing test** (`python3 herramientas/propiedad/arbol_corpus.py --check`,
part of `make propiedad-check`, and a CI step on Linux ARM64, macOS Intel,
macOS Apple Silicon and Windows x64):

1. **Acceptance.** Of the repository's 1,539 `.cfv` files, 1,523 build their
   tree. 7 are rejected and the compiler rejects them too (syntax-error
   tests). 9 never reach the tree because they are not standalone programs:
   they import a module that is not in the repository or need a binding
   generated first. The compiler and runtime sources, not standalone
   programs either, are parsed by compiling the compiler for Linux, Windows
   and macOS.
2. **Round trip.** Each node writes its tokens back from its structure (not
   its span), and the result is compared token by token with the original.
   Identical on the 1,523 and on the three compiler source lists.
3. **Comparison with the generator.** The round trip proves the tree loses
   no tokens, not that it groups them like the generator. So the generator
   records where each statement it compiles starts and where each
   expression starts and ends, and the tree is checked to have the same.
   Across the repository: 4.9 million statements and 12.4 million
   expressions, all equal (the numbers are high because every program
   includes the runtime).

**What this test does not cover:**

- The generator only compiles the functions a program uses, so point 3
  covers each program's reachable code.
- Functions compiled by turbo mode (most of the compiler and the runtime)
  do not go through the general generator: only points 1 and 2 hold there.
- Kept as unparsed spans (stored verbatim): annotated types, `enum`s,
  interfaces, `extern`s, `#[…]` attributes and `coincidir` patterns starting
  with a name. Stage 2 needs them and opens them.
- Texts with `{expression}` inside are a leaf: the interpolated part is not
  parsed yet.

### What today's grammar accepts and surprises

Found while reproducing the generator. **Nothing was changed:** changing it
changes which programs compile, which is Vemoris's call. `tests/arbol/` pins
today's behaviour.

| Program | What it does today | Why |
|---|---|---|
| `sea x = l` and on the next line `[1]` | `x` is `l[1]` | A `[` after an expression is always an index, even on another line |
| `sea h = g` and on the next line `(3)` | `h` is `g(3)` | A name followed by `(` is always a call, even on another line. (After any other expression, a call does require the same line) |
| `retornar` and on the next line `5` | returns 5 | `retornar` is only empty before `}` or `;` |
| `sea b = a` and on the next line `-2` | `b` is `a - 2` | A binary operator at the start of a line continues the previous expression |

**Decided on December 25, 2026 (change 8 of 7.0, `COMPATIBILIDAD.md`):** a
line ends the statement, unless inside open parentheses or brackets or
ending with an operator or a comma. Warning from 6.30 and error in 7.0.
Measured with `python3 herramientas/propiedad/uniones.py` over the 1,539
files: the four shapes in the table appear in no file outside
`tests/arbol/`; 7 lines start with another operator (`+`), 4 in
`stdlib/auth.cfv` and 3 in `site/generar.cfv`, and none starts with `.`.

Also, two generator decisions depend on which names exist and not only on
shape: `Nombre<T>(…)` is read as a generic only if `Nombre` is not a
variable, and a `coincidir` pattern starting with a name is a variant or a
value depending on whether that name is a variable. The tree keeps both
forms undecided; stage 2, which knows the names, resolves them.

### Time

The tree and its two checks only run with `CFORGE_ARBOL=1`. `cforge check`
over the 486 stdlib modules: 110 s without the tree and 164 s with the tree,
the round trip and the comparison.

**Method correction:** I could not reproduce the "31.8 s" of earlier
reports. Measured now the same way at both points
(`python3 herramientas/propiedad/portar_stdlib.py`, total time, two
alternating runs): 46.1 and 46.8 s at the previous report's commit
(`4d107fd`), and 47.5 and 49.0 s now. That is the measure used from here on.

## 11. Stage 2, first part: types, declarations and names (December 26, 2026)

**No unopened spans.** Annotated types, `enum`, `coincidir` patterns,
function and class headers, `extern`, interfaces and attributes are now
nodes (classes 55 to 66 in `arbol.cfv`). Measured over the 190 modules in
`stdlib/`: from 1,104 opaque spans with 17,825 words down to 0.

**Names** (`bootstrap/nativo/nombres.cfv`). One pass resolves every name and
records it on its node: local, parameter, capture, global, function, class,
enum, external, `esto` or "not declared in the program". It also settles the
two forms the tree kept undecided: `Nombre<T>(…)` and a pattern that is a
single name.

**Closing test for this part:** with `CFORGE_ARBOL=1` the code generator
records every name it resolves and that is checked against the new pass,
also when it resolves the name away from where it is written (when storing
in `name = value`, when closing an anonymous function, when giving a
parameter its default value) or inside a string.
`python3 herramientas/propiedad/arbol_corpus.py --check` requires 0
different and 0 unchecked. Measured on December 27, 2026 over 1,547 files:
1,367 compared, with 15,766,788 names resolved the same way as the
generator, 0 different and 0 unchecked; 7,587,684 statements and 19,475,466
expressions grouped the same way. The other 180 are not programs that
compile on their own (164 error tests and compiler sources, which are
analyzed separately; 7 the compiler rejects; 9 with no tree).

What this check found, now fixed:

- **Interpolated strings.** `"hola {nombre}"` uses the variable `nombre`.
  Whether a `{…}` interpolates depends on the names (with no such variable
  or function it stays as text), so it is decided in this pass with the
  generator's own rules, and the generator records every interpolation it
  opens to check they are the same ones. Each opened expression has its own
  tree, attached to the string's node.
- **Async functions.** The generator rewrites
  `async funcion f(…) { body }` as
  `funcion f(…) { retornar tarea(funcion() { body }) }`. The tree is now
  built on that same form: the body runs in another thread and captures the
  parameters. The words the rewrite adds (4 expressions per function) are
  not compared one by one: they show up as "sin comparar".
- **Modules that do not compile on their own** (the ones in `stdlib/` with
  `&mut`): they are compared by importing them (292) or with the borrow
  checker on.

Rules the check forced into the pass, because the generator already had
them:

- A global variable hides a function with the same name.
- In the compiler's native dialect, a top-level `sea` is a local of the
  entry code, not a global.
- A named function does not see the variables of the enclosing function; an
  anonymous one does, and that is a capture.
- In `sea f = funcion(…) { … }`, `f` already exists inside the function.
- `esto` is one more parameter of the method (and is captured like any
  other).

**Fix to the tool:** `arbol_corpus.py` counted as good a file where the
compiler stopped after building the tree and before the comparison with the
generator, and also the `stdlib/` modules that do not compile on their own
(401: they use `&mut` and ask for the borrow checker). It now requires the
comparison, compares those modules by importing them, and
`tests/arbol/prueba.sh` checks with two fake compilers that the tool fails
if the compiler stops early.

## 12. Stage 2, second part: the class of every value (December 27, 2026)

`bootstrap/nativo/clases.cfv` gives a class to every declared variable from
facts only: the annotated type, a literal, a constructor, the runtime table,
the declared return type of the called function or, when it declares none,
what all of its `retornar` statements deliver. Everything else is an Owner
by the safe rule.

Two rules that came up while writing it, because the language is dynamic:

- `sea x = nulo` does not say what `x` will hold: it is an Owner by the
  safe rule.
- A variable that later receives a value of another class (`sea c = 1` and
  then `c = lista`) is an Owner by the safe rule. This repeats until nothing
  changes.

**Closing test:** with `--propiedad` and `CFORGE_ARBOL=1` the old checker
records the class of every variable it declares and that is compared by the
word where it is declared. What must not happen is the old one saying
"owner" and the new pass saying "copied". Measured over the 167 modules in
`stdlib/` where the old checker runs (the prelude is counted once per
module):

| The old checker says | The new pass says | Declarations |
|---|---|---|
| scalar | scalar | 39,028 |
| scalar | Owner (safe rule) | 43,697 |
| scalar | Borrow (untyped parameter) | 18,656 |
| text | text | 8,420 |
| text | scalar or Owner | 6,500 |
| owner | Owner | 32,072 |
| owner | copied | 15 |
| borrowed parameter | Borrow | 100,788 |

Of the 15 "owner → copied" ones, those in `gl.cfv` and `io.cfv` were
reviewed: some carry an annotated type (`sea contenido: texto = …`) and
others hold the identifier returned by a runtime function whose body returns
the result of a C call (`gl3d_shader`, `gl3d_vbo`). In both cases the class
comes from a fact. The 2 that show up when compiling `libusb.cfv` are
`sea t = si(cond, 32, 0)`: both branches are numbers.

**What this announces:** the old checker took 43,697 declarations as scalars
that are Owners under the safe rule (it guessed from use). Each one is a
possible extra error in stages 4 and 5. They go down with more facts:
annotated types in the standard library and the runtime table.

**Time and memory** (five alternating runs, 24,000-line program, 2.30 GHz
Xeon with 2 cores): without the passes 0.223 s and 76 MB; with tree, names,
classes and the checks 0.394 s and 137 MB (+77% and +61 MB). Classes are
computed per function, and only the ones calling a function that changed are
repeated. Proposed limit for the 8 stages: no more than +100% time or
+150 MB on this program.

## 13. Stage 3, first part: lowering to Flujo (December 27, 2026)

`bootstrap/nativo/flujo.cfv` lowers every top-level function to a graph of
blocks: numbered locals with their class, places (`x.campo`, `x[0]`,
`x[*]`), operands (`copiar`, `mover`, `prestar`, `prestar para modificar`,
constant), `nace`, `muere`, explicit `soltar`, and the terminators `ir`,
`si`, `llamar` (with its normal exit and its error exit), `retornar` and
`lanzar`. `CFORGE_ARBOL=flujo CFORGE_FLUJO=name` dumps it in readable form;
`tests/flujo/basico.cfv` checks it by construction.

It lowers every form of the language: `sea`, assignments (also to fields,
elements and `*a`), `op=`, calls, literals, `si`/`sino`, `si |n|`,
`mientras`, `para` (the variable is a borrow of each element; with `mover`,
the element), `romper`, `continuar`, `retornar`, `lanzar`,
`intentar`/`capturar`/`finalmente`, `coincidir` (what a pattern binds is a
borrow of the scrutinee), `??`, `? :`, `si(a, b, c)`, slices and anonymous
functions (a value carrying what it captures, with its body as one more
function). Also methods (with `esto`), loose top-level code, and globals and
captures as places. An error in a call goes to a chain of blocks that drops
what is alive and keeps throwing, or enters the enclosing `capturar`.

**Measured** (December 27, 2026): over the 486 modules in `stdlib/`, without
the prelude, 33,790 functions and 358,197 statements lowered, 0 not lowered.
In examples, tests, benchmarks and site, 985 files with 0 not lowered (14
more do not compile for other reasons). `arbol_corpus.py --check` requires
it: it fails if anything is left "SIN BAJAR".

**Detail of the lowering.** Temporaries are among the live locals while
their statement lasts and die when it ends; one that still holds an Owner is
dropped (the result of a call nobody receives). `retornar`, `romper` and
`continuar` first run the `finalmente` blocks they have open. An error
inside an `intentar` drops what was born inside and then enters its
`capturar`. `cforge flow file.cfv [function]` (or `flujo`) shows the graph
of the file's functions.

**Drop flags: moved to stage 4.** The lowering puts a `soltar` on every exit
for every live Owner, moved or not. Which of those `soltar` do nothing,
which always drop and which need a flag is known by the move analysis, which
is stage 4; Rust does the same, in that order. Adding them earlier would be
guessing.

**Tests by construction:** `tests/flujo/basico.cfv` (loops, moves, the error
chain), `control.cfv` (`para`, `??`, anonymous function, `intentar`), `area.esperado` (`coincidir`, through the `cforge flujo`
command) and `detalle.cfv` (a method with `esto`, a global, `finalmente`
with a `retornar` inside and a capture with `mover`). Reviewing the graph of
`detalle.cfv` by hand turned up two lowering bugs, now fixed: an error
inside a `finalmente` running because of a `retornar` went back into its own
`intentar`, and a global had one place in the entry code and a different one
in functions.

**Time and memory** (same program and machine): 0.478 s against 0.269 s
(+78%) and 147 MB against 76 MB (+71 MB), with the checks. Only the
language's code is lowered; the native-dialect runtime is not.
