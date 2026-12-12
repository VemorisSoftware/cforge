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
| 8-47 | hilo dueño | Identificador del hilo que reservó el bloque (40 bits). 0: el hilo principal. |
| 48-61 | reservados | Siempre 0. Guardados para marcas por objeto (por ejemplo "congelado"). |
| 62 | con dueño | La cabecera lleva un hilo dueño en los bits 8-47. |
| 63 | grande | Cabecera negativa: bloque grande (más de 32 KiB), la cabecera es `-tamaño`. Un bloque grande no lleva dueño. |

Línea de comprobación (la imprime `tests/nativo/13_cabecera.cfv`; no editar a mano):

```
mapa: clase=0-4 sin_punteros=5 reservado=6 libre=7 dueno=8-47 reservados=48-61 con_dueno=62 grande=63
```

## Cómo se lee

- **Negativa** (bit 63): bloque grande.
- **Menor que 128**: bloque vivo, sin dueño (lo reservó el hilo principal o el programa no tiene hilos).
- **Con el bit 62**: bloque vivo, con hilo dueño.
- **Cualquier otro valor** (128 o más, sin el bit 62): bloque libre, o no es una
  cabecera sino un puntero. Pasa en las listas juntas: la palabra anterior al
  vector y a los datos es un puntero al propio bloque. Por eso el bit 62 es
  necesario: un puntero nunca lo tiene, y sin él un dueño en los bits 8-47 no
  se distinguiría de una dirección.

## El hilo dueño

- Solo se escribe cuando el programa tiene hilos y el bloque lo reserva un
  hilo que no es el principal. Sin hilos, las cabeceras son las de siempre:
  no cuesta memoria ni tiempo.
- El identificador es un contador que no se repite en la vida del proceso
  (`mem_hilo_nuevo`). Cada hilo guarda el suyo, ya armado (bit 62 más el
  contador en los bits 8-47), junto a su caché de bloques, en el registro
  que tiene en la base de su pila (registro + 288); reservar un bloque lo
  copia con una sola lectura.
- Límite: 2^40 - 1 hilos creados por proceso (1 099 511 627 775). Al llegar,
  crear un hilo termina el programa con el error "se agotaron los
  identificadores de hilo"; repetir identificadores confundiría a los dueños.
  Creando 10 000 hilos por segundo, el límite llega en unos 3,5 años.
  `CFORGE_HILOS_DESDE=N` hace partir el contador de N: solo para probar el
  límite.

## Quién arma o lee cabeceras

Cambiar el mapa obliga a revisar todos estos lugares:

| Lugar | Qué hace |
|---|---|
| `runtime/mem.cfv`, funciones `cab_*` y `mem_hilo_nuevo` | La definición y el identificador del hilo. |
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
  - la línea de comprobación de este documento es la que sale del código;
  - al agotar los identificadores, el programa termina con el error claro.
- Al compilar el compilador: `x64_cabecera_valida`.
