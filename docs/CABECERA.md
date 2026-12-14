# La cabecera de un bloque

Cada bloque de memoria del asignador lleva antes una palabra de 64 bits: su
cabecera. Este documento es el mapa de esos bits. La definición está en un
solo lugar, las funciones `cab_*` de `runtime/mem.cfv`; `make cabecera-check`
falla si este mapa, esas funciones o las cabeceras reales dejan de coincidir.

## Mapa

| Bits | Nombre | Significado |
|---|---|---|
| 0-4 | clase | El bloque mide `16 << clase` bytes, cabecera incluida (clases 0 a 11: 16 bytes a 32 KiB). |
| 5 | sin punteros | El recolector no recorre el bloque (textos, bytes, números). |
| 6 | reservado | Siempre 0. |
| 7 | libre | El bloque está libre (en una lista libre): la cabecera es `clase + 128`. |
| 8-47 | dueño | Identificador de quien reservó el bloque (40 bits). 0: el hilo principal. Menos de 2^39: un hilo. Desde 2^39: el dominio de un `protegido`. |
| 48-55 | marca | Un byte. 0: normal. 1: compartido (se sincroniza solo: una tarea). 2 a 254: congelado; marca - 2 es el sitio del programa donde se congeló. 255: congelado, sitio desconocido. |
| 56 | búfer | El bloque es un búfer de bytes: un texto que `bytes_fijar` y compañía pueden modificar (`bytes_ceros`, `bytes_bufer`, `bytes_copia`). |
| 57 | caché de texto | El texto tiene una entrada en la caché de caracteres de algún hilo (`txt_entrada`): al liberarlo a mano, esas cachés se vacían. |
| 58-61 | reservados | Siempre 0. |
| 62 | extendida | La cabecera lleva dueño, marca, búfer o caché de texto (bits 8-57). |
| 63 | grande | Cabecera negativa: bloque grande (más de 32 KiB), la cabecera es `-tamaño`. Un bloque grande no lleva dueño ni marca. |

Línea de comprobación (la imprime `tests/nativo/13_cabecera.cfv`; no editar a mano):

```
mapa: clase=0-4 sin_punteros=5 reservado=6 libre=7 dueno=8-47 marca=48-55 bufer=56 cache_texto=57 reservados=58-61 extendida=62 grande=63
```

## Cómo se lee

- **Negativa** (bit 63): bloque grande.
- **Menor que 128**: bloque vivo, sin dueño (lo reservó el hilo principal o el programa no tiene hilos).
- **Con el bit 62**: bloque vivo, con dueño o con marca.
- **Cualquier otro valor** (128 o más, sin el bit 62): bloque libre, o no es una
  cabecera sino un puntero. Pasa en las listas juntas: la palabra anterior al
  vector y a los datos es un puntero al propio bloque. Por eso el bit 62 es
  necesario: un puntero nunca lo tiene, y sin él un dueño en los bits 8-47 no
  se distinguiría de una dirección.

## La marca: congelado y compartido

- La marca es el byte de dirección `caja - 2` (bits 48-55 de la cabecera del
  bloque de la caja). Lo ponen `congelar(…)` (en profundidad) y el runtime en
  sus objetos compartidos (`dyn_marcar`).
- Un bloque con marca no se modifica. Lo comprueban las funciones que
  escriben (`vec_agregar`, `vec_fijar`, `vec_quitar_ultimo`, `map_fijar`,
  `map_quitar`, `dyn_celda_guardar`) y el código en línea del compilador
  (`saltar_si_marcada` y `x64_fijar_campo_cache`), que ante una marca dejan
  la decisión al runtime.
- Una lista junta y un objeto chico viven en el bloque de su caja: desde su
  vec o su mapa, la cabecera está 24 bytes antes (`mem_cab_de`). Si el vec,
  el mapa o el cierre están en otro bloque, ese bloque lleva la misma marca.
- El sitio (marca - 2) es un índice en la tabla de sitios de la página de
  fronteras (`dyn_sitio_congelar`): hasta 253 lugares distintos del programa;
  los siguientes quedan como 255 (congelado, sin sitio en el mensaje).

## El dueño

- Solo se escribe cuando el programa tiene hilos y el bloque lo reserva un
  hilo que no es el principal. Sin hilos, las cabeceras son las de siempre:
  no cuesta memoria ni tiempo.
- El identificador es un contador que no se repite en la vida del proceso
  (`mem_hilo_nuevo`). Cada hilo guarda el suyo, ya armado (bit 62 más el
  contador en los bits 8-47), junto a su caché de bloques, en el registro
  que tiene en la base de su pila (registro + 288); reservar un bloque lo
  copia con una sola lectura.
- Los identificadores desde 2^39 son de los dominios de `protegido(…)`
  (`mem_dominio_nuevo`): lo que vive dentro de un protegido lleva el de su
  dominio, y lo que entra o sale se copia (`dyn_barrera`).
- Límite: 2^39 - 1 hilos creados por proceso (549 755 813 887) y otros
  tantos protegidos. Al llegar, crear un hilo termina el programa con el
  error "se agotaron los identificadores de hilo"; repetir identificadores
  confundiría a los dueños. Creando 10 000 hilos por segundo, el límite
  llega en 1,7 años.
  `CFORGE_HILOS_DESDE=N` hace partir el contador de N: solo para probar el
  límite.

## Quién arma o lee cabeceras

Cambiar el mapa obliga a revisar todos estos lugares:

| Lugar | Qué hace |
|---|---|
| `runtime/mem.cfv`, funciones `cab_*`, `mem_hilo_nuevo`, `mem_dominio_nuevo` | La definición y los identificadores. |
| `runtime/mem.cfv`: `mem_marca`, `mem_poner_marca`, `mem_dueno`, `mem_poner_dueno` | Leen y ponen la marca y el dueño. |
| `runtime/vec.cfv`, `runtime/map.cfv` (funciones que escriben), `runtime/dyn.cfv` (`dyn_celda_guardar`, `dyn_fijar_indice`) | Rechazan escribir en un bloque con marca. |
| `bootstrap/nativo/cforge_self.cfv`: `saltar_si_marcada`, `x64_fijar_campo_cache` | Escrituras en línea: miran el byte de la marca. |
| `runtime/mem.cfv`: `mem_reservar_cuenta`, `mem_cache_llenar`, `mem_cache_tomar`, `mem_reservar_con_hilos` | Arman la cabecera (clase, sin punteros, dueño). |
| `runtime/mem.cfv`: `mem_liberar_sin_cerrojo`, `gc_considerar`, `gc_escanear`, `gc_marcar_pila`, `gc_bloque_vivo`, `gc_barrer_trozo` | Deciden si un bloque está vivo, libre o es grande. |
| `runtime/cripto.cfv` (borrado seguro) | Lee la clase para saber cuánto borrar. |
| `bootstrap/nativo/gen_x64.cfv`, reserva en línea | Arma `clase` o `clase + 32`; `x64_cabecera_valida` impide cualquier otro bit al compilar. |
| `bootstrap/nativo/ens/gc_marcar.x64.ens` | Marcado rápido en x86-64: vivo si es menor que 128 o tiene el bit 62. |
| `bootstrap/nativo/ens/gc_barrer.x64.ens` | Barrido rápido en x86-64: lee la clase y deja `clase + 128`. |

## Comprobaciones

- `make cabecera-check` (parte de `make release-check`):
  - los campos no comparten bits y cubren los 64;
  - las cabeceras que arma el asignador solo usan clase, sin punteros y libre;
  - el identificador de hilo solo toca el bit 62 y los bits 8-47;
  - la marca se pone y se lee sin tocar la clase ni el dueño, y es el byte `caja - 2`;
  - la línea de comprobación de este documento es la que sale del código;
  - al agotar los identificadores, el programa termina con el error claro.
- Al compilar el compilador: `x64_cabecera_valida`.
