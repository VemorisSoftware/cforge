# La stdlib sin recolector: inventario

(English summary at the end.)

<!-- >>> estado (generado: python3 herramientas/propiedad/portar_stdlib.py --doc) -->
## Estado real con el revisor (6.29 en curso: ya sigue `l[i]`, `o.campo` y `m["clave"]`)

Desde la 6.28 esto ya no es una estimación: el revisor de préstamos corre sobre cada módulo (`CFORGE_PROPIEDAD_STDLIB=1 cforge check --propiedad --todos stdlib/x.cfv`) y junta todos los errores.

| | |
|---|---:|
| Módulos | 486 |
| Pasan el revisor | **325** |
| Todavía con errores | 161 |
| Errores que quedan | 2016 |
| Marcas `&mut` agregadas (definiciones y llamadas) | 12037 |

**El núcleo** (44 módulos; pasan 32): memoria: `caja`, `cache`, `sin_copia`; texto: `unicode`, `unicode_en`, `regex`, `formatos`, `plantilla`, `json`, `csv`, `numero`, `fecha`, `errores`, `errors`; colecciones: `colecciones`, `lista`, `mapa`, `algoritmos`, `tabla`; E/S: `io`, `sistema`, `anillo`, `iouring`, `orden`, `cli`, `bitacora`, `logger`; hilos: `concurrencia`, `enjambre`, `parallel`, `marea`, `asyncrt`, `latido`, `eventloop`, `cola`, `queue`; red: `red`, `tls`, `web`, `cartero`, `httpclient`, `transporte`, `libcurl`, `proxy`.

Lo que queda, por error:

| Error | Cantidad | Qué es |
|---|---:|---|
| E0026 | 340 | uso después de mover (`sea b = a`, `l.agregar(x)`, `m[k] = x` y después se lee el original) |
| E0036 | 1377 | modificar algo mientras está prestado (casi siempre: mientras un `para` lo recorre) |
| E0037 | 181 | modificar un parámetro prestado a través de otra variable (sin arreglo automático) |
| E0038 | 87 | retornar un préstamo de una variable local |
| E0041 | 28 | mover dentro de un bucle |
| E0045 | 3 |  |

Ninguno de estos se arregla solo sin cambiar lo que hace el módulo (`copiar` cambia el costo y a veces el resultado, porque el código viejo cuenta con que dos variables apuntan a lo mismo): se ven uno por uno. `make propiedad-check` no deja que el número suba (`tests/propiedad/stdlib_pendientes.txt`).

<details><summary>Módulos con errores (161)</summary>

| Módulo | Errores |
|---|---:|
| `panel` | 207 |
| `llamada` | 121 |
| `sintaxis` | 110 |
| `emulador` | 86 |
| `flujo` | 69 |
| `sombreador` | 63 |
| `blindaje` | 62 |
| `grafia` | 57 |
| `analiza` | 50 |
| `depura` | 44 |
| `vector` | 44 |
| `analitica` | 36 |
| `huesped` | 33 |
| `cofre` | 32 |
| `composicion` | 32 |
| `consulta_archivos` | 31 |
| `solido` | 31 |
| `antivirus` | 27 |
| `conversor` | 27 |
| `torrente` | 27 |
| `esqueleto` | 26 |
| `pizarra` | 26 |
| `colas` | 24 |
| `sonda` | 24 |
| `piloto` | 23 |
| `veloz` | 21 |
| `cosecha` | 19 |
| `fisica2d` | 19 |
| `apreton` | 18 |
| `centinela` | 18 |
| `consola_remota` | 18 |
| `marcado` | 18 |
| `directo` | 16 |
| `mini_gui` | 16 |
| `jit` | 15 |
| `trazo` | 15 |
| `ensayo` | 14 |
| `memoria_rapida` | 14 |
| `algoritmos` | 13 |
| `nativa` | 12 |
| `red` | 11 |
| `sin_copia` | 11 |
| `intermedio` | 10 |
| `puente` | 10 |
| `recolector` | 10 |
| `sensor` | 10 |
| `buzon` | 9 |
| `determinista` | 9 |
| `escritorio` | 9 |
| `historia` | 9 |
| `latido` | 9 |
| `marea` | 9 |
| `pines` | 9 |
| `caja` | 8 |
| `desarma` | 8 |
| `ajustes` | 7 |
| `bus` | 7 |
| `certifica` | 7 |
| `consenso` | 7 |
| `dialogo` | 7 |
| `entidades` | 7 |
| `fichas` | 7 |
| `gradiente` | 7 |
| `nucleo` | 7 |
| `senal` | 7 |
| `tunel` | 7 |
| `blas` | 6 |
| `correo_rapido` | 6 |
| `formato_web` | 6 |
| `formatos` | 6 |
| `genoma` | 6 |
| `huella` | 6 |
| `lector` | 6 |
| `malla` | 6 |
| `territorio` | 6 |
| `voz_activa` | 6 |
| `cola` | 5 |
| `colecciones` | 5 |
| `fuente` | 5 |
| `juego` | 5 |
| `mezcla_vorbis` | 5 |
| `wasi` | 5 |
| `ciencia` | 4 |
| `extremo` | 4 |
| `numerica` | 4 |
| `recolecta` | 4 |
| `tuberia` | 4 |
| `vela` | 4 |
| `aprende` | 3 |
| `archivo_kv` | 3 |
| `cientifica` | 3 |
| `correo` | 3 |
| `graficos` | 3 |
| `grafos` | 3 |
| `gramatica` | 3 |
| `lua` | 3 |
| `navegacion` | 3 |
| `nodos` | 3 |
| `robotica` | 3 |
| `simbolo` | 3 |
| `textura` | 3 |
| `unicode` | 3 |
| `aleatorio` | 2 |
| `api_rapida` | 2 |
| `carga3d` | 2 |
| `cerebro` | 2 |
| `clave` | 2 |
| `colision` | 2 |
| `curva` | 2 |
| `empaca` | 2 |
| `entorno` | 2 |
| `espacial` | 2 |
| `estilos` | 2 |
| `estudio` | 2 |
| `gpu` | 2 |
| `importa3d` | 2 |
| `indice` | 2 |
| `malla_geo` | 2 |
| `mapeador` | 2 |
| `modelo_db` | 2 |
| `mqtt` | 2 |
| `mysql` | 2 |
| `proceso` | 2 |
| `proxy` | 2 |
| `ruido` | 2 |
| `teclado` | 2 |
| `vecindad` | 2 |
| `agenda` | 1 |
| `alerta` | 1 |
| `animacion` | 1 |
| `audio` | 1 |
| `bandeja` | 1 |
| `bindgen` | 1 |
| `buscador` | 1 |
| `cartero` | 1 |
| `casco` | 1 |
| `compacta` | 1 |
| `contenedor` | 1 |
| `descubre` | 1 |
| `documento` | 1 |
| `elenco` | 1 |
| `federa` | 1 |
| `freno` | 1 |
| `grafo_api` | 1 |
| `imgui` | 1 |
| `ligero` | 1 |
| `manipulador` | 1 |
| `mezcla` | 1 |
| `mezcla_mp3` | 1 |
| `ml` | 1 |
| `molde` | 1 |
| `molecula` | 1 |
| `nuklear` | 1 |
| `optimalla` | 1 |
| `postgres` | 1 |
| `redis` | 1 |
| `sqlite` | 1 |
| `ssa_ir` | 1 |
| `vecinos` | 1 |
| `ventanas_api` | 1 |
| `vigia` | 1 |

</details>

**Límites de esta cuenta** (ver `PROPIEDAD.md` §15): el revisor no revisa lo que hacen los métodos con `esto` ni las closures por dentro, supone que `l[i]` y `o.campo` dan un escalar salvo que sepa lo contrario, y el runtime (escrito en el dialecto nativo) no se revisa. «Pasa el revisor» quiere decir «pasa el revisor de hoy».

*English: since 6.28 these are real borrow-checker results, not estimates: 325 of 486 stdlib modules pass (the whole core), 2016 errors remain in 161 modules, and the gate does not let that number go up.*
<!-- <<< estado -->

Generado por `herramientas/propiedad/inventario_stdlib.py` sobre `stdlib/` (486 módulos, 125863 líneas de código sin comentarios). Cuenta patrones de texto: es una **estimación para ordenar el trabajo**, no un análisis del compilador. Cuando exista, `cforge migrar --revisar` da los números exactos.

**Supuestos:** las decisiones de `PROPIEDAD.md` §14 aprobadas el 17 de diciembre de 2026 (1, 2A, 3A, 4A y 5B). Con 5B los textos se comparten, así que no hacen falta `copiar()` para ellos. Tampoco se cuenta el runtime (`runtime/`), donde vive el recolector: eso es el punto 3 de la hoja de ruta, aparte.

## Qué depende del recolector

**Todos los módulos:** en la 6.x cada texto, lista, mapa, objeto y closure se libera con el recolector. Lo que cambia de un módulo a otro es cuánto trabajo cuesta pasarlo a dueños y préstamos:

| Nivel | Qué hace falta | Módulos | Líneas | Horas (estimadas) |
|---|---|---:|---:|---:|
| automático | solo las marcas que agrega `cforge migrar` (`&mut`, `mover`) y revisar el cambio | 402 | 77815 | 78 |
| revisión | además, closures guardadas, tareas/hilos, globales que se modifican o código de C: decidir a mano `mover`, `protegido` o `destruir` | 80 | 44388 | 130 |
| rediseño | referencias hacia atrás (padre ↔ hijo, `esto` guardado en otro objeto): pasar a `compartido` + `debil` | 4 | 3660 | 15 |
| **Total** | | **486** | **125863** | **223** |

Horas: ~6 min por cada 100 líneas para revisar lo que cambió `migrar`, 15 min por closure guardada, tarea o global modificada, 6 min por uso de C y 1 h por referencia hacia atrás. Son para comparar módulos entre sí, no un plazo.

## Totales

| Patrón | Cantidad | Qué pasa en la 7.0 |
|---|---:|---|
| parámetros que se modifican | 1863 | `&mut` en la definición y en la llamada (lo agrega `migrar`) |
| parámetros que se guardan | 300 | `mover` en la definición y en la llamada (lo agrega `migrar`) |
| closures | 658 | capturan por préstamo; casi todas siguen igual |
| closures guardadas o en tareas | 61 | `mover funcion` y revisar qué se llevan |
| tareas, hilos, canales, `protegido`, `congelar` | 16 | lo que cruza de hilo tiene que ser dueño, congelado o protegido |
| globales que se modifican | 142 | `protegido` si hay hilos; si no, `celda` |
| usos de C (`extern`, `inseguro`) | 381 | memoria manual: ya no dependen del recolector, pero necesitan `destruir` |
| referencias hacia atrás (según el patrón, antes de revisar) | 8 | `compartido` + `debil` (a mano) |

## Referencias hacia atrás, revisadas a mano

| Módulo | ¿De verdad? | Qué guarda |
|---|---|---|
| `analitica` | sí: `compartido` + `debil` | cada ámbito de una consulta con CTE guarda el ámbito padre (`"padre": db`) |
| `cosecha` | sí: `compartido` + `debil` | cada nodo del HTML guarda una closure que devuelve el padre, para que el ciclo no se vea al mostrarlo |
| `ensayo` | sí: `compartido` + `debil` | los grupos de pruebas guardan el grupo padre y se recorre hacia arriba (`x = x["padre"]`) |
| `nodos` | sí: `compartido` + `debil` | árbol de escena: `hijo["padre"] = padre` y el padre guarda a sus hijos |
| `auditoria` | no (falso positivo) | «anterior» es el valor previo de un dato |
| `esqueleto` | no (falso positivo) | «padre» es el índice del hueso padre (un número) |
| `robotica` | no (falso positivo) | «padre» es el id del cuerpo padre (un número) |
| `traza` | no (falso positivo) | «padre» es el id del span padre (un texto) |

## Orden

Primero los módulos que no importan otros de la stdlib (profundidad 0), después los que dependen de ellos. Dentro de cada profundidad, de menos a más trabajo.

| Profundidad | Módulos | automático | revisión | rediseño |
|---:|---:|---:|---:|---:|
| 0 | 144 | 96 | 46 | 2 |
| 1 | 191 | 168 | 21 | 2 |
| 2 | 94 | 88 | 6 | 0 |
| 3 | 31 | 26 | 5 | 0 |
| 4 | 17 | 15 | 2 | 0 |
| 5 | 8 | 8 | 0 | 0 |
| 6 | 1 | 1 | 0 | 0 |

## Los que más trabajo dan

| Módulo | Nivel | Líneas | Horas | Hacia atrás | Closures guardadas | Hilos | Globales | C |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `ensayo` | rediseño | 393 | 8.6 | 1 | 13 | 0 | 16 | 0 |
| `wasi` | revisión | 160 | 7.9 | 0 | 31 | 0 | 0 | 0 |
| `navegador` | revisión | 84 | 5.9 | 0 | 0 | 0 | 1 | 56 |
| `ventanas_api` | revisión | 712 | 5.4 | 0 | 0 | 0 | 2 | 42 |
| `sqlite` | revisión | 322 | 5.0 | 0 | 0 | 0 | 7 | 29 |
| `teclado` | revisión | 457 | 4.2 | 0 | 0 | 0 | 0 | 37 |
| `input` | revisión | 198 | 3.9 | 0 | 0 | 0 | 15 | 0 |
| `analitica` | rediseño | 2454 | 3.5 | 1 | 0 | 0 | 0 | 0 |
| `compacta` | revisión | 1115 | 3.1 | 0 | 0 | 0 | 8 | 0 |
| `lua` | revisión | 241 | 3.1 | 0 | 0 | 0 | 1 | 26 |
| `sombreador` | revisión | 2789 | 3.1 | 0 | 0 | 0 | 0 | 3 |
| `audio` | revisión | 316 | 3.0 | 0 | 0 | 0 | 8 | 7 |
| `blindaje` | revisión | 1664 | 2.8 | 0 | 0 | 0 | 2 | 6 |
| `mezcla_mp3` | revisión | 1118 | 2.6 | 0 | 0 | 0 | 6 | 0 |
| `puente` | revisión | 1577 | 2.6 | 0 | 0 | 0 | 0 | 10 |
| `bus` | revisión | 747 | 2.3 | 0 | 4 | 0 | 0 | 6 |
| `analiza` | revisión | 1096 | 2.2 | 0 | 0 | 0 | 1 | 9 |
| `estudio` | revisión | 374 | 2.1 | 0 | 0 | 0 | 7 | 0 |
| `senal` | revisión | 326 | 2.1 | 0 | 7 | 0 | 0 | 0 |
| `estilos` | revisión | 804 | 2.1 | 0 | 0 | 0 | 5 | 0 |
| `serie` | revisión | 432 | 2.0 | 0 | 0 | 0 | 0 | 16 |
| `marea` | revisión | 248 | 2.0 | 0 | 0 | 7 | 0 | 0 |
| `desarma` | automático | 1987 | 2.0 | 0 | 0 | 0 | 0 | 0 |
| `grafia` | revisión | 972 | 2.0 | 0 | 0 | 0 | 4 | 0 |
| `nativa` | revisión | 1020 | 1.8 | 0 | 0 | 0 | 3 | 0 |
| `memoria_rapida` | revisión | 756 | 1.8 | 0 | 3 | 0 | 1 | 0 |
| `sonda` | revisión | 1051 | 1.8 | 0 | 0 | 0 | 0 | 7 |
| `latido` | revisión | 340 | 1.7 | 0 | 0 | 0 | 0 | 14 |
| `archivo_kv` | revisión | 565 | 1.7 | 0 | 0 | 0 | 1 | 9 |
| `assets` | revisión | 186 | 1.7 | 0 | 0 | 0 | 6 | 0 |

## Todos los módulos

<details><summary>486 módulos</summary>

| Módulo | Nivel | Profundidad | Líneas | Horas |
|---|---|---:|---:|---:|
| `regex` | automático | 0 | 24 | 0.0 |
| `json` | automático | 0 | 29 | 0.0 |
| `base64` | automático | 0 | 31 | 0.0 |
| `fecha` | automático | 0 | 41 | 0.0 |
| `resiste` | automático | 0 | 41 | 0.0 |
| `progreso` | automático | 0 | 42 | 0.0 |
| `aleatorio` | automático | 0 | 43 | 0.0 |
| `bitacora` | automático | 0 | 51 | 0.1 |
| `freno` | automático | 0 | 54 | 0.1 |
| `imagen` | automático | 0 | 63 | 0.1 |
| `cronometro` | automático | 0 | 69 | 0.1 |
| `errores` | automático | 0 | 81 | 0.1 |
| `telefono` | automático | 0 | 83 | 0.1 |
| `mapa` | automático | 0 | 85 | 0.1 |
| `permisos` | automático | 0 | 85 | 0.1 |
| `concurrencia` | automático | 0 | 91 | 0.1 |
| `ident` | automático | 0 | 94 | 0.1 |
| `dotnet` | revisión | 0 | 3 | 0.1 |
| `idiomas` | automático | 0 | 103 | 0.1 |
| `java` | revisión | 0 | 3 | 0.1 |
| `tls` | revisión | 0 | 3 | 0.1 |
| `elenco` | automático | 0 | 104 | 0.1 |
| `orden` | automático | 0 | 104 | 0.1 |
| `astro` | automático | 0 | 112 | 0.1 |
| `csv` | automático | 0 | 112 | 0.1 |
| `segundo_factor` | automático | 0 | 114 | 0.1 |
| `calco` | automático | 0 | 116 | 0.1 |
| `plantilla` | automático | 0 | 118 | 0.1 |
| `matematica` | automático | 0 | 121 | 0.1 |
| `sdl` | automático | 0 | 124 | 0.1 |
| `diagnostico` | automático | 0 | 128 | 0.1 |
| `lista` | automático | 0 | 133 | 0.1 |
| `ficticio` | automático | 0 | 136 | 0.1 |
| `metricas` | automático | 0 | 137 | 0.1 |
| `vitrina` | automático | 0 | 139 | 0.1 |
| `dinero` | automático | 0 | 162 | 0.2 |
| `reloj` | automático | 0 | 169 | 0.2 |
| `subida` | automático | 0 | 172 | 0.2 |
| `mensaje_bancario` | automático | 0 | 176 | 0.2 |
| `colecciones` | automático | 0 | 177 | 0.2 |
| `rastreo` | automático | 0 | 179 | 0.2 |
| `paquete_bin` | automático | 0 | 183 | 0.2 |
| `derivados` | automático | 0 | 184 | 0.2 |
| `dialogo` | automático | 0 | 185 | 0.2 |
| `postgres` | automático | 0 | 201 | 0.2 |
| `marcado` | automático | 0 | 208 | 0.2 |
| `xml` | automático | 0 | 208 | 0.2 |
| `ruido` | automático | 0 | 211 | 0.2 |
| `apreton` | automático | 0 | 213 | 0.2 |
| `css` | automático | 0 | 217 | 0.2 |
| `indicadores` | automático | 0 | 221 | 0.2 |
| `archivador` | automático | 0 | 222 | 0.2 |
| `multitud` | automático | 0 | 222 | 0.2 |
| `flex` | automático | 0 | 226 | 0.2 |
| `mysql` | automático | 0 | 234 | 0.2 |
| `geometria` | automático | 0 | 237 | 0.2 |
| `gradiente` | automático | 0 | 237 | 0.2 |
| `numerica` | automático | 0 | 237 | 0.2 |
| `gl` | automático | 0 | 245 | 0.2 |
| `numero` | automático | 0 | 253 | 0.3 |
| `infra` | automático | 0 | 256 | 0.3 |
| `consenso` | automático | 0 | 258 | 0.3 |
| `grafica` | automático | 0 | 265 | 0.3 |
| `genoma` | automático | 0 | 267 | 0.3 |
| `proxy` | automático | 0 | 270 | 0.3 |
| `matriz` | automático | 0 | 294 | 0.3 |
| `panal` | automático | 0 | 296 | 0.3 |
| `espacial` | automático | 0 | 300 | 0.3 |
| `algoritmos` | automático | 0 | 307 | 0.3 |
| `tinta` | revisión | 0 | 68 | 0.3 |
| `ciencia` | automático | 0 | 319 | 0.3 |
| `vela` | automático | 0 | 321 | 0.3 |
| `cuaternion` | automático | 0 | 345 | 0.3 |
| `malla_geo` | automático | 0 | 357 | 0.4 |
| `aprende` | automático | 0 | 378 | 0.4 |
| `oraculo` | automático | 0 | 418 | 0.4 |
| `vecinos` | automático | 0 | 437 | 0.4 |
| `simbolo` | automático | 0 | 444 | 0.4 |
| `sensor` | automático | 0 | 448 | 0.4 |
| `caja` | automático | 0 | 466 | 0.5 |
| `registro` | revisión | 0 | 225 | 0.5 |
| `proyeccion` | automático | 0 | 478 | 0.5 |
| `particulas` | revisión | 0 | 240 | 0.5 |
| `consola_remota` | automático | 0 | 579 | 0.6 |
| `oido` | automático | 0 | 579 | 0.6 |
| `centinela` | automático | 0 | 639 | 0.6 |
| `historia` | automático | 0 | 646 | 0.6 |
| `blas` | automático | 0 | 653 | 0.7 |
| `voz_activa` | automático | 0 | 662 | 0.7 |
| `unicode` | revisión | 0 | 441 | 0.7 |
| `llamada` | automático | 0 | 692 | 0.7 |
| `sin_copia` | automático | 0 | 701 | 0.7 |
| `curva` | revisión | 0 | 499 | 0.7 |
| `cientifica` | automático | 0 | 780 | 0.8 |
| `fisica3d` | revisión | 0 | 539 | 0.8 |
| `determinista` | revisión | 0 | 541 | 0.8 |
| `algebra` | automático | 0 | 792 | 0.8 |
| `grafos` | automático | 0 | 829 | 0.8 |
| `vigia` | revisión | 0 | 247 | 0.8 |
| `molecula` | automático | 0 | 888 | 0.9 |
| `pregunta` | revisión | 0 | 153 | 0.9 |
| `sistema` | revisión | 0 | 424 | 0.9 |
| `fisica2d` | revisión | 0 | 740 | 1.0 |
| `colision` | revisión | 0 | 254 | 1.0 |
| `cerebro` | automático | 0 | 1041 | 1.0 |
| `solido` | automático | 0 | 1062 | 1.1 |
| `nucleo` | automático | 0 | 1072 | 1.1 |
| `usb` | revisión | 0 | 273 | 1.1 |
| `revisar` | revisión | 0 | 409 | 1.2 |
| `jit` | revisión | 0 | 663 | 1.2 |
| `anillo` | revisión | 0 | 339 | 1.2 |
| `huella` | automático | 0 | 1264 | 1.3 |
| `buzon` | revisión | 0 | 380 | 1.3 |
| `mando` | revisión | 0 | 361 | 1.4 |
| `bindgen` | revisión | 0 | 619 | 1.4 |
| `huesped` | automático | 0 | 1410 | 1.4 |
| `cofre` | revisión | 0 | 668 | 1.4 |
| `codigo_qr` | revisión | 0 | 677 | 1.4 |
| `cosecha` | rediseño | 0 | 447 | 1.4 |
| `apple` | revisión | 0 | 75 | 1.5 |
| `enjambre` | revisión | 0 | 282 | 1.5 |
| `sintaxis` | automático | 0 | 1566 | 1.6 |
| `mezcla_vorbis` | revisión | 0 | 1100 | 1.6 |
| `nodos` | rediseño | 0 | 366 | 1.6 |
| `archivo_kv` | revisión | 0 | 565 | 1.7 |
| `latido` | revisión | 0 | 340 | 1.7 |
| `memoria_rapida` | revisión | 0 | 756 | 1.8 |
| `grafia` | revisión | 0 | 972 | 2.0 |
| `desarma` | automático | 0 | 1987 | 2.0 |
| `marea` | revisión | 0 | 248 | 2.0 |
| `serie` | revisión | 0 | 432 | 2.0 |
| `estilos` | revisión | 0 | 804 | 2.1 |
| `analiza` | revisión | 0 | 1096 | 2.2 |
| `bus` | revisión | 0 | 747 | 2.3 |
| `mezcla_mp3` | revisión | 0 | 1118 | 2.6 |
| `audio` | revisión | 0 | 316 | 3.0 |
| `sombreador` | revisión | 0 | 2789 | 3.1 |
| `lua` | revisión | 0 | 241 | 3.1 |
| `compacta` | revisión | 0 | 1115 | 3.1 |
| `input` | revisión | 0 | 198 | 3.9 |
| `teclado` | revisión | 0 | 457 | 4.2 |
| `sqlite` | revisión | 0 | 322 | 5.0 |
| `ventanas_api` | revisión | 0 | 712 | 5.4 |
| `navegador` | revisión | 0 | 84 | 5.9 |
| `template` | automático | 1 | 2 | 0.0 |
| `hcl` | automático | 1 | 3 | 0.0 |
| `markdown` | automático | 1 | 3 | 0.0 |
| `msgpack` | automático | 1 | 3 | 0.0 |
| `flexbox` | automático | 1 | 4 | 0.0 |
| `resilience` | automático | 1 | 5 | 0.0 |
| `rich` | automático | 1 | 5 | 0.0 |
| `phone` | automático | 1 | 6 | 0.0 |
| `yara` | automático | 1 | 6 | 0.0 |
| `cli` | automático | 1 | 7 | 0.0 |
| `cron` | automático | 1 | 7 | 0.0 |
| `multipart` | automático | 1 | 7 | 0.0 |
| `onnxruntime` | automático | 1 | 7 | 0.0 |
| `ratelimit` | automático | 1 | 7 | 0.0 |
| `i18n` | automático | 1 | 8 | 0.0 |
| `progress` | automático | 1 | 8 | 0.0 |
| `diagnostics` | automático | 1 | 9 | 0.0 |
| `ids` | automático | 1 | 9 | 0.0 |
| `noise` | automático | 1 | 9 | 0.0 |
| `scrape` | automático | 1 | 9 | 0.0 |
| `totp` | automático | 1 | 9 | 0.0 |
| `mapper` | automático | 1 | 10 | 0.0 |
| `prompt` | automático | 1 | 10 | 0.0 |
| `rbac` | automático | 1 | 10 | 0.0 |
| `treesitter` | automático | 1 | 10 | 0.0 |
| `flatbuffers` | automático | 1 | 11 | 0.0 |
| `qrcode` | automático | 1 | 11 | 0.0 |
| `symbolic` | automático | 1 | 11 | 0.0 |
| `metrics` | automático | 1 | 12 | 0.0 |
| `money` | automático | 1 | 12 | 0.0 |
| `wasm` | automático | 1 | 12 | 0.0 |
| `dialogue` | automático | 1 | 13 | 0.0 |
| `logger` | automático | 1 | 13 | 0.0 |
| `crowd` | automático | 1 | 14 | 0.0 |
| `mp3` | automático | 1 | 14 | 0.0 |
| `geo` | automático | 1 | 15 | 0.0 |
| `iso8583` | automático | 1 | 16 | 0.0 |
| `science` | automático | 1 | 16 | 0.0 |
| `ecs` | automático | 1 | 17 | 0.0 |
| `secp256k1` | automático | 1 | 18 | 0.0 |
| `faker` | automático | 1 | 19 | 0.0 |
| `ta` | automático | 1 | 19 | 0.0 |
| `unicode_en` | automático | 1 | 19 | 0.0 |
| `astronomy` | automático | 1 | 20 | 0.0 |
| `bench` | automático | 1 | 20 | 0.0 |
| `glob` | automático | 1 | 20 | 0.0 |
| `quant` | automático | 1 | 21 | 0.0 |
| `capstone` | automático | 1 | 22 | 0.0 |
| `hexgrid` | automático | 1 | 22 | 0.0 |
| `protobuf` | automático | 1 | 22 | 0.0 |
| `vorbis` | automático | 1 | 22 | 0.0 |
| `suricata` | automático | 1 | 24 | 0.0 |
| `vad` | automático | 1 | 24 | 0.0 |
| `eventloop` | automático | 1 | 25 | 0.0 |
| `input_sim` | automático | 1 | 25 | 0.0 |
| `proj` | automático | 1 | 25 | 0.0 |
| `zeroconf` | automático | 1 | 25 | 0.0 |
| `chart` | automático | 1 | 26 | 0.0 |
| `shader` | automático | 1 | 26 | 0.0 |
| `ink` | automático | 1 | 27 | 0.0 |
| `tailwind` | automático | 1 | 27 | 0.0 |
| `geometry2d` | automático | 1 | 29 | 0.0 |
| `ml` | automático | 1 | 29 | 0.0 |
| `ndarray` | automático | 1 | 29 | 0.0 |
| `shaping` | automático | 1 | 29 | 0.0 |
| `trees` | automático | 1 | 29 | 0.0 |
| `numeric` | automático | 1 | 30 | 0.0 |
| `sysinfo` | automático | 1 | 30 | 0.0 |
| `archive` | automático | 1 | 32 | 0.0 |
| `hidapi` | automático | 1 | 32 | 0.0 |
| `rdkit` | automático | 1 | 33 | 0.0 |
| `reverseproxy` | automático | 1 | 33 | 0.0 |
| `embeddb` | automático | 1 | 34 | 0.0 |
| `fixedphysics` | automático | 1 | 34 | 0.0 |
| `llamacpp` | automático | 1 | 34 | 0.0 |
| `zeromq` | automático | 1 | 34 | 0.0 |
| `raft` | automático | 1 | 35 | 0.0 |
| `compress` | automático | 1 | 36 | 0.0 |
| `whispercpp` | automático | 1 | 36 | 0.0 |
| `libusb` | automático | 1 | 38 | 0.0 |
| `openblas` | automático | 1 | 38 | 0.0 |
| `audio3d` | automático | 1 | 39 | 0.0 |
| `kvstore` | automático | 1 | 39 | 0.0 |
| `parallel` | automático | 1 | 39 | 0.0 |
| `bio` | automático | 1 | 40 | 0.0 |
| `code_analysis` | automático | 1 | 40 | 0.0 |
| `jit_asm` | automático | 1 | 40 | 0.0 |
| `autograd` | automático | 1 | 41 | 0.0 |
| `ebpf` | automático | 1 | 41 | 0.0 |
| `iouring` | automático | 1 | 41 | 0.0 |
| `noise_protocol` | automático | 1 | 42 | 0.0 |
| `libgit2` | automático | 1 | 43 | 0.0 |
| `libssh2` | automático | 1 | 43 | 0.0 |
| `notify` | automático | 1 | 43 | 0.0 |
| `redisx` | automático | 1 | 44 | 0.0 |
| `serialport` | automático | 1 | 45 | 0.0 |
| `linalg` | automático | 1 | 46 | 0.0 |
| `logging` | automático | 1 | 47 | 0.0 |
| `jolt` | automático | 1 | 48 | 0.0 |
| `graph` | automático | 1 | 49 | 0.0 |
| `gsl` | automático | 1 | 50 | 0.1 |
| `dbus` | automático | 1 | 52 | 0.1 |
| `windows` | automático | 1 | 53 | 0.1 |
| `scenetree` | automático | 1 | 54 | 0.1 |
| `asyncrt` | automático | 1 | 55 | 0.1 |
| `casco` | automático | 1 | 62 | 0.1 |
| `io` | automático | 1 | 64 | 0.1 |
| `mqtt` | automático | 1 | 64 | 0.1 |
| `quaternion` | automático | 1 | 64 | 0.1 |
| `cache` | automático | 1 | 74 | 0.1 |
| `web` | automático | 1 | 76 | 0.1 |
| `db` | automático | 1 | 97 | 0.1 |
| `esquema` | automático | 1 | 114 | 0.1 |
| `secretos` | automático | 1 | 115 | 0.1 |
| `vecindad` | automático | 1 | 120 | 0.1 |
| `hoja` | automático | 1 | 122 | 0.1 |
| `cola` | automático | 1 | 127 | 0.1 |
| `paseo` | automático | 1 | 130 | 0.1 |
| `crypto` | automático | 1 | 131 | 0.1 |
| `regla` | automático | 1 | 134 | 0.1 |
| `traza` | automático | 1 | 143 | 0.1 |
| `contrato` | automático | 1 | 144 | 0.1 |
| `lee_excel` | automático | 1 | 160 | 0.2 |
| `sobre` | automático | 1 | 167 | 0.2 |
| `mosaico` | automático | 1 | 171 | 0.2 |
| `fourier` | automático | 1 | 179 | 0.2 |
| `objetos` | automático | 1 | 184 | 0.2 |
| `gramatica` | automático | 1 | 186 | 0.2 |
| `indice` | automático | 1 | 193 | 0.2 |
| `proceso` | automático | 1 | 216 | 0.2 |
| `puertos` | automático | 1 | 219 | 0.2 |
| `descubre` | automático | 1 | 234 | 0.2 |
| `estadistica` | automático | 1 | 238 | 0.2 |
| `torrente` | automático | 1 | 264 | 0.3 |
| `nlp` | automático | 1 | 279 | 0.3 |
| `red` | automático | 1 | 287 | 0.3 |
| `entidades` | automático | 1 | 291 | 0.3 |
| `depura` | automático | 1 | 308 | 0.3 |
| `tabla` | automático | 1 | 310 | 0.3 |
| `agenda` | automático | 1 | 330 | 0.3 |
| `atributo` | automático | 1 | 330 | 0.3 |
| `correo_rapido` | automático | 1 | 348 | 0.3 |
| `auditoria` | revisión | 1 | 138 | 0.4 |
| `graficos` | automático | 1 | 389 | 0.4 |
| `federa` | automático | 1 | 395 | 0.4 |
| `antivirus` | automático | 1 | 412 | 0.4 |
| `buscador` | automático | 1 | 415 | 0.4 |
| `molde` | automático | 1 | 459 | 0.5 |
| `tuberia` | automático | 1 | 460 | 0.5 |
| `tunel` | automático | 1 | 465 | 0.5 |
| `robotica` | automático | 1 | 489 | 0.5 |
| `mapeador` | automático | 1 | 490 | 0.5 |
| `clave` | automático | 1 | 516 | 0.5 |
| `recolecta` | automático | 1 | 528 | 0.5 |
| `navegacion` | automático | 1 | 529 | 0.5 |
| `bandeja` | automático | 1 | 536 | 0.5 |
| `ligero` | revisión | 1 | 286 | 0.5 |
| `rayo_json` | automático | 1 | 559 | 0.6 |
| `cadena` | automático | 1 | 560 | 0.6 |
| `cartero` | revisión | 1 | 310 | 0.6 |
| `gpu` | automático | 1 | 622 | 0.6 |
| `formato_web` | automático | 1 | 635 | 0.6 |
| `empaca` | automático | 1 | 682 | 0.7 |
| `textura` | automático | 1 | 682 | 0.7 |
| `redis` | revisión | 1 | 190 | 0.7 |
| `certifica` | revisión | 1 | 443 | 0.7 |
| `semilla` | revisión | 1 | 446 | 0.7 |
| `revelado` | automático | 1 | 733 | 0.7 |
| `territorio` | automático | 1 | 827 | 0.8 |
| `vision` | revisión | 1 | 618 | 0.9 |
| `grafo_api` | automático | 1 | 890 | 0.9 |
| `flujo` | revisión | 1 | 644 | 0.9 |
| `cristal` | revisión | 1 | 324 | 0.9 |
| `trazo` | automático | 1 | 952 | 1.0 |
| `documento` | revisión | 1 | 756 | 1.0 |
| `columnas` | automático | 1 | 1017 | 1.0 |
| `contenedor` | revisión | 1 | 553 | 1.1 |
| `intermedio` | automático | 1 | 1063 | 1.1 |
| `emulador` | automático | 1 | 1083 | 1.1 |
| `colas` | revisión | 1 | 595 | 1.1 |
| `terminal` | revisión | 1 | 634 | 1.1 |
| `fichas` | revisión | 1 | 676 | 1.2 |
| `mezcla` | revisión | 1 | 976 | 1.5 |
| `assets` | revisión | 1 | 186 | 1.7 |
| `sonda` | revisión | 1 | 1051 | 1.8 |
| `estudio` | revisión | 1 | 374 | 2.1 |
| `puente` | revisión | 1 | 1577 | 2.6 |
| `blindaje` | revisión | 1 | 1664 | 2.8 |
| `analitica` | rediseño | 1 | 2454 | 3.5 |
| `wasi` | revisión | 1 | 160 | 7.9 |
| `ensayo` | rediseño | 1 | 393 | 8.6 |
| `helmet` | automático | 2 | 5 | 0.0 |
| `graphql` | automático | 2 | 6 | 0.0 |
| `paseto` | automático | 2 | 7 | 0.0 |
| `secrets` | automático | 2 | 8 | 0.0 |
| `vectors` | automático | 2 | 9 | 0.0 |
| `search` | automático | 2 | 11 | 0.0 |
| `envelope` | automático | 2 | 12 | 0.0 |
| `openapi` | automático | 2 | 13 | 0.0 |
| `queue` | automático | 2 | 13 | 0.0 |
| `validator` | automático | 2 | 13 | 0.0 |
| `read_xlsx` | automático | 2 | 14 | 0.0 |
| `tracing` | automático | 2 | 14 | 0.0 |
| `gdal` | automático | 2 | 18 | 0.0 |
| `gstreamer` | automático | 2 | 18 | 0.0 |
| `libwebp` | automático | 2 | 18 | 0.0 |
| `parser` | automático | 2 | 18 | 0.0 |
| `dataframe` | automático | 2 | 19 | 0.0 |
| `fft` | automático | 2 | 19 | 0.0 |
| `duckdb` | automático | 2 | 23 | 0.0 |
| `xlsx` | automático | 2 | 23 | 0.0 |
| `mujoco` | automático | 2 | 24 | 0.0 |
| `texcompress` | automático | 2 | 24 | 0.0 |
| `tilemap` | automático | 2 | 24 | 0.0 |
| `entities` | automático | 2 | 25 | 0.0 |
| `bundler` | automático | 2 | 26 | 0.0 |
| `unicorn` | automático | 2 | 26 | 0.0 |
| `schedule` | automático | 2 | 27 | 0.0 |
| `ssa_ir` | automático | 2 | 28 | 0.0 |
| `password` | automático | 2 | 30 | 0.0 |
| `fulltext` | automático | 2 | 31 | 0.0 |
| `tokenizers` | automático | 2 | 31 | 0.0 |
| `tauri` | automático | 2 | 32 | 0.0 |
| `clamav` | automático | 2 | 34 | 0.0 |
| `hypermedia` | automático | 2 | 34 | 0.0 |
| `s3` | automático | 2 | 34 | 0.0 |
| `stats` | automático | 2 | 34 | 0.0 |
| `columnar` | automático | 2 | 35 | 0.0 |
| `dapper` | automático | 2 | 36 | 0.0 |
| `nats` | automático | 2 | 36 | 0.0 |
| `evm` | automático | 2 | 37 | 0.0 |
| `simdjson` | automático | 2 | 37 | 0.0 |
| `mailbox` | automático | 2 | 38 | 0.0 |
| `navmesh` | automático | 2 | 38 | 0.0 |
| `portmap` | automático | 2 | 38 | 0.0 |
| `pdf` | automático | 2 | 39 | 0.0 |
| `oidc` | automático | 2 | 40 | 0.0 |
| `opencv` | automático | 2 | 41 | 0.0 |
| `portaudio` | automático | 2 | 41 | 0.0 |
| `workflow` | automático | 2 | 41 | 0.0 |
| `hdwallet` | automático | 2 | 42 | 0.0 |
| `httpclient` | automático | 2 | 43 | 0.0 |
| `kafka` | automático | 2 | 44 | 0.0 |
| `libpcap` | automático | 2 | 44 | 0.0 |
| `serde` | automático | 2 | 44 | 0.0 |
| `wireguard` | automático | 2 | 46 | 0.0 |
| `dbmapper` | automático | 2 | 47 | 0.0 |
| `tui` | automático | 2 | 47 | 0.0 |
| `dap` | automático | 2 | 48 | 0.0 |
| `pipeline` | automático | 2 | 48 | 0.0 |
| `discovery` | automático | 2 | 49 | 0.0 |
| `vips` | automático | 2 | 49 | 0.0 |
| `crawler` | automático | 2 | 50 | 0.1 |
| `mixer` | automático | 2 | 50 | 0.1 |
| `vello` | automático | 2 | 50 | 0.1 |
| `amqp` | automático | 2 | 51 | 0.1 |
| `schema` | automático | 2 | 54 | 0.1 |
| `wgpu` | automático | 2 | 57 | 0.1 |
| `acme` | automático | 2 | 61 | 0.1 |
| `docker` | automático | 2 | 69 | 0.1 |
| `vitest` | automático | 2 | 70 | 0.1 |
| `rustls` | automático | 2 | 86 | 0.1 |
| `interruptor` | automático | 2 | 91 | 0.1 |
| `hibrida` | automático | 2 | 107 | 0.1 |
| `cobro` | automático | 2 | 121 | 0.1 |
| `alerta` | automático | 2 | 150 | 0.1 |
| `entorno` | automático | 2 | 199 | 0.2 |
| `modelo` | automático | 2 | 243 | 0.2 |
| `escaner` | automático | 2 | 256 | 0.3 |
| `api_rapida` | automático | 2 | 336 | 0.3 |
| `extremo` | automático | 2 | 340 | 0.3 |
| `planilla` | automático | 2 | 358 | 0.4 |
| `modelo_db` | automático | 2 | 450 | 0.5 |
| `piloto` | revisión | 2 | 354 | 0.5 |
| `composicion` | automático | 2 | 470 | 0.5 |
| `transporte` | automático | 2 | 488 | 0.5 |
| `fuente` | automático | 2 | 505 | 0.5 |
| `correo` | automático | 2 | 621 | 0.6 |
| `consulta_archivos` | automático | 2 | 727 | 0.7 |
| `malla` | revisión | 2 | 650 | 1.2 |
| `veloz` | revisión | 2 | 1108 | 1.4 |
| `ajustes` | automático | 2 | 1391 | 1.4 |
| `auth` | revisión | 2 | 193 | 1.4 |
| `directo` | revisión | 2 | 1279 | 1.5 |
| `senal` | revisión | 2 | 326 | 2.1 |
| `flags` | automático | 3 | 8 | 0.0 |
| `sqlfiles` | automático | 3 | 12 | 0.0 |
| `pivot` | automático | 3 | 14 | 0.0 |
| `errors` | automático | 3 | 18 | 0.0 |
| `payments` | automático | 3 | 20 | 0.0 |
| `leptonica` | automático | 3 | 29 | 0.0 |
| `libcurl` | automático | 3 | 30 | 0.0 |
| `config` | automático | 3 | 31 | 0.0 |
| `hybrid` | automático | 3 | 33 | 0.0 |
| `typeset` | automático | 3 | 34 | 0.0 |
| `trpc` | automático | 3 | 36 | 0.0 |
| `signalr` | automático | 3 | 37 | 0.0 |
| `fastapi` | automático | 3 | 38 | 0.0 |
| `mailer` | automático | 3 | 41 | 0.0 |
| `testcontainers` | automático | 3 | 48 | 0.0 |
| `libp2p` | automático | 3 | 49 | 0.0 |
| `orm` | automático | 3 | 50 | 0.1 |
| `browser` | automático | 3 | 63 | 0.1 |
| `quinn` | automático | 3 | 65 | 0.1 |
| `webrtc` | automático | 3 | 81 | 0.1 |
| `orquesta` | revisión | 3 | 243 | 0.4 |
| `lector` | automático | 3 | 472 | 0.5 |
| `optimalla` | automático | 3 | 570 | 0.6 |
| `carga3d` | revisión | 3 | 584 | 0.8 |
| `juego` | revisión | 3 | 376 | 0.9 |
| `formatos` | automático | 3 | 911 | 0.9 |
| `recolector` | revisión | 3 | 817 | 0.9 |
| `panel` | automático | 3 | 948 | 0.9 |
| `vector` | automático | 3 | 972 | 1.0 |
| `pines` | revisión | 3 | 794 | 1.4 |
| `conversor` | automático | 3 | 1406 | 1.4 |
| `logpipe` | automático | 4 | 14 | 0.0 |
| `tesseract` | automático | 4 | 27 | 0.0 |
| `gltf` | automático | 4 | 28 | 0.0 |
| `docconvert` | automático | 4 | 31 | 0.0 |
| `dataformat` | automático | 4 | 35 | 0.0 |
| `meshopt` | automático | 4 | 36 | 0.0 |
| `kubernetes` | automático | 4 | 40 | 0.0 |
| `vectorgfx` | automático | 4 | 73 | 0.1 |
| `imgui` | automático | 4 | 81 | 0.1 |
| `gpio` | automático | 4 | 94 | 0.1 |
| `mini_gui` | automático | 4 | 133 | 0.1 |
| `animacion` | automático | 4 | 350 | 0.3 |
| `manipulador` | automático | 4 | 527 | 0.5 |
| `importa3d` | automático | 4 | 638 | 0.6 |
| `pizarra` | revisión | 4 | 505 | 0.8 |
| `esqueleto` | automático | 4 | 1074 | 1.1 |
| `nativa` | revisión | 4 | 1020 | 1.8 |
| `lottie` | automático | 5 | 27 | 0.0 |
| `meshio` | automático | 5 | 34 | 0.0 |
| `nuklear` | automático | 5 | 44 | 0.0 |
| `canvasobjects` | automático | 5 | 50 | 0.1 |
| `skeleton2d` | automático | 5 | 53 | 0.1 |
| `iced` | automático | 5 | 57 | 0.1 |
| `gizmo3d` | automático | 5 | 65 | 0.1 |
| `escritorio` | automático | 5 | 625 | 0.6 |
| `avalonia` | automático | 6 | 17 | 0.0 |

</details>

## English

All 486 stdlib modules (125863 lines) rely on the garbage collector in 6.x. By estimated effort: 402 need only the marks `cforge migrar` adds (`&mut`, `mover`), 80 need manual review (stored closures, threads, mutable globals, C code), and 4 need a redesign with `compartido` + `debil` (back references). Rough total: 223 hours. Generated by `herramientas/propiedad/inventario_stdlib.py`; text-pattern estimates, to be replaced by `cforge migrar --revisar`.
