# `cforge migrar`: diseño (de la 6.x a la 7.0)

(English summary at the end.)

**Estado:** `cforge migrar --revisar` y `--json` existen desde la 6.28
(`herramientas/ordenes/migrar.cfv`, guía en
[`guias/migrar-a-7.md`](guias/migrar-a-7.md)); escribir los cambios y
`--diff` llegan en la 6.30. Depende de [`PROPIEDAD.md`](PROPIEDAD.md), con
las decisiones de §14 aprobadas el 17 de diciembre de 2026 (2A, 3A, 4A, 5B
y E0043).

**Cómo quedó en la 6.28** (lo que cambió respecto de este diseño):

- Los arreglos salen de `cforge check --propiedad --todos --informe ruta`:
  una línea por error y, debajo, una línea `=> archivo:línea:columna<TAB>texto`
  por cada inserción. Todos los arreglos son inserciones (`&mut `, `mover `,
  `copiar(` y `)`); la columna cuenta bytes.
- `--revisar` ya hace las vueltas (hasta 8) sobre una copia temporal del
  proyecto y devuelve las posiciones del archivo original.
- Códigos de salida: 0, 1 y 2, como en §2.
- Falta para la 6.30: escribir, `--diff`, comparar la salida antes y
  después, los comentarios `// migrar:` junto a cada `copiar`, y pasar
  `cforge revisar --arreglar` a este formato.

## 1. Qué promete

1. **No cambia lo que hace el programa.** Antes de escribir un archivo,
   compila y corre el original (6.29) y el migrado (7.0) y compara la
   salida. Si cambia, no escribe nada y explica qué pasó.
2. **No borra trabajo:** no escribe sobre archivos con cambios sin
   confirmar en git (salvo `--forzar`), y deja todo listo para revisarlo
   con `git diff`.
3. **Se puede correr dos veces:** la segunda vez no cambia nada.
4. **Dice qué no pudo hacer,** con el archivo, la línea y el arreglo a mano
   que propone.

## 2. Cómo se usa

| Orden | Desde | Qué hace |
|---|---|---|
| `cforge migrar --revisar [carpeta]` | 6.28 | Solo avisa: lista lo que cambiaría y lo que hay que hacer a mano. No toca archivos. |
| `cforge migrar --diff [carpeta]` | 6.30 | Muestra el parche completo, sin escribirlo. |
| `cforge migrar [carpeta]` | 6.30 | Migra, prueba (§1.1) y escribe. |
| `--json` | 6.28 | El informe en JSON, para el CI. |

Sin carpeta, migra el proyecto de la carpeta actual (`cforge.toml`). Los
archivos se migran todos juntos, porque marcar un parámetro con `&mut`
cambia las llamadas en otros archivos.

**Código de salida:** 0 = no hay nada que cambiar · 1 = hay cambios
automáticos (en `--revisar`) · 2 = hay algo que hacer a mano.

## 3. Cómo funciona

```text
fuentes 6.x ──► compilador con --propiedad --diagnosticos (JSON con arreglos)
                    │
                    ▼
        aplicar los arreglos automáticos ──► ¿quedan errores? ──sí──► repetir (hasta 8 vueltas)
                    │ no
                    ▼
        compilar y correr 6.29 (original) y 7.0 (migrado) ──► comparar salidas
                    │ iguales                                  │ distintas
                    ▼                                          ▼
        escribir + informe                          no escribir + informe
```

- **Los arreglos los da el compilador,** no `migrar`. Cada error de
  propiedad (E0026, E0036–E0042) sale con sus arreglos en un formato único:
  `{archivo, desde: [línea, columna], hasta: [línea, columna], texto}`, como
  un `TextEdit` del LSP. Lo usan tres herramientas:
  - El editor (acción rápida del LSP, punto 5 de la hoja de ruta).
  - `cforge revisar --arreglar` (que hoy borra o quita líneas; pasa a este
    formato).
  - `cforge migrar`.

  Así cada regla se escribe una vez.
- **Se conserva el formato:** se cambian solo los rangos de cada arreglo; los
  comentarios, los espacios y el orden quedan como estaban. No se
  reformatea el archivo.
- **Varias vueltas:** un arreglo puede destapar otro (marcar `&mut` en una
  función obliga a marcar a las que la llaman). Se repite hasta que no hay
  errores o hasta 8 vueltas; si no converge, es un caso «a mano».
- **Implementación:** `herramientas/ordenes/migrar.cfv`, incrustada en el
  binario como `asm` o `explicar`. Es delgada: lee el JSON del compilador,
  aplica los rangos y corre la prueba.

## 4. Qué cambia solo y qué queda a mano

| Situación | Error | Arreglo de `migrar` | Automático |
|---|---|---|---|
| Función que modifica un parámetro | E0037 | `&mut` en el parámetro y en cada llamada (2A) | sí |
| Función que guarda un parámetro | E0039 | `mover` en el parámetro y en cada llamada (2A) | sí |
| Tarea que usa variables de afuera | E0039 | `tarea(funcion…)` → `tarea(mover funcion…)` | sí |
| Uso después de mover | E0026 | `copiar(…)` en el primer uso + `// migrar: copia agregada; revisa si se puede evitar` | sí |
| Mover dentro de un bucle | E0041 | `copiar(…)` + el mismo comentario | sí |
| Texto que se usa después de pasarlo | — | nada: con 5B los textos se comparten | — |
| Texto armado con `s = s + x` en un bucle | — | nada: con un solo dueño agrega sin copiar; `ConstructorTexto` queda como sugerencia de `revisar` | — |
| Retornar un préstamo de una variable local | E0038 | quitar el `&`: retorna el valor | sí |
| `sea x = l[i]` con un elemento que no es escalar | E0043 | `copiar(l[i])` + comentario | sí |
| Padre ↔ hijo (campo o clave `padre`, `anterior`, `dueno`…) | E0039 | `compartido(…)` para el hijo y `debil(…)` para el padre, con comentario | parcial: propone el cambio y pide revisarlo |
| Préstamos que chocan (E0036) | E0036 | ninguno seguro: explica cuál préstamo termina tarde | no |
| Global que se modifica desde una tarea | E0040 | propone `protegido(…)` | no |
| Guardar un préstamo en un campo o en una tarea | E0039 | propone `mover`, `copiar` o `compartido` (3A; en una lista local sí se puede) | no |
| `subtexto`/`texto_dividir` en un bucle que solo lee | — | propone vistas (`t[a..b]`, `partes`) en el informe; no cambia el código | no |
| Código en `inseguro` / C | — | no se toca; avisa si hay que agregar `destruir()` | no |

**Cambios de API:** si migrar un paquete cambia la firma de una función
pública (un parámetro pasa a `&mut` o a `mover`), el informe los lista
aparte, porque obliga a migrar a quien lo usa. Para paquetes publicados se
recomienda una versión mayor.

## 5. El informe

```text
[C-Forge] migrar: 42 archivos
  automático  118 cambios en 31 archivos (&mut 74 · mover 20 · copiar 9 · tareas 15)
  a mano        3 casos:
    src/arbol.cfv:12   E0039  «hijo["padre"] = padre» guarda al padre: usa debil(padre) (propuesta en --diff)
    src/cache.cfv:40   E0036  «entradas» está prestada en la línea 38 y aquí se modifica
    src/tareas.cfv:7   E0040  «contador» se modifica desde una tarea: usa protegido(contador)
  prueba      6.29 y 7.0 dan la misma salida en 42/42 programas y en `cforge test`
[C-Forge] escrito: revisa con «git diff»
```

En inglés con `--idioma en` o si el proyecto está escrito en inglés, como
los demás mensajes.

## 6. Cómo se prueba `migrar`

- **Pares antes/después:** `tests/migrar/<caso>/antes.cfv` y `despues.cfv`.
  Hay uno por cada fila de §4, y el resultado tiene que ser idéntico byte
  por byte.
- **Una segunda pasada no cambia nada:** se corre `migrar` sobre cada
  `despues.cfv`.
- **Los casos de `tests/propiedad/falla/`:** después de `migrar`, cada uno
  compila o queda en «a mano» con su código.
- **Código real (§13 de PROPIEDAD.md):** `tests/`, `ejemplos/`, `site/`,
  Atalaya, VSR y la plataforma de informes. Cada programa tiene que dar la
  misma salida en la 6.29 y en la 7.0.
- **Fuzz Lab:** un objetivo que migra programas generados y compara las
  salidas.

## 7. Cuándo

| Versión | Qué sale |
|---|---|
| 6.27 | `--propiedad` (vista previa opcional) con los errores y sus arreglos en `--diagnosticos` |
| 6.28 | `cforge migrar --revisar` y `--json` |
| 6.30 | `cforge migrar` y `--diff`, completos |
| 7.0 | `docs/MIGRAR-A-7.md` (español e inglés) |

## English

**`cforge migrar` design (6.x → 7.0), no code yet; decisions 2A, 3A, 4A, 5B and E0043 approved on December 17, 2026.** It must never change
behavior: before writing, it runs the original on 6.29 and the migrated code
on 7.0 and compares output. It won't overwrite uncommitted files and is
idempotent. The fixes come from the compiler, in one `TextEdit`-like format
shared with the LSP quick fixes and `cforge revisar --arreglar`, so each rule
is written once. `migrar` applies them in rounds (up to 8) until no errors
remain, preserving formatting and comments. Automatic:
- `&mut` and `mover` marks, at the definition and at each call (2A);
- `mover funcion` for tasks;
- `copiar()` with a comment for use-after-move;
- returning values instead of local borrows.

Manual, with a proposal:
- parent ↔ child links (`compartido` + `debil`);
- conflicting borrows;
- globals mutated from tasks;
- storing borrows in fields or tasks (3A).

`--revisar` ships in 6.28 and the full tool in 6.30. Exit codes: 0 nothing
to do, 1 automatic changes, 2 manual work.
