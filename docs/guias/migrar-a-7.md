# Preparar tu programa para C-Forge 6.30

English: [`migrar-a-7.en.md`](migrar-a-7.en.md).

**Este cambio estaba anunciado para la 7.0 y se adelantó a la 6.30** (ver
[`COMPATIBILIDAD.md`](../COMPATIBILIDAD.md)). La 6.30 no tiene fecha: sale
cuando pase todas las pruebas de memoria. Cambia cómo se maneja la memoria:
cada valor tiene un dueño, se libera cuando el dueño termina y ya no hay
recolector. Esta guía dice qué hacer desde hoy para que no te tome por
sorpresa.

Hasta la 6.30 nada cambia si no lo pides: las versiones 6.29 y anteriores siguen
compilando tu programa igual que siempre. El modelo nuevo es una vista
previa opcional desde la 6.27.

## Lo que cambia en la 6.30

| Hoy (hasta la 6.29) | En la 6.30 |
|---|---|
| El recolector libera la memoria, con pausas | Cada valor se libera cuando su dueño termina; sin recolector ni pausas |
| `sea b = a` deja dos nombres para la misma lista | `sea b = a` **mueve** la lista: `a` ya no se puede usar. Para tener dos, `copiar(a)`; para mirar sin quedártela, `&a` |
| Una función puede modificar lo que recibe | Para modificar un parámetro se marca: `funcion f(&mut lista)` y en la llamada `f(&mut datos)` |
| Una tarea puede usar variables de afuera | La tarea se queda con ellas: `tarea(mover funcion() { … })` |
| Los números, los booleanos y los textos se usan libremente | Igual: los escalares se copian y los textos se comparten |

El diseño completo está en [`PROPIEDAD.md`](../PROPIEDAD.md), y cada error
tiene su página: `cforge explicar E0026`.

## Qué hacer ahora

### 1. Mira cuánto hay que cambiar

```sh
cforge migrar --revisar            # el proyecto de esta carpeta
cforge migrar --revisar src/       # una carpeta
cforge migrar --revisar app.cfv    # un archivo
```

No toca ningún archivo. Prueba los cambios en una copia temporal, por
vueltas (marcar un parámetro obliga a marcar las llamadas), y responde:

```text
[C-Forge] migrar --revisar: 2 archivos
  automático  8 cambios en 2 archivos (&mut 7 · mover 0 · copiar 1)
  a mano      1 caso:
    principal.cfv:30:18  E0036  «datos» está prestada para modificar en la línea 29 y aquí se lee
        → usa «vista» mientras dure el préstamo, o termina de usarlo antes
```

- **automático:** el compilador sabe el arreglo. Con `--detalle` los ves
  uno por uno (archivo, línea, columna y qué insertar). `cforge migrar` los
  aplicará por ti en la 6.30; hasta entonces puedes escribirlos a mano.
- **a mano:** no hay un arreglo que sirva siempre. El mensaje dice qué
  choca y qué puedes hacer.
- **sin tipo:** valores que el revisor trata como dueños porque no sabe
  qué son (ver más abajo).

Con `--json` sale el mismo informe para tu CI. Código de salida: 0 si no
hay nada que cambiar, 1 si solo hay cambios automáticos y 2 si hay algo a
mano o un archivo no compila.

### 2. Prueba el modelo nuevo

En un archivo:

```sh
cforge --propiedad app.cfv
cforge check --propiedad --todos app.cfv   # todos los errores, no solo el primero
```

En un proyecto, en `cforge.toml`:

```toml
[paquete]
memoria = "propiedad"
```

### 3. Corrige de a poco

| Error | Qué pasó | Arreglo habitual |
|---|---|---|
| E0037 | Una función modifica un parámetro que recibió prestado | `&mut` en el parámetro y en la llamada |
| E0026 | Usaste una variable después de moverla | Usa al nuevo dueño, presta con `&`, o `copiar(…)` si de verdad necesitas dos |
| E0041 | Mueves la misma variable en cada vuelta de un bucle | Muévela antes o después del bucle, o `copiar(…)` |
| E0036 | Modificas algo mientras está prestado (por ejemplo, mientras un `para` lo recorre) | Junta los cambios y aplícalos al salir del bucle |
| E0038, E0039 | Un préstamo vive más que su dueño | Retorna o guarda el valor (`mover`) o una copia |
| E0040 | Algo que es de un solo hilo cruza a otro | `compartido(protegido(…))` |
| E0043 | `sea x = lista[i]` con un elemento que no es un escalar | `&lista[i]`, `copiar(lista[i])` o `lista.quitar(i)` |

**Cuidado con `copiar`:** siempre compila, pero cuesta una copia y cambia
el programa si contabas con que dos variables fueran la misma lista. Casi
siempre hay algo mejor: leer antes de mover, usar al nuevo dueño o prestar.

### 4. Dile al revisor lo que no puede ver

C-Forge no obliga a declarar tipos, así que a veces el revisor no sabe si
lo que devuelve una función es un número (que se copia) o una lista (que
se mueve). Desde la 6.28 lo deduce en la mayoría de los casos:

- mira los `retornar` de cada función, también las de la stdlib;
- conoce lo que devuelven las funciones del lenguaje;
- usa los tipos que declares: `sea n: numero = leer(m, "n")` o
  `funcion total(l): numero { … }`;
- los valores por defecto: `op["limite"] ?? 10` es un número;
- y cómo usas cada variable: si entra en una cuenta, en una comparación o
  es un índice (`m[x]`), es un número o un texto.

**Lo que queda sin saber se trata como un dueño:** se mueve al asignarlo.
`cforge migrar --revisar` te dice cuántos valores son. Si te sale un E0026
sobre algo que es un número o un texto, declara su tipo y desaparece:

```cfv
sea total: numero = calcular(datos)
```

Mientras migras puedes apagar esa regla con `--tolerante` (lo desconocido
no se sigue, como en la 6.27), pero la 6.30 no la va a tener.

### 5. Si usas la biblioteca estándar

Las funciones de la stdlib que modifican lo que reciben ya llevan `&mut`.
Con `--propiedad` tus llamadas también: `cola_encolar(&mut c, 7)`. Sin
`--propiedad` todo sigue igual que antes.

## Avisos del compilador

Desde la 6.28, `cforge build` y `cforge check` avisan en una línea si tu
programa va a necesitar cambios:

```text
[C-Forge] aviso: en la 6.30 la propiedad será obligatoria y ya no habrá recolector. Este programa necesita al menos 3 cambios (3 automáticos). …
```

No sale si el programa ya pasa el revisor. Para no verlo:
`CFORGE_AVISOS_7=0`. Hasta la 6.29.1 el aviso nombraba la 7.0 y una fecha;
desde la 6.29.2 nombra la 6.30. La cuenta es la del revisor de la 6.29: la
6.30 pide además las firmas de las funciones, así que puede pedir más.

## Calendario

| Versión | Qué trae |
|---|---|
| 6.27 | Vista previa: `--propiedad` |
| 6.28 | `cforge migrar --revisar`, avisos de lo que cambia, el núcleo de la stdlib portado, tipos deducidos |
| 6.29.2 | El aviso nombra la 6.30. Es la última versión de la serie 6.29 |
| 6.30 (sin fecha) | Propiedad obligatoria, sin recolector. `cforge migrar` escribe los cambios (y antes comprueba que el programa dé la misma salida) |

## Lo que todavía no hace la vista previa

Está en [`PROPIEDAD.md` §15](../PROPIEDAD.md). Lo principal: hasta la 6.29 la
memoria la sigue liberando el recolector (las pausas se van con la 6.30), y
el revisor todavía no mira lo que un método le hace a `esto`.
