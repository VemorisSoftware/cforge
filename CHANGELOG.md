# Changelog — C-Forge

Sitio oficial: [c-forge.org](https://c-forge.org)

## 6.29.2 — 2026-12-29

<!-- web
change | La 6.30 no tendrá recolector, y esta versión cierra la serie 6.29 | El compilador avisa de lo que cambia en la 6.30, cforge actualizar pide confirmación antes de pasar a ella y los acentos llegan bien a la consola de Windows. | 6.30 will have no garbage collector, and this release closes the 6.29 series | The compiler warns about what changes in 6.30, cforge update asks for confirmation before moving to it, and accents reach the Windows console correctly.
-->

> **La 6.30 no tendrá recolector de basura, y esta es la última versión de
> la serie 6.29.** Habíamos dicho que la propiedad obligatoria llegaría en
> la 7.0: se adelanta a la 6.30, y algunos programas tendrán que cambiar.
> También cambia el soporte prometido: la 6.29 recibe arreglos solo para
> fallas graves de seguridad, hasta 6 meses después de que salga la 6.30
> (antes eran 12 meses), y la 6.28 ya no recibe arreglos. El anuncio está
> en [`docs/anuncios/6.30-sin-recolector.md`](https://github.com/VemorisSoftware/cforge/blob/main/docs/anuncios/6.30-sin-recolector.md)
> y la política en `docs/COMPATIBILIDAD.md`.
>
> *6.30 will have no garbage collector, and this is the last release of
> the 6.29 series. We had said mandatory ownership would arrive in 7.0: it
> is brought forward to 6.30, and some programs will have to change. The
> promised support changes too: 6.29 receives fixes only for serious
> security flaws, until 6 months after 6.30 is released (it used to be 12
> months), and 6.28 no longer receives fixes. The announcement is in
> [`docs/anuncios/6.30-sin-recolector.en.md`](https://github.com/VemorisSoftware/cforge/blob/main/docs/anuncios/6.30-sin-recolector.en.md)
> and the policy in `docs/COMPATIBILIDAD.md`.*

Después de actualizar, **recompila y redistribuye tus programas**: cada
programa compilado lleva el runtime adentro.
*After updating, **rebuild and redistribute your programs**: every compiled
program embeds the runtime.*

### Hacia la 6.30

- El aviso de `cforge build` y `cforge check` nombra la 6.30 (antes decía
  «7.0 (16 de junio de 2027)»). Cuenta lo que detecta el revisor de la
  6.29; la 6.30 pide además las firmas de las funciones. Se apaga igual que
  antes, con `CFORGE_AVISOS_7=0`.
  *The `cforge build` and `cforge check` warning names 6.30 (it used to say
  "7.0 (June 16, 2027)"). It counts what the 6.29 checker detects; 6.30
  also requires function signatures. `CFORGE_AVISOS_7=0` still silences
  it.*
- Anuncio en español e inglés: `docs/anuncios/6.30-sin-recolector.md` y
  `docs/anuncios/6.30-sin-recolector.en.md`.
- `docs/COMPATIBILIDAD.md`: sección nueva «Un cambio que rompe programas,
  una sola vez: la 6.30», con lo que cambia en el lenguaje y en el soporte.
  Desde la 6.30 recibe arreglos solo la versión menor actual; la anterior,
  solo fallas graves de seguridad durante 6 meses y solo cuando pasar a la
  nueva obliga a cambiar código.
- `SECURITY.md` y `SECURITY.en.md`: las series con soporte, y que la
  diferencia de tiempo de SHA-512, HMAC-SHA-512 y ChaCha20-Poly1305 en AMD
  EPYC 7763 y 9V74 sigue en la 6.29.2 y su corrección está prevista para la
  6.30.
- La guía `docs/guias/migrar-a-7.md` y su versión en inglés hablan de la
  6.30.
- Esta versión no cambia la criptografía ni el revisor de préstamos.

### Windows

- El texto llega a la consola como UTF-16: los acentos y la «ñ» se ven
  bien con cualquier página de códigos, sin `chcp 65001`. Con la salida
  redirigida a un archivo o a otro programa sigue saliendo UTF-8.
  *Text reaches the console as UTF-16: accents display correctly with any
  code page. Redirected output is still UTF-8.*

### Órdenes

- `cforge actualizar` / `cforge update`: si la versión más nueva no
  continúa la serie instalada (cambia cosas del lenguaje), lo dice, muestra
  la explicación, ofrece `cforge migrar --revisar` y se queda en la serie;
  con `--si` / `--yes` pasa a la nueva. Los actualizadores anteriores (6.26
  a 6.29.1) siguen recibiendo la última versión de su serie.
  *If the newest release does not continue the installed series, the
  updater says so, offers `cforge migrate --check` and stays in the series;
  `--yes` moves to the new one.*
- `install.sh` e `install.ps1`: con una serie anterior ya instalada, avisan
  y preguntan antes de pasar a una serie nueva; sin terminal dejan la última
  de la serie anterior. Quien instala por primera vez recibe la más nueva.
  Con `CFORGE_VERSION` se instala la que se pide.
  *With an earlier series installed, the installers warn and ask before
  moving to a new series; without a terminal they keep the last release of
  the earlier series.*
- `cforge vigilar`: un guardado en dos tiempos recompila una sola vez.
  *`cforge watch`: a two-step save rebuilds once.*

### Documentación

- `README.en.md` y `SECURITY.en.md`: el README y la política de seguridad
  en inglés.
- `SECURITY.md`: tabla de qué es de tiempo constante, con las excepciones
  medidas en AMD EPYC 7763 y 9V74 (las mediciones no concluyentes van
  aparte) y enlaces a los avisos.
- Español e inglés: qué cambia entre los dos idiomas (los mensajes de error
  y algunos valores al imprimir) y recomendación de usar uno solo en
  proyectos grandes.

### Publicación

- `latest.json` puede nombrar una versión que abre una serie nueva sin que
  los actualizadores anteriores cambien de serie; una versión de una serie
  anterior sale como mantenimiento y actualiza ese archivo sola.
- Cada versión publicada se comprueba (instalación limpia y encima de la
  anterior) en Linux, macOS y Windows, x64 y ARM64.

### Pruebas

- Los actualizadores publicados (6.26.0 a 6.29.1) y los instaladores frente
  a una serie nueva, con paquetes reales firmados, en Linux, macOS (Intel y
  ARM64) y Windows (x64 y ARM64).
- Español, inglés y mezclado dan el mismo programa (`tests/idiomas`).
- La consola de Windows con acentos (`tests/consola`).
- Fuzz Lab de 30 minutos: 0 fallas (`docs/fuzz/6.29.2.md`).

## 6.29.1 — 2026-12-26

<!-- web
fix | Mantenimiento de la criptografía | AES y SHA-256 usan las instrucciones del procesador en x86-64; aes_descifrar y crypto_descifrar_heredado se retiran y las reemplaza aes_descifrar_heredado. | Cryptography maintenance | AES and SHA-256 use the processor's instructions on x86-64; aes_descifrar and crypto_descifrar_heredado are retired, replaced by aes_descifrar_heredado.
-->

> **Retiradas en esta versión: `aes_descifrar` y `crypto_descifrar_heredado`.**
> Usarlas es ahora un error al compilar. Reemplazo para migrar datos
> guardados: `aes_descifrar_heredado(clave, cifrado)`, que entrega el texto
> o `nulo`. `cforge migrar --retiradas [carpeta]` hace el cambio. Lo ya
> cifrado se sigue abriendo: el formato no cambió. Regla aplicada:
> `docs/COMPATIBILIDAD.md`, «Seguridad».
>
> *Retired in this release: `aes_descifrar` and `crypto_descifrar_heredado`.
> Using them is now a compile error. Replacement to migrate stored data:
> `aes_descifrar_heredado(key, ciphertext)`, which returns the text or
> `null`. `cforge migrate --retired [folder]` applies the change. Existing
> ciphertexts still open: the format did not change. Rule applied:
> `docs/COMPATIBILIDAD.md`, "Security".*

Después de actualizar, **recompila y redistribuye tus programas**: cada
programa compilado lleva el runtime adentro.
*After updating, **rebuild and redistribute your programs**: every compiled
program embeds the runtime.*

### Criptografía

- AES (bloque y expansión de clave) y SHA-256 usan las instrucciones del
  procesador (AES-NI y SHA) en x86-64 cuando existen; el código anterior
  queda de respaldo. Mismas salidas. SHA-256 de 1,28 MB: 1,1 ms contra
  54,7 ms con el respaldo (una máquina, una medición).
- La conversión a hexadecimal y los bloques de clave de HMAC trabajan con
  operaciones de 64 bits.
- `base64_codificar` y `base64_decodificar` calculan cada símbolo con
  máscaras de bits. Mismas salidas.
- Función nueva `aes_descifrar_heredado`. Se retiran `aes_descifrar` y
  `crypto_descifrar_heredado`.
- `cforge migrar --retiradas` / `cforge migrate --retired`.

### Pruebas

- Arnés de mediciones nuevo (`tests/seguridad/dudect/`), obligatorio en CI
  en Linux x86-64 y ARM64, macOS Intel y Apple Silicon y Windows x64.
- Wycheproof (5.740 vectores) por los dos caminos de AES y SHA-256.
- `aes_descifrar_heredado` abre datos cifrados con las versiones 6.11.5,
  6.15.0, 6.24.2, 6.27.0, 6.27.3 y 6.29.0.
- Fuzz Lab de 30 minutos: 0 fallas (`docs/fuzz/6.29.1.md`).

### Avisos de seguridad

- [GHSA-3r95-6jjg-66w2](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-3r95-6jjg-66w2): AES-CBC sin autenticar.
- [GHSA-5w74-25g3-cx4g](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-5w74-25g3-cx4g): tiempo en AMD EPYC 7763 y 9V74, y límite de RSA en ARM64 Neoverse-N2.
- [GHSA-24h7-28hv-892r](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-24h7-28hv-892r): base64 y claves en PEM.

## 6.28.4 — 2026-12-26

<!-- web
fix | Mantenimiento de la criptografía (serie 6.28) | AES y SHA-256 usan las instrucciones del procesador en x86-64; aes_descifrar y crypto_descifrar_heredado se retiran y las reemplaza aes_descifrar_heredado. | Cryptography maintenance | AES and SHA-256 use the processor's instructions on x86-64; aes_descifrar and crypto_descifrar_heredado are retired, replaced by aes_descifrar_heredado.
-->

Versión de mantenimiento de la serie 6.28, con los mismos cambios de la 6.29.1. La versión actual es la 6.29.1.
*Maintenance release for the 6.28 series, with the same changes as 6.29.1. The current version is 6.29.1.*

> **Retiradas en esta versión: `aes_descifrar` y `crypto_descifrar_heredado`.**
> Usarlas es ahora un error al compilar. Reemplazo para migrar datos
> guardados: `aes_descifrar_heredado(clave, cifrado)`, que entrega el texto
> o `nulo`. `cforge migrar --retiradas [carpeta]` hace el cambio. Lo ya
> cifrado se sigue abriendo: el formato no cambió. Regla aplicada:
> `docs/COMPATIBILIDAD.md`, «Seguridad».
>
> *Retired in this release: `aes_descifrar` and `crypto_descifrar_heredado`.
> Using them is now a compile error. Replacement to migrate stored data:
> `aes_descifrar_heredado(key, ciphertext)`, which returns the text or
> `null`. `cforge migrate --retired [folder]` applies the change. Existing
> ciphertexts still open: the format did not change. Rule applied:
> `docs/COMPATIBILIDAD.md`, "Security".*

Después de actualizar, **recompila y redistribuye tus programas**: cada
programa compilado lleva el runtime adentro.
*After updating, **rebuild and redistribute your programs**: every compiled
program embeds the runtime.*

### Criptografía

- AES (bloque y expansión de clave) y SHA-256 usan las instrucciones del
  procesador (AES-NI y SHA) en x86-64 cuando existen; el código anterior
  queda de respaldo. Mismas salidas. SHA-256 de 1,28 MB: 1,1 ms contra
  54,7 ms con el respaldo (una máquina, una medición).
- La conversión a hexadecimal y los bloques de clave de HMAC trabajan con
  operaciones de 64 bits.
- `base64_codificar` y `base64_decodificar` calculan cada símbolo con
  máscaras de bits. Mismas salidas.
- Función nueva `aes_descifrar_heredado`. Se retiran `aes_descifrar` y
  `crypto_descifrar_heredado`.
- `cforge migrar --retiradas` / `cforge migrate --retired`.

### Pruebas

- Arnés de mediciones nuevo (`tests/seguridad/dudect/`), obligatorio en CI
  en Linux x86-64 y ARM64, macOS Intel y Apple Silicon y Windows x64.
- Wycheproof (5.740 vectores) por los dos caminos de AES y SHA-256.
- `aes_descifrar_heredado` abre datos cifrados con las versiones 6.11.5,
  6.15.0, 6.24.2, 6.27.0, 6.27.3 y 6.29.0.
- Fuzz Lab de 30 minutos: 0 fallas (`docs/fuzz/6.28.4.md`).

### Avisos de seguridad

- [GHSA-3r95-6jjg-66w2](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-3r95-6jjg-66w2): AES-CBC sin autenticar.
- [GHSA-5w74-25g3-cx4g](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-5w74-25g3-cx4g): tiempo en AMD EPYC 7763 y 9V74, y límite de RSA en ARM64 Neoverse-N2.
- [GHSA-24h7-28hv-892r](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-24h7-28hv-892r): base64 y claves en PEM.

## 6.29.0 — 2026-12-22

<!-- web
feature | La terminal, con barra de progreso y colores | En una terminal, cforge muestra verbos de estado alineados, una barra de progreso con el módulo que compila y un resumen con el tiempo. Sin terminal (CI, tuberías) la salida es la de siempre. | The terminal, with a progress bar and colors | On a terminal, cforge shows aligned status verbs, a progress bar with the module being compiled and a summary with the time. Without a terminal (CI, pipes) the output is unchanged.
feature | Proyecto: bibliotecas, ejemplos, árbol y limpieza | cforge nuevo --lib, run --example, arbol, metadatos, limpiar y doc --open. | Project: libraries, examples, tree and clean | cforge new --lib, run --example, tree, metadata, clean and doc --open.
feature | Dependencias por ruta, --locked y --offline | Paquetes de la misma máquina con ruta:../carpeta, y compilar sin tocar cforge.lock o sin red. | Path dependencies, --locked and --offline | Packages on the same machine with path:../dir, and building without touching cforge.lock or without the network.
-->

> **Cambio de plan.** Quitar el recolector, que estaba anunciado para la
> 6.29, pasa a la **6.30**, y con él `cforge migrar` escribiendo los
> cambios. La 7.0 sigue para el 16 de junio de 2027.
>
> *Change of plan: removing the garbage collector, announced for 6.29, moves
> to **6.30**, along with `cforge migrate` writing the changes. 7.0 is still
> due on June 16, 2027.*

### La terminal

En una terminal, `cforge` escribe con estilo; sin terminal (CI, una tubería,
`> archivo`) la salida es, byte por byte, la de la 6.28. Todo en
[`docs/TERMINAL.md`](docs/TERMINAL.md).

```
  Compilando hola (hola.cfv)
  Compilando [==================>           ]  60,00 %   9/15 módulos · cripto
   Terminado hola · 44,5 KB · nativo · 15 módulos en 0,26 s
```

- Verbos de estado alineados a la derecha en 12 columnas, en verde;
  `error` en rojo, `aviso` en amarillo, notas en cian.
- Barra de progreso en una línea: porcentaje, cuenta, el módulo que se
  compila y, pasado un segundo, cuánto queda. Se adapta al ancho.
- Resumen final con el tiempo total; `cforge install` dice cuánto bajó y
  `cforge limpiar` cuánto liberó.
- Todo eso va a stderr: la salida estándar es solo del programa.
- `--color=auto|always|never`, `NO_COLOR`, `CLICOLOR_FORCE`, `--quiet`,
  `--verbose` y `--lang en|es` (en una terminal, también `LANG`).
- macOS, Linux y Windows (Windows Terminal y conhost desde Windows 10).

### Proyecto y dependencias

- **`cforge nuevo nombre --lib`:** plantilla de biblioteca (el módulo, una
  prueba y un ejemplo).
- **`cforge run --example nombre`** (`--ejemplo`) y `build --example`:
  `ejemplos/nombre.cfv` o `examples/nombre.cfv`. Sin nombre, los lista.
- **`cforge add ruta:../carpeta`** (`path:`): dependencias por ruta, sin
  copiar ni descargar.
- **`--locked`, `--offline` y `--frozen`** en `install`, `build`, `run`,
  `check` y `test`: no tocar `cforge.lock`, no usar la red, o las dos.
- **`cforge arbol`** (`tree`): árbol de dependencias.
- **`cforge metadatos`** (`metadata`): el proyecto y su grafo de
  dependencias en JSON, para editores y herramientas.
- **`cforge limpiar`** (`clean`, `--simular` / `--dry-run`): borra lo que
  dejó `cforge build` junto a los fuentes.
- **`cforge doc … --open`** (`--abrir`): genera la página y la abre.
- `cforge install --locked` (o cualquier opción) ya no toma la opción por
  el nombre de un paquete.

*English: on a terminal, `cforge` now shows right-aligned status verbs, a
one-line progress bar with the module being compiled, colors and a final
summary; without a terminal the output is byte-for-byte that of 6.28
([`docs/TERMINAL.md`](docs/TERMINAL.md)). New: `cforge new name --lib`,
`run --example`, path dependencies (`cforge add path:../dir`), `--locked` /
`--offline` / `--frozen`, `cforge tree`, `cforge metadata`, `cforge clean`
and `cforge doc --open`.*

### Biblioteca estándar

- **`cronometro`:** nueva `cronometro_comparar_resultados(ra, rb)`, que
  compara dos mediciones ya hechas. `cronometro_comparar` devolvía
  `veces = 0` cuando las dos medianas eran 0; ahora devuelve 1.
- **`web`:** `web_responder(req, estado, cuerpo)` funciona con tres
  argumentos, como decía su documentación: el tipo es
  `text/plain; charset=utf-8` si no se indica.

### Lo que hay que saber

- Los mensajes con estilo van a **stderr**. Un script que lea de una
  terminal el `✓ salida · …` de `cforge build` por stdout ya no lo
  encuentra ahí; con una tubería o en CI sigue igual.
- La barra del compilador se alcanza a ver poco: un programa chico compila
  en centésimas de segundo.
- Mientras `git` descarga un paquete, el giro no se mueve. Queda para la
  6.30.
- **La consola de Windows no se probó en una consola real.** El código
  para Windows Terminal y conhost está, pero en Windows solo se prueba
  automáticamente que sin terminal la salida sea la de siempre.
- Los tamaños van en unidades decimales (1 KB = 1000 bytes) en compilar,
  descargar y limpiar.
- `docs/COMPATIBILIDAD.md`: los 12 meses de arreglos de seguridad después
  de la 7.0 son para **la última 6.x** (antes decía «la 6.29»).

## 6.28.3 — 2026-12-21

<!-- web
fix | Corrección de seguridad en redis, web, mysql, red y RSA-PSS | Correcciones de seguridad en el cliente de Redis, el servidor web, el cliente de MySQL, el cliente HTTP y la verificación RSA-PSS. Si usas alguno, actualiza. | Security fixes in redis, web, mysql, red and RSA-PSS | Security fixes in the Redis client, the web server, the MySQL client, the HTTP client and RSA-PSS verification. If you use any of them, update.
change | regex avisa lo que no soporta | Un patrón con algo que el motor no soporta (\b, referencias, miradas, banderas) ahora da error al compilarlo; antes no coincidía con nada, en silencio. | regex reports what it does not support | A pattern using something the engine does not support (\b, backreferences, lookarounds, flags) is now an error when compiled; before, it silently matched nothing.
-->

### Correcciones de seguridad

Afectan, en todas las versiones anteriores, a los módulos `redis`, `web`
(y `servidor_http_*`), `mysql`, `red` (y `http_solicitud`) y a la
verificación RSA-PSS de `blindaje`. Los detalles están en los avisos de
seguridad del repositorio. **Si usas alguno, actualiza.**

*Security fixes, for all earlier versions, in the `redis`, `web`, `mysql`
and `red` modules and in RSA-PSS verification in `blindaje`. Details are in
the repository's security advisories. **If you use any of them, update.***

- **`redis`:** lector del protocolo por estado. Un valor de N bytes son
  exactamente N bytes (aunque traiga saltos de línea), se lee del socket
  hasta completar cada respuesta y una respuesta mal formada es un error que
  cierra la conexión. Nueva: `redis_parsear`.
- **`web`:** plazo para la solicitud completa: 30 s más lo que tarda el
  cuerpo anunciado a 64 KiB/s; al vencer, 408. Se cambia con los dos
  argumentos nuevos de `servidor_http_limites`.
- **`mysql`:** las consultas con parámetros van como sentencias preparadas
  del protocolo (`COM_STMT_PREPARE`): los valores viajan aparte del SQL.
  `mysql_literal` y `mysql_sql` duplican las comillas y respetan el modo
  `NO_BACKSLASH_ESCAPES` del servidor.
- **RSA-PSS:** se rechaza la firma si los bits de más arriba de `maskedDB`
  no son cero (RFC 8017 §9.1.2).
- **`red`:** el cliente HTTP tiene límites (cabeceras: 64 KiB; cuerpo:
  256 MiB) y plazo total opcional, y lee `Content-Length` y `chunked` de
  forma estricta. Todo lo que no cumple es un error capturable.

### ⚠️ Qué puede cambiar en tu programa

| Si tu programa… | Ahora |
|---|---|
| usa en `regex` algo no soportado (`\b`, `\1`, `(?=..)`, `(?i)`, `\x41`, `\p{L}`, `a*+`…) | error al compilar el patrón, con el motivo. Antes no coincidía con nada, en silencio |
| descarga con `http_solicitud`, `get` o `post` más de 256 MiB | error. Sube el tope: `{"max_cuerpo": bytes}` |
| recibe de un servidor una respuesta cortada, o con `Content-Length` inválido | error capturable. Antes devolvía lo que hubiera llegado |
| recibe por `web` cuerpos a menos de 64 KiB/s durante más de 30 s | 408. Cambia el plazo: `servidor_http_limites(srv, nulo, nulo, nulo, nulo, ms_total, bytes_por_segundo)` |
| pasa a `mysql_consultar` un número con decimales como parámetro de un `SELECT ?` | vuelve como texto (`"2.5"`); al insertarlo o compararlo con una columna no cambia nada |
| lee con `redis_cmd` una lista con estados o errores adentro (por ejemplo `EXEC`) | el estado llega sin el `+` y el error como `{"error": texto}` |

- **Nuevo:** opciones `"max_cabeceras"`, `"max_cuerpo"` y `"plazo_ms"` en
  `http_solicitud`; `net_recibir_limite` y `tls_recibir_limite`.

### `regex`

- **Lo que no se soporta es un error**, con el motivo y la posición:
  referencias (`\1`), límite de palabra (`\b`), miradas, banderas, grupos
  con nombre, escapes numéricos y Unicode, clases POSIX, cuantificadores
  posesivos, dos cuantificadores seguidos, un cuantificador sin nada que
  repetir, rangos y cuantificadores al revés.
- **Vueltas vacías:** dentro de una repetición, una vuelta que no consume
  nada se descarta en vez de cortar la búsqueda: `(a*|b)*` sobre `baaac`
  encuentra `baaa` (antes, nada en la primera posición). Con 27 patrones de
  este tipo sobre 9 textos da lo mismo que JavaScript; la excepción conocida
  es `(a*?)*`, que encuentra `a` donde JavaScript encuentra `aa`.
- Nuevos: `{,n}`, `\f`, `\v` y `\0`.

### PostgreSQL, MySQL y Redis: largos en bytes

Revisado: los largos que viajan en los tres protocolos ya se contaban en
bytes (dentro de la biblioteca estándar `longitud` cuenta bytes). No había
falla; queda una prueba para que no cambie
(`tests/bibliotecas/prueba_largos_protocolo.cfv`).

### Pruebas

- Redis (`prueba_redis.cfv`, y un Redis real en el CI), MySQL 8.4 y
  MariaDB 11 con sentencias preparadas (`tests/sql/mysql_preparadas.cfv`),
  el cliente HTTP contra un servidor hostil con 23 respuestas
  (`tests/red/cliente_limites.py`), el cuerpo que gotea
  (`tests/seguridad/ataques.py`), RSA-PSS (`prueba_pss.cfv`, más los 108
  vectores de Wycheproof) y 283 casos de `regex` (`prueba_regex.cfv`).

## 6.28.2 — 2026-12-20

<!-- web
fix | Corrección de seguridad en curvas elípticas y RSA | Corrección de seguridad para los programas que firman con ECDSA o acuerdan claves con P-256, P-384 o secp256k1 (`blindaje`, `certifica`, `curva`, `cadena`) y para la firma DKIM con RSA. Los programas siguen funcionando igual. Si los usas, actualiza. | Security fix in elliptic curves and RSA | Security fix for programs that sign with ECDSA or agree on keys with P-256, P-384 or secp256k1 (`blindaje`, `certifica`, `curva`, `cadena`) and for DKIM signing with RSA. Programs keep working the same. If you use them, update.
fix | crypto_descifrar solo acepta cf2: | Corrección de seguridad: crypto_descifrar ya no descifra el formato anterior (AES-CBC sin autenticar). Para migrar datos guardados: crypto_descifrar_heredado y volver a cifrar con crypto_cifrar. | crypto_descifrar only accepts cf2: | Security fix: crypto_descifrar no longer decrypts the old format (unauthenticated AES-CBC). To migrate stored data: crypto_descifrar_heredado, then encrypt again with crypto_cifrar.
change | aes_cifrar y aes_descifrar, obsoletas | El compilador avisa al usarlas y se quitan en la 7.0. El reemplazo, con los mismos argumentos, es aes_cifrar_autenticado. | aes_cifrar and aes_descifrar are deprecated | The compiler warns when they are used and they are removed in 7.0. The replacement, with the same arguments, is aes_cifrar_autenticado.
-->

### Corrección de seguridad (curvas elípticas y RSA)

Afecta, en todas las versiones anteriores, a los programas que usan una
clave privada de P-256, P-384 o secp256k1 (firmar con ECDSA o Schnorr,
ECDH, derivar claves): el TLS de `blindaje` y `directo`, `certifica` y
`acme`, `curva`, `secp256k1`, `cadena`, `evm` y `semilla`; y a la firma DKIM
con RSA de `correo`. Los detalles están en el aviso de seguridad del
repositorio. **Si usas alguno, actualiza.** Ed25519 y X25519 no están
afectados.

*Security fix, for all earlier versions, for programs that use a P-256,
P-384 or secp256k1 private key (ECDSA or Schnorr signing, ECDH, key
derivation) — the TLS in `blindaje` and `directo`, `certifica` and `acme`,
`curva`, `secp256k1`, `cadena`, `evm` and `semilla` — and for RSA DKIM
signing in `correo`. Details are in the repository's security advisory.
**If you use any of them, update.** Ed25519 and X25519 are not affected.*

- **Los programas no cambian.** Las claves, los secretos compartidos y las
  firmas de secp256k1 y Schnorr salen idénticos. Las firmas ECDSA de
  P-256 y P-384 ahora son deterministas (RFC 6979): la misma clave y el
  mismo mensaje dan siempre la misma firma, igual de válida.
- **Es más rápido, medido** (Linux x86-64, el mejor de varias corridas):
  k·P en P-256, de 56,3 a 3,3 ms; en P-384, de 163,4 a 8,5 ms; firmar con
  ECDSA P-256, de 55,4 a 3,4 ms, y verificar, de 98,7 a 6,4 ms; RSA-2048
  con la clave privada, de 444 a 38 ms.
- **Funciones nuevas del runtime**, que usan esos módulos por dentro:
  `ec_multiplicar`, `ecdsa_firmar`, `ecdsa_verificar`, `ec_escalar_muladd`,
  `ec_escalar_inverso` y `rsa_potencia_segura`. Guía:
  `docs/guias/criptografia.md` (ES/EN).
- **Verificaciones más estrictas**, encontradas con los vectores de
  Wycheproof: una firma ECDSA en DER mal codificada se rechaza (`blindaje`);
  `federa_rsa_verificar` rechaza una firma que no es menor que el módulo y
  acepta el módulo con ceros a la izquierda; `hkdf_sha256` y `hkdf_sha512`
  dan error si se piden más de 255 bloques.

### ⚠️ Corrección de seguridad: `crypto_descifrar` solo acepta `cf2:`

**Es el único cambio de esta versión que puede detener un programa.**
`crypto_descifrar` descifraba dos formatos: el actual (`cf2:…`, autenticado)
y el anterior (`iv:datos`, AES-CBC sin autenticar). Ahora solo el actual; con
el anterior da un error que dice cómo migrar. Los detalles están en el aviso
de seguridad del repositorio. Lo permite `docs/COMPATIBILIDAD.md` por ser
una corrección de seguridad.

*This is the only change in this version that can stop a program.
`crypto_descifrar` now only decrypts the current format (`cf2:…`); the old
one (`iv:datos`, unauthenticated AES-CBC) gives an error that says how to
migrate.*

| Tenías | Haz ahora |
|---|---|
| Datos cifrados con `crypto_cifrar` (empiezan con `cf2:`) | Nada: `crypto_descifrar` los descifra igual |
| Datos guardados en el formato anterior (`iv:datos`) | Una vez: `sea claro = crypto_descifrar_heredado(clave, viejo)` y `guardar(crypto_cifrar(clave, claro))` |
| Un programa que recibe los dos formatos | `si (texto_empieza_con(c, "cf2:")) { crypto_descifrar(clave, c) } sino { crypto_descifrar_heredado(clave, c) }`, solo mientras migras y solo con datos tuyos |

- `crypto_descifrar_heredado` nace obsoleta: el compilador avisa al usarla
  y se quita en la 7.0. No la uses con datos que llegan de fuera: lo
  alterado no se detecta.

### `aes_cifrar` y `aes_descifrar`, obsoletas

Cifran con AES-CBC sin autenticar: si alguien altera lo cifrado, no se
nota. El formato no cambia y lo ya cifrado se descifra igual.

| Escribías | Escribe ahora |
|---|---|
| `aes_cifrar(clave, texto)` | `aes_cifrar_autenticado(clave, texto)` |
| `aes_descifrar(clave, cifrado)` | `aes_descifrar_autenticado(clave, cifrado)` |

- El compilador avisa al usarlas, con archivo y línea, en `cforge build` y
  `cforge check`. `CFORGE_AVISOS_OBSOLETAS=0` apaga el aviso. Se quitan en
  la 7.0 (`docs/COMPATIBILIDAD.md`).
- `aes_cifrar_autenticado` y `aes_descifrar_autenticado` (AES-256-GCM) son
  nuevas. Con una clave de 16 o 32 bytes y tu propio nonce, `aes_gcm_cifrar`.
- `aes_descifrar` comprueba el relleno en tiempo constante y da un solo
  error para todo lo que no descifra.

### HMAC-SHA256 y SHA-256 (gravedad baja)

- `hmac_sha256`, `hmac_sha256_bytes` y `sha256_bytes` calculan en bytes, sin
  pasar por hexadecimal, y el estado de SHA-256 ya no pasa por el
  recolector. De ahí cuelgan HKDF, PBKDF2, el TLS 1.3 de `blindaje`, JWT
  HS256 (`auth`, `federa`) y SCRAM (`postgres`), que no cambian de
  resultado. HMAC-SHA256 es además un 27 % más rápido (22 → 16 µs).
- Pasar a hexadecimal y de vuelta (`hex_de_bytes`, `bytes_de_hex`) ya no
  tiene ramas que dependan del contenido.
- Nuevas: `sha384_bytes` y `hmac_sha384_bytes`.

### Instalador

- `install.sh` e `install.ps1` ya no se detienen si Sigstore no responde
  (sin red, límite de la API, caída del servicio) cuando hay `gh` instalado:
  el SHA-256 y la firma RSA ya están verificados, así que avisan y siguen.
  Siguen deteniéndose si Sigstore responde que el archivo no corresponde.

### Pruebas

- **5 740 vectores de Wycheproof** en el gate (`tests/wycheproof`): ECDSA
  (los 988 de P-256 y P-384 en DER incluidos), ECDH, X25519, Ed25519,
  AES-GCM, ChaCha20-Poly1305, RSA, HMAC, HKDF y PBKDF2.
- `tests/cfv/33_curvas_tiempo_constante.cfv`, en las 6 plataformas: los
  vectores de la RFC 6979 y 58 comparaciones con OpenSSL.
- `make dudect` mide también las curvas, RSA, X25519, Ed25519, HMAC-SHA256
  y el relleno de AES-CBC. Hay evidencia de fuga desde |t| = 4,5. Curvas y
  RSA, con 2 000 muestras: de 0,09 a 1,5 (en la 6.28.1, P-256 daba 378).
  HMAC-SHA256, con 60 000: de 0,06 a 1,2 (antes, 125). El relleno de
  AES-CBC no se distinguía ni antes (1,0 y 2,2) ni ahora (0,4 y 2,1): el
  cambio ahí es por construcción, no medido.
- `SECURITY.md`: tabla de la criptografía y versiones con soporte (6.28.x y
  6.27.x).

## 6.28.1 — 2026-12-20

<!-- web
fix | Corrección de seguridad en AES | Corrección de seguridad para los programas que cifran con AES (AES-GCM, `aes_cifrar` y el TLS de `blindaje`). Los programas siguen funcionando igual y los datos cifrados no cambian. Si usas AES, actualiza. | Security fix in AES | Security fix for programs that encrypt with AES (AES-GCM, `aes_cifrar` and the TLS in `blindaje`). Programs keep working the same and encrypted data does not change. If you use AES, update.
-->

### Corrección de seguridad (AES)

Afecta a los programas que cifran o descifran con AES: `aes_gcm_cifrar`,
`aes_gcm_descifrar`, `aes_bloque`, `aes_cifrar`, `aes_descifrar` y el TLS de
`blindaje` con las suites AES-GCM, en todas las versiones anteriores. Los
detalles están en el aviso de seguridad del repositorio. **Si usas AES,
actualiza.** ChaCha20-Poly1305 no está afectado.

*Security fix for programs that encrypt or decrypt with AES (AES-GCM,
`aes_bloque`, `aes_cifrar`/`aes_descifrar` and the TLS in `blindaje` with the
AES-GCM suites), in all earlier versions. Details are in the repository's
security advisory. **If you use AES, update.** ChaCha20-Poly1305 is not
affected.*

- **Los programas no cambian** y lo cifrado es idéntico byte por byte: lo
  que cifró una versión anterior se descifra igual, y al revés.
- **Qué se pierde, medido** (Linux x86-64, 2 núcleos, el mejor de 9):
  AES-256-GCM sobre 64 KiB pasa de 4 539 a 3 147 KiB/s (un 31 % más lento),
  y un bloque suelto, de 2,8 a 10,2 µs. Como referencia,
  ChaCha20-Poly1305 hace 6 219 KiB/s en la misma máquina.
- **Todavía no usa las instrucciones de AES del procesador** (AES-NI en
  x86-64, las extensiones de criptografía de ARMv8): el compilador no tiene
  aún cómo emitirlas. Con ellas el AES volverá a ser más rápido que antes;
  está en la hoja de ruta.
- **Pruebas nuevas:** `tests/cfv/32_aes_vectores.cfv`, 164 vectores (los
  casos de la especificación de GCM con nonce de 96 bits para AES-128 y
  AES-256, 96 vectores de AES-GCM y 40 bloques comparados con OpenSSL, y
  AES-CBC de ida y vuelta), que corren en las 6 plataformas, y
  `make dudect`, una medición estadística del tiempo de cifrado.

## 6.28.0 — 2026-12-20

<!-- web
change | cforge migrar --revisar | Dice qué cambiar en tu programa para la 7.0 (propiedad y préstamos): qué se arregla solo y qué hay que ver a mano. No toca archivos. | cforge migrate --check | Tells what to change in your program for 7.0 (ownership and borrowing): what is fixed automatically and what needs a look. It touches no file.
change | La stdlib entra al modelo de propiedad | 386 de 486 módulos pasan el revisor de préstamos, con el núcleo completo. Faltan 100. | The stdlib joins the ownership model | 386 of 486 modules pass the borrow checker, including the whole core. 100 to go.
change | Si ya usabas --propiedad | Vas a ver errores nuevos: el revisor ve más. cforge migrar --revisar te dice cómo arreglarlos. | If you already used --propiedad | You will see new errors: the checker sees more. cforge migrate --check tells you how to fix them.
change | Avisos de la 7.0 | cforge build y cforge check avisan si tu programa va a necesitar cambios el 16 de junio de 2027. | 7.0 warnings | cforge build and cforge check warn if your program will need changes on June 16, 2027.
-->

**Bloque 2 del plan: el núcleo de la biblioteca estándar pasa al modelo de
propiedad, `cforge migrar --revisar`, tipos deducidos, avisos de la 7.0 y
guía de migración. Sigue siendo una vista previa opcional: sin
`--propiedad`, el lenguaje no cambia.**

*Block 2 of the plan: the standard library core moves to the ownership
model, `cforge migrate --check`, inferred types, 7.0 warnings and a
migration guide. Still an opt-in preview: without `--propiedad` the
language is unchanged.*

> ⚠️ **Si ya usabas `--propiedad` (6.27), vas a ver errores nuevos.** El
> revisor de la 6.28 ve más cosas; tu programa no se rompió. Sin
> `--propiedad` no cambia nada.
>
> | Error nuevo | Por qué | Arreglo |
> |---|---|---|
> | E0037 al llamar a la stdlib | Las funciones de la stdlib que modifican lo que reciben ahora lo dicen en su firma | `&mut` en la llamada: `cola_encolar(&mut c, 7)` |
> | E0037 en `p["lista"].agregar(x)` | Modificar por dentro cuenta como modificar el parámetro `p` | `&mut` en el parámetro y en las llamadas |
> | E0026 después de `sea b = a` | Lo que devuelve una función ya se sigue: una lista o un mapa nuevo se mueve | Usa al nuevo dueño, presta con `&a` o `copiar(a)` |
> | E0026 sobre un número o un texto | El revisor no pudo deducir su tipo y lo trata como un dueño | Declara el tipo: `sea n: numero = f()` |
>
> **Cómo arreglarlos:** corre `cforge migrar --revisar` en tu proyecto (no
> toca ningún archivo). Te dice qué cambios son automáticos, con archivo,
> línea y columna (`--detalle`), y cuáles hay que ver a mano. La 6.29 los
> escribirá por ti. Si necesitas tiempo, `--tolerante` deja de seguir los
> valores de tipo desconocido, como en la 6.27. Guía:
> [`docs/guias/migrar-a-7.md`](docs/guias/migrar-a-7.md).
>
> ⚠️ *If you already used `--propiedad` (6.27), you will see new errors. The
> 6.28 checker sees more; your program did not break, and without
> `--propiedad` nothing changes. E0037 on stdlib calls and on
> `p["lista"].agregar(x)`: add `&mut` to the parameter and the call. E0026
> after `sea b = a`: function results are now tracked, so use the new
> owner, lend with `&a` or `copiar(a)`. E0026 on a number or a string:
> declare its type (`sea n: numero = f()`). **How to fix them:** run
> `cforge migrate --check` in your project (it touches no file); it lists
> the automatic changes with file, line and column (`--details`) and the
> ones that need a look. 6.29 will write them for you. `--tolerante` stops
> tracking unknown-typed values, as in 6.27. Guide:
> [`docs/guias/migrar-a-7.en.md`](docs/guias/migrar-a-7.en.md).*

**Lo que cambia en la 7.0 (16 de junio de 2027):** la propiedad será
obligatoria y ya no habrá recolector. Desde esta versión el compilador lo
avisa, y la guía [`docs/guias/migrar-a-7.md`](docs/guias/migrar-a-7.md)
dice qué hacer. / *What changes in 7.0 (June 16, 2027): ownership becomes
mandatory and the garbage collector goes away. From this release the
compiler warns about it, and
[`docs/guias/migrar-a-7.en.md`](docs/guias/migrar-a-7.en.md) says what to
do.*

**Números medidos** (se repiten con
`python3 herramientas/propiedad/portar_stdlib.py` y `make propiedad-check`):

| | 6.27.0 | 6.28.0 |
|---|---:|---:|
| Módulos de la stdlib que pasan el revisor | no se revisaba | **386 de 486** (el núcleo, 44, completo) |
| Errores que quedan en la stdlib | — | 465 en 100 módulos |
| Marcas `&mut` en la stdlib (definiciones y llamadas) | 0 | 10.004 |
| Valores cuyo tipo no se puede deducir, en la stdlib | 9.006 (no se seguían) | 1.851 (−79 %; se tratan como dueños) |
| Lo mismo en `ejemplos/` | 65 | 19 |
| Compilar, contra la 6.24.2 (peor caso, instrucciones) | 70 % | 73 % (70 % con `CFORGE_AVISOS_7=0`) |

**Lo que todavía no hace** (lista completa en `docs/PROPIEDAD.md` §15):

- **Sigue usando el recolector:** las pausas se van con la 7.0. El
  recolector sale del runtime cuando toda la stdlib pase el revisor.
- **Faltan 100 módulos de la stdlib** (465 errores, casi todos de usar una
  variable después de moverla) y el rediseño de `nodos`, `ensayo`,
  `analitica` y `cosecha`. Van en la 6.29.
- **`cforge migrar` todavía no escribe los cambios** (6.29): `--revisar`
  los lista con archivo, línea y columna.
- El revisor supone que `l[i]` y `o.campo` dan un escalar salvo que sepa
  lo contrario, y no mira lo que un método le hace a `esto`.

*What it doesn't do yet (full list in `docs/PROPIEDAD.en.md` §15): it still
uses the garbage collector (pauses go away with 7.0); 100 stdlib modules
remain (465 errors, nearly all use-after-move) plus the redesign of
`nodos`, `ensayo`, `analitica` and `cosecha` (6.29); `cforge migrate` does
not write the changes yet (6.29); and the checker assumes `l[i]` and
`o.campo` are scalars unless it knows otherwise.*

- **`cforge migrar --revisar [archivo|carpeta]`** (`migrate --check`), con
  `--detalle` y `--json`. Corre el revisor juntando todos los errores,
  prueba los arreglos por vueltas en una copia temporal y separa lo
  automático (`&mut`, `mover`, `copiar`) de lo que hay que ver a mano. No
  toca archivos. Sale con 0, 1 o 2.
- **`cforge check --propiedad --todos`:** todos los errores de propiedad,
  uno por línea, cada uno con su arreglo (archivo, línea, columna y texto
  a insertar). Con `--informe ruta` van a un archivo.
- **La stdlib con `&mut`:** las funciones que modifican lo que reciben lo
  dicen en su firma, y con `--propiedad` la llamada también:
  `cola_encolar(&mut c, 7)`. Sin `--propiedad` las llamadas siguen igual.
- **Tipos deducidos (el pendiente obligatorio de la 6.27):** el revisor
  mira los `retornar` de cada función (también en la stdlib), conoce lo
  que devuelven 372 funciones del runtime y las de C (`extern`), y usa los
  tipos declarados, los valores por defecto (`x ?? 0`), `si(c, a, b)` y
  cómo se usa cada variable (en cuentas, comparaciones o como índice).
- **Lo que no se puede deducir se trata como un dueño** (`PROPIEDAD.md`
  §9): se mueve al asignarlo; si es un número o un texto, se declara su
  tipo (`sea n: numero = f()`). `--tolerante` (`--lenient`, o
  `CFORGE_PROPIEDAD_ESTRICTO=0`) lo deja sin seguir, como en la 6.27.
- **Claves distintas no chocan:** recorrer `g["orden"]` y modificar
  `g["ady"]` en el mismo bucle ya no da E0036.
- **Modificar por dentro** (`p["lista"].agregar(x)`) cuenta como modificar
  `p`: antes no se veía.
- **Aviso de la 7.0** en `cforge build` y `cforge check`: una línea por
  stderr con cuántos cambios necesita el programa. No sale si ya pasa el
  revisor ni con `CFORGE_AVISOS_7=0`.
- **Corrección:** el mensaje de E0036 en inglés perdía una comilla
  («usevista»).
- **Dentro de la stdlib,** `&mut` se acepta sin `--propiedad` (no genera
  código). En un programa sigue siendo un error sin la bandera.
- Guía nueva: `docs/guias/migrar-a-7.md` (y `.en.md`). Estado real de la
  stdlib: `docs/PROPIEDAD-STDLIB.md`.

## 6.27.0 — 2026-12-18

<!-- web
change | Propiedad y préstamos, vista previa | Con --propiedad, el compilador revisa dueños y préstamos como Rust. Es opcional y todavía usa el recolector. | Ownership and borrowing preview | With --propiedad, the compiler checks owners and borrows like Rust. Opt-in, and it still uses the garbage collector.
change | Vistas e iteradores sin copiar | x[a..b], lineas, partes y ConstructorTexto: 2,5× más rápido que copiando (todavía 2,5× de Rust). | Zero-copy views and iterators | x[a..b], lineas, partes and ConstructorTexto: 2.5× faster than copying (still 2.5× Rust).
-->

**Vista previa de la propiedad y los préstamos (`--propiedad`): revisor de
préstamos, vistas e iteradores sin copiar y `ConstructorTexto`. Opcional:
sin la bandera, el lenguaje sigue igual.**

*Ownership and borrowing preview (`--propiedad`): borrow checker, zero-copy
views and iterators, and `ConstructorTexto`. Opt-in: without the flag the
language is unchanged.*

**Lo que la vista previa todavía no hace** (lista completa en
`docs/PROPIEDAD.md` §15):

- **Todavía usa el recolector de basura, así que sigue habiendo pausas.**
  Las pausas se van cuando termine el bloque 2 (la stdlib portada al modelo
  nuevo); la 7.0, el 16 de junio de 2027, sale sin recolector.
- **Los valores de tipo desconocido no se siguen** (el resultado de una
  función cualquiera no se marca como movido). Es obligatorio antes de la
  7.0 y se resuelve en el bloque 2.
- No revisa `mut funcion`, ni la stdlib, ni exige `mover` al guardar un
  parámetro en un campo. Faltan el arreglo automático en el editor, las
  vistas de `bytes` y `mapear`/`filtrar` perezosos.

*What the preview does not do yet (full list in `docs/PROPIEDAD.en.md`
§15): it still uses the garbage collector, so there are still pauses; they
go away when block 2 (the stdlib on the new model) is done, and 7.0 (June
16, 2027) ships without a collector. Values of unknown type are not tracked
(mandatory before 7.0). `mut funcion` and the stdlib are not checked, and
editor quick fixes, `bytes` views and lazy `mapear`/`filtrar` are missing.*

**Números medidos** (mediana de 3 tandas de la mediana de 10; se repiten con
`benchmarks/comparativa/medir.sh` y `benchmarks/vistas/medir.sh`):

| Prueba | 6.26.2 | 6.27.0 | Rust | Contra Rust |
|---|---:|---:|---:|---:|
| «Textos» | 52 ms | 47 ms | 46 ms | 1,0× |
| «Textos» en español | 84 ms | 80 ms | 50 ms | 1,6× |
| «Vistas» | 237 ms (copiando) | 95 ms | 38 ms | 2,5× |
| «Vistas» en español | 242 ms (copiando) | 107 ms | 28 ms | 3,8× |

La meta de «Vistas» (1,2× de Rust) **no se cumple** y pasa al bloque 4
(optimizador). / *The "Vistas" target (1.2× Rust) is **not met** and moves
to block 4 (optimizer): views are 2.5× Rust (3.8× with Spanish text) and
"Textos" in Spanish is 1.6×.*

- **Vista previa de la propiedad y los préstamos (`--propiedad`, o
  `memoria = "propiedad"` en `cforge.toml`).** Opcional: sin la bandera, el
  lenguaje sigue igual. Diseño, límites y mediciones en
  `docs/PROPIEDAD.md` (§15).
  - **Revisor de préstamos:** uso después de mover (E0026), prestado y
    modificado a la vez (E0036), parámetros prestados para leer (E0037),
    préstamos que duran más que su dueño (E0038, E0039), lo que no cruza de
    hilo (E0040), mover dentro de un bucle (E0041) y elementos que no son
    escalares (E0043). Cada uno con mensaje y arreglo en español e inglés
    y su página en `cforge explicar`.
  - **Sintaxis nueva:** `&x`, `&mut x`, `mover x`, `mover funcion`,
    `mut funcion` y las vistas `x[a..b]`, `x[a..]` y `x[..b]`.
  - **Vistas e iteradores sin copiar:** `lineas`, `partes`, `caracteres`,
    `ventanas`, `trozos`, `siguiente` y `juntar`. Las vistas de texto
    cuentan caracteres y guardan su posición en bytes.
  - **`ConstructorTexto` / `TextBuilder`**, `compartido`, `celda`, `debil` y
    `ambito`.
  - **Sin `--propiedad`:** `x[a..b]` de una lista y `ventanas`/`trozos`
    copian, y `&mut` es un error.
  - **Lo que falta:** la memoria la sigue liberando el recolector, y los
    valores de tipo desconocido no se siguen (lista completa en §15).
  - **Pruebas:** 33 casos que compilan, 25 que fallan y 2 sin la bandera
    (`make propiedad-check`, en el gate).
- CI: la prueba de instalar encima en Windows (`tests/instalar/actualizar.ps1`)
  saca la última versión de la redirección de `github.com/…/releases/latest`,
  como la de Linux y macOS, y no de la API de GitHub: sin autenticar, la API
  limita las consultas por IP y en el release de la 6.26.2 un runner
  compartido ya las había gastado.

## 6.26.2 — 2026-12-17

<!-- web
change | Compilar es ~40 % más rápido | Compilar ejecuta un 39 % menos de instrucciones que la 6.24.2, y el gate falla si vuelve a ser más lento. | Compiling is ~40% faster | Compiling runs 39% fewer instructions than 6.24.2, and the gate fails if it ever gets slower again.
change | cforge asm completo en ARM64 | cforge asm desensambla todo el código ARM64 que genera el compilador, NEON incluido. | Complete cforge asm on ARM64 | cforge asm disassembles all the ARM64 code the compiler generates, NEON included.
change | Anuncio de la 7.0 | Ownership y préstamos obligatorios, sin recolector de basura, no antes del 16 de junio de 2027. | 7.0 announced | Mandatory ownership and borrowing, no garbage collector, not before June 16, 2027.
-->

**Compilar es ~40 % más rápido, `cforge asm` desensambla todo el ARM64 y se
anuncia la 7.0.**

*Compiling is ~40% faster, `cforge asm` disassembles all ARM64 code, and 7.0
is announced.*

- **Compilar es ~40 % más rápido que en la 6.24.2** (la 6.26.1 era un 21 %
  más lenta: el runtime creció un 18 %). Contado en instrucciones con
  valgrind al compilar `ejemplos/01_hola.cfv --release`: 6.24.2 2 729
  millones, 6.26.1 3 291 millones, ahora 1 670 millones. Tres arreglos en
  el compilador, sin cambiar lo que genera (216 binarios de ejemplos,
  pruebas y benchmarks idénticos byte por byte): las palabras clave en
  inglés se buscan con un filtro en vez de recorrer la tabla con cada
  identificador, las funciones se buscan por nombre con una tabla hash en
  vez de una lista, y una variable global se busca solo en el código del
  programa, no en el runtime entero. / *Compiling is ~40% faster than
  6.24.2 (6.26.1 was 21% slower), with byte-identical output: an English
  keyword filter, a hash table for function lookup, and globals searched only
  in the program, not the whole runtime.*
- **`cforge asm` desensambla todo el código ARM64 que genera el compilador.**
  Faltaban 56 instrucciones NEON (25 formas: `fadd`/`fsub`/`fmul`/`fdiv`/
  `fmax`/`fmin`/`fsqrt` vectoriales, `faddp`, `dup`, `mov` y `movi`
  vectoriales y `fmaxnm` escalar), que salían como `.word`. La stdlib
  `desarma` ahora conoce esa familia (tres y dos registros de punto
  flotante, pares escalares, `dup`/`ins`/`umov`, `movi`/`mvni`,
  `and`/`orr`/`eor`/`bic`), comprobada contra `llvm-mc` en 76
  instrucciones. Sobre las 67 489 palabras distintas del código ARM64 de
  ejemplos, pruebas y benchmarks, solo cambian esas 25 formas; lo que queda
  sin decodificar son datos y relleno. / *`cforge asm` now disassembles
  the 56 NEON instructions it used to show as `.word`, checked against
  `llvm-mc`.*
- **Instalar encima de la versión anterior, también en RISC-V 64.** El CI
  y la verificación de cada release instalan la versión publicada con
  `install.sh` y después la nueva encima, como ya se hacía en x64, ARM64 y
  macOS. GitHub no tiene máquinas RISC-V: corre en x86-64 con
  qemu registrado en binfmt, que ejecuta los binarios RISC-V, y la prueba
  comprueba que lo instalado sea un ELF de RISC-V. / *Installing over the
  previous version is now also tested on RISC-V 64 (with qemu on x86-64).*
- **Prueba nueva en el gate:** `make tiempo-compilacion-check` falla si
  compilar ejecuta más instrucciones que la 6.24.2 en los mismos archivos
  (`tests/tiempo_compilacion`). Se cuentan instrucciones y no milisegundos
  porque no dependen de la carga de la máquina. El CI de Linux instala
  valgrind. / *New gate check: compiling may not execute more instructions
  than 6.24.2 on the same files.*
- **Anuncio de la 7.0:** ownership y préstamos obligatorios, como Rust, y
  sin recolector de basura, con `cforge migrar` para el código de la 6.x.
  Según `docs/COMPATIBILIDAD.md`, no sale antes del 16 de junio de 2027, la
  6.28 y la 6.29 avisan de todo lo que cambia y la 6.29 recibe arreglos de
  seguridad durante 12 meses. El orden de todo el trabajo está en
  `docs/HOJA-DE-RUTA.md`. / *7.0 announced: mandatory ownership and
  borrowing like Rust, no garbage collector, `cforge migrar` for 6.x code;
  not before June 16, 2027, and 6.29 gets 12 months of security fixes.*
- **Crítica externa verificada** en `docs/EXIGENCIAS.md`: de 31
  afirmaciones, 3 son falsas o ya están resueltas (licencia, errores con
  `Ok`/`Error` y `?`, carreras de datos detectadas al compilar), 12 son
  ciertas a medias y 16 son ciertas. El plan para eliminarlas está en
  `docs/HOJA-DE-RUTA.md` / `docs/HOJA-DE-RUTA.en.md`.
- **Rendimiento en c-forge.org medido de nuevo con la 6.26.1**, con la
  mediana de 10 corridas, C y C++ con gcc y con clang (se muestra el más
  rápido) y Rust. El «73 ms» de primos + fib(30) ahora es 15 ms con el
  código dentro de funciones, igual que C con clang y que Rust (C con gcc
  23 ms: gcc no usa la división de 32 bits). Suelto en el nivel superior son
  37 ms: las variables globales todavía no se optimizan, y la web lo dice.
  La tabla de Comparar se rehízo con programas que están en el repositorio
  (`benchmarks/nativo_vs`, `benchmarks/comparativa`, `benchmarks/primos_fib`
  nuevo); quedan a la vista fib (C++ 11 % más rápido), árboles y textos
  (Rust 15–25 % más rápido), cierres (1,6×) y objetos (2,8×). / *The
  performance table on c-forge.org was re-measured (median of 10, gcc and
  clang, Rust) with programs in the repository, losses included.*
- `benchmarks/nativo_vs/medir.sh`: también compila con clang/clang++ y usa
  la mediana de 10 corridas; el C y el C++ llevan barreras para que el
  compilador no saque el cálculo de la zona medida (clang medía 0 ms).
- `cforge explicar`: los ejemplos de E0027, E0028 y E0029 usaban
  `lanzar { }`, que no existe (es `tarea(funcion() { … })`), y varios
  ejemplos no eran programas completos. Ahora la prueba compila los 32
  ejemplos: cada uno que «falla» da su código y su arreglo compila.
- CI: las pruebas que levantan un servidor local esperan a que responda,
  en vez de una espera fija de 2–3 s (fallaba a veces en macOS ARM64 y en
  Windows ARM64).

## 6.26.1 — 2026-12-16

<!-- web
change | C-Forge ahora es open source | C-Forge ahora es open source (Apache 2.0). El nombre C-Forge™ y el logo CFv siguen siendo de Vemoris Group S.A. | C-Forge is now open source | C-Forge is now open source (Apache 2.0). The C-Forge™ name and the CFv logo still belong to Vemoris Group S.A.
-->

**C-Forge ahora es open source (Apache 2.0). El nombre C-Forge™ y el logo
CFv siguen siendo de Vemoris Group S.A.**

*C-Forge is now open source (Apache 2.0). The C-Forge™ name and the CFv
logo still belong to Vemoris Group S.A.*

- Licencia `Apache-2.0 WITH Swift-exception`: los programas compilados con
  C-Forge llevan dentro el runtime y la biblioteca estándar, y no tienen que
  incluir ningún aviso de C-Forge ([`LICENSE`](https://github.com/VemorisSoftware/cforge/blob/main/LICENSE), [`NOTICE`](https://github.com/VemorisSoftware/cforge/blob/main/NOTICE)).
  / *`Apache-2.0 WITH Swift-exception` license: programs compiled with C-Forge
  carry the runtime and standard library inside, and don't have to include
  any C-Forge notice.*
- Uso del nombre y del logo: [`MARCA.md`](https://github.com/VemorisSoftware/cforge/blob/main/MARCA.md) / [`TRADEMARKS.md`](https://github.com/VemorisSoftware/cforge/blob/main/TRADEMARKS.md).
  «Hecho con C-Forge» se permite; un fork necesita otro nombre. / *"Made
  with C-Forge" is allowed; a fork needs a different name.*
- Contribuir requiere aceptar el [CLA](https://github.com/VemorisSoftware/cforge/blob/main/CLA.md). / *Contributing requires
  accepting the [CLA](https://github.com/VemorisSoftware/cforge/blob/main/CLA.md).*
- La extensión de VS Code pasa a la misma licencia; el `.deb` trae
  `/usr/share/doc/cforge/copyright`; winget y Homebrew declaran la licencia.
  / *The VS Code extension moves to the same license; the `.deb` ships
  `/usr/share/doc/cforge/copyright`; winget and Homebrew declare the license.*
- Sin cambios en el lenguaje, el compilador ni el runtime. / *No changes to
  the language, the compiler or the runtime.*

## 6.26.0 — 2026-12-16

<!-- web
new | cforge se actualiza y se desinstala solo | `cforge actualizar` baja la última versión, comprueba la firma de C-Forge y el SHA-256, prueba el binario nuevo y recién entonces lo reemplaza. `cforge desinstalar --si` lo quita del equipo. | cforge updates and uninstalls itself | `cforge update` downloads the latest version, checks the C-Forge signature and the SHA-256, tests the new binary and only then replaces it. `cforge uninstall --yes` removes it from the machine.
new | vigilar y script | `cforge vigilar` recompila y reinicia el programa al guardar. `cforge script` corre un archivo suelto con sus dependencias escritas dentro. | watch and script | `cforge watch` rebuilds and restarts the program on save. `cforge script` runs a single file with its dependencies written inside it.
new | Dependencias bajo control | `desactualizados`, `sin-usar`, `licencias` y `cache`: qué dependencia tiene versión nueva, cuál nadie importa, qué licencia trae cada una y la caché que comparten tus proyectos. | Dependencies under control | `outdated`, `unused`, `licenses` and `cache`: which dependency has a new version, which one nobody imports, each one's license and the cache your projects share.
new | auditar con avisos firmados | `cforge auditar` compara tu `cforge.lock` con la base de avisos de seguridad de C-Forge, firmada con la llave de los releases. | audit with signed advisories | `cforge audit` checks your `cforge.lock` against the C-Forge security advisory database, signed with the release key.
new | Errores con código y explicación | Los errores frecuentes del compilador traen un código estable (E0001–E0035) y `cforge explicar E0001` da la explicación con un ejemplo, en español e inglés. | Errors with a code and an explanation | Common compiler errors carry a stable code (E0001–E0035) and `cforge explain E0001` gives the explanation with an example, in Spanish and English.
new | peso, asm y expandir | Qué ocupa cada función del ejecutable, su código máquina desensamblado (x86-64 y ARM64) y el programa con `comptime` ya evaluado. | bloat, asm and expand | What each function takes up in the executable, its disassembled machine code (x86-64 and ARM64) and the program with `comptime` already evaluated.
fix | Compilar con tareas vuelve a ser rápido | La revisión de punteros de C entre hilos ya no recorre todo el runtime por cada tarea (6,6 s → 0,74 s). | Building with tasks is fast again | The C-pointers-across-threads check no longer walks the whole runtime for every task (6.6 s → 0.74 s).
-->

- **Órdenes nuevas, en español y en inglés** (guía: `docs/guias/ordenes.md`,
  `docs/guias/commands.en.md`):
  - `cforge actualizar` / `update`: baja la última versión (o
    `--version X.Y.Z`), comprueba la firma con la llave de C-Forge que va
    dentro de `cforge` y el SHA-256, prueba el binario nuevo y recién
    entonces reemplaza el binario y la biblioteca. Si algo falla, no cambia
    nada. Si la instalada es más nueva que la última publicada, no la baja
    de versión (eso se pide con `--version X.Y.Z`).
  - `cforge desinstalar` / `uninstall`: muestra lo que borraría y solo borra
    con `--si` / `--yes` (`--todo` / `--all`: también la caché de paquetes).
  - `cforge script`: ejecuta un archivo suelto con sus dependencias
    declaradas en la cabecera (`//! [dependencias]`), con su propio
    `cforge.lock` en la caché. Un `#!` en la primera línea se ignora: un
    `.cfv` se puede ejecutar directo en Linux y macOS.
  - `cforge vigilar` / `watch`: recompila y vuelve a ejecutar al guardar,
    deteniendo el programa que seguía corriendo.
  - `cforge desactualizados` / `outdated`, `sin-usar` / `unused`
    (`--quitar`), `licencias` / `licenses` (`--permitidas`) y `cache`
    (`limpiar`): revisar las dependencias del proyecto y la caché que
    comparten todos los proyectos.
  - `cforge peso` / `bloat`: qué ocupa cada archivo (runtime, stdlib, el
    programa) y las funciones más grandes dentro del código del ejecutable,
    con o sin `--release`.
  - `cforge asm archivo.cfv [función…]`: el código máquina de una función,
    desensamblado (x86-64 en sintaxis Intel y ARM64; RISC-V en palabras),
    con el nombre de la función al lado de cada llamada; respeta `--target`
    y `--release`. Sin las funciones nombradas, muestra las del programa.
  - `cforge auditar` / `audit`: busca las dependencias del `cforge.lock` en
    la base de avisos de seguridad de C-Forge, firmada con la llave de los
    releases (sin firma válida no se usa; la última verificada queda en
    caché para `--sin-red`). Sale con 1 si hay dependencias afectadas;
    `--ignorar ID` / `--ignore ID`. La base vive en `registry/avisos.json`
    y `.github/workflows/avisos.yml` la firma y la publica.
  - Códigos de error estables (E0001–E0035) en los errores más frecuentes del
    compilador: la primera línea no cambia y al final se agrega
    `= más información: cforge explicar E00NN`. `cforge explicar E0001`
    (`explain`) da la explicación con un ejemplo que falla y su arreglo, en
    español e inglés; `--lista` muestra todos.
  - `cforge expandir` / `expand`: el programa como lo ve el compilador, con
    `comptime` ya evaluado, el inglés pasado al dialecto que compila y los
    alias de módulos resueltos (solo el código del programa). Lo expandido
    se compila y corre igual que el original.
  - stdlib `desarma`: `bt`/`bts`/`btr`/`btc`, `mfence`/`lfence`/`sfence`,
    `unpcklpd`, `rep movs`/`rep stos`, `dmb`/`dsb`/`isb`, `rbit`/`clz`/`rev`.
    Desensambla todo el código que genera el compilador para x86-64 y, en
    ARM64, todo salvo 56 instrucciones vectoriales NEON (de 178 133).
- `ejecutar_programa(programa, argumentos)`: ejecuta un programa sin shell y
  devuelve su código de salida, en Linux, macOS y Windows.
- `programa_lanzar`, `programa_estado` y `programa_detener`: lanzar un programa
  sin esperarlo, consultar si terminó y detenerlo, en Linux, macOS y Windows.

### Arreglos

- **macOS Intel: `cforge install` con dependencias de git no terminaba.**
  Listar una carpeta leía mal los nombres (se usaba la estructura de
  inodos de 32 bits). Ahora usa
  `opendir$INODE64`/`readdir$INODE64`, como ya hacía `stat`.

- **Compilar programas con tareas era mucho más lento en la 6.25.0.** La
  revisión de punteros de C entre hilos recorría todo el runtime por cada
  identificador dentro de una tarea. `cforge check tests/cfv/69_hilos_compartidos.cfv`:
  6,6 s en la 6.25.0, 0,74 s ahora (0,28 s en la 6.24.2, que no tenía esta
  revisión). Prueba nueva: 40 tareas se revisan en 2 s; con la 6.25.0 pasaban
  los 15 s.
- Windows: los argumentos de un programa lanzado por C-Forge llevan comillas
  solo cuando hacen falta, con las barras invertidas escapadas según las
  reglas de Windows. Antes iban siempre entre comillas, y `cmd /c exit` no
  reconocía `"exit"`.
- La terminal queda solo con texto: `install.sh`, `install.ps1` y `cforge`
  (sin argumentos, `--help` y `build`) ya no muestran la mascota, dibujos,
  barras animadas ni colores. La salida es la misma en una terminal que en un
  log (`[C-Forge] …`). `CFORGE_SIMPLE` ya no hace falta.

## 6.25.0 — 2026-12-14

<!-- web
new | Hilos en paralelo, sin carreras de datos | Los hilos vuelven a usar todos los núcleos y un dato modificable ya no puede quedar en dos hilos a la vez: a otro hilo solo cruza algo congelado (`congelar`), copiado (canales, capturas de una tarea) o dentro de `protegido`. Lo demás es un error al compilar o al lanzar la tarea, con la línea de la tarea y la línea donde se creó el dato. | Parallel threads, no data races | Threads use every core again and a mutable value can no longer live in two threads at once: only a frozen value (`congelar`), a copy (channels, a task's captures) or a value inside `protegido` crosses to another thread. Anything else is an error at compile time or when the task starts, with the line of the task and the line where the value was created.
new | congelar y copiar | `congelar(x)` deja una lista, un mapa o un objeto de solo lectura, con todo lo que alcanza. `copiar(x)` entrega una copia independiente. | freeze and deep copy | `congelar(x)` (`freeze`) makes a list, a map or an object read-only, with everything it reaches. `copiar(x)` (`deep_copy`) returns an independent copy.
change | Cuatro reglas más estrictas | Llamar con argumentos de menos, usar un campo sin declarar, guardar `nulo` en un tipo que no es opcional y leer un campo privado con `objeto[clave]` ahora son errores. La tabla de migración está en el changelog. | Four stricter rules | Calling with missing arguments, using an undeclared field, storing `nulo` in a non-optional type and reading a private field with `objeto[clave]` are now errors. The migration table is in the changelog.
change | Los textos se cuentan por caracteres | `longitud(t)`, `t[i]`, `para c en t`, `subtexto` y `texto_indice` cuentan caracteres, no bytes: «año» mide 3. Para código que trabaja con bytes: `longitud_bytes`, `byte_en` o `// usar textos_por_bytes` en el archivo. | Strings are counted in characters | `longitud(t)`, `t[i]`, `para c en t`, `subtexto` and `texto_indice` count characters, not bytes: "año" is 3 long. For byte-oriented code: `longitud_bytes`, `byte_en` or `// usar textos_por_bytes` in the file.
perf | Matemática a menos de 1 ulp | `exp`, `ln`, `sin`, `cos`, `tan`, `atan` y `potencia` dan el resultado correctamente redondeado en el 96–100 % de 5 000 entradas (antes 1–70 %), con error máximo de 0,5 a 0,84 ulp, y son de 1,6 a 5 veces más rápidas. | Math within 1 ulp | `exp`, `ln`, `sin`, `cos`, `tan`, `atan` and `potencia` are correctly rounded on 96–100 % of 5,000 inputs (was 1–70 %), with a maximum error of 0.5 to 0.84 ulp, and run 1.6 to 5 times faster.
perf | Métodos y JSON más rápidos | Las llamadas a métodos usan un caché por sitio de llamada (objetos: 1 150 → 266 ms) y JSON queda a la par de Rust (708 → 408 ms). | Faster methods and JSON | Method calls use a per-call-site cache (objects: 1,150 → 266 ms) and JSON is on par with Rust (708 → 408 ms).
new | Más carreras detectadas al compilar | El 87 % de los casos prohibidos de Fuzz Lab (21 de 24) ya se rechaza al compilar, antes el 37 %. | More races caught at compile time | 87 % of Fuzz Lab's forbidden cases (21 of 24) are now rejected at compile time, up from 37 %.
new | C sin huecos: structs anidados, arreglos y callbacks | `extern estructura` acepta structs anidados y arreglos por valor en todas las ABI. `c_callback(f)` pasa una función de C-Forge a C (x86-64). Las bibliotecas `--lib` sin estado compartido atienden varios hilos a la vez. | C without gaps: nested structs, arrays and callbacks | `extern estructura` accepts nested structs and arrays by value on every ABI. `c_callback(f)` passes a C-Forge function to C (x86-64). `--lib` libraries without shared state serve several threads at once.
new | cforge revisar y cforge perfilar | Un linter con 10 reglas en español e inglés y arreglo automático, y un profiler por muestreo con tiempo de CPU y memoria por función (Linux x86-64). | cforge lint and cforge profile | A linter with 10 rules in Spanish and English with automatic fixes, and a sampling profiler with CPU time and memory per function (Linux x86-64).
new | Releases firmadas y SBOM | Cada binario publicado lleva una atestación de procedencia (Sigstore) y la versión trae su lista de componentes (SPDX). | Signed releases and SBOM | Every published binary carries a provenance attestation (Sigstore) and the release ships its bill of materials (SPDX).
-->

Esta versión cambia programas que antes compilaban. **Lee la tabla de
migración antes de actualizar.**

### Hilos: fronteras con `congelar`

Reemplaza el turno único de la 6.24.2. Los hilos corren a la vez de verdad y
la regla es una sola: **a otro hilo solo cruza un dato congelado, copiado o
dentro de `protegido`.**

- **`congelar(x)`** deja `x` de solo lectura en profundidad (todo lo que
  alcanza: listas, mapas, objetos, cierres y sus variables, búferes de
  bytes) y lo devuelve. Escribir sobre algo congelado es un error con dos
  líneas: la de la escritura y la del `congelar`. `congelado(x)` lo consulta.
- **`copiar(x)`** entrega una copia independiente en profundidad (lo
  congelado se comparte, no se copia). `bytes_copia(t)` copia un búfer.
- **Tareas** (`tarea`, `hilo`, `paralelo`, `async`): cada variable que la
  función captura debe ser simple (número, texto, booleano), congelada, un
  canal o un `protegido`. Si no, error al lanzar, con la línea de la tarea y
  la línea donde se creó el dato. La tarea recibe su propia copia de las
  variables capturadas: lo que asigne no se ve fuera.
- **Al compilar** se rechaza la tarea que modifica algo de fuera, también a
  través de un alias, de un cierre guardado en una variable o de un método
  que modifica `esto` (`tests/tipos/error_59` a `61`). Al ejecutar queda la
  misma comprobación como red de seguridad.
- **Canales:** lo que se envía y no está congelado se copia.
- **`protegido(v)`** es ahora un tipo propio. Lo que entra y lo que sale se
  copia; dentro de `con_bloqueo(p, f)` el valor se modifica en su lugar.
  `con_bloqueo` devuelve lo que devuelve `f`. Nuevo: `fijar_protegido(p, v)`.
- **Globales:** una tarea solo lee globales que no se reasignan y que
  guardan un valor simple o congelado, y nunca las asigna. Para un estado
  global modificable: `protegido`.
- Alias en inglés: `freeze`, `is_frozen`, `deep_copy`, `bytes_copy`,
  `set_protected`.

Medido en 2 núcleos (tiempo de reloj, mediana de 7):

| Programa | 6.24.1 | 6.24.2 | 6.25.0 | C++ | Rust |
|---|---|---|---|---|---|
| 4 tareas de cálculo puro | 44,6 ms | 86,6 ms | **44,9 ms** | 68,3 ms | 44,0 ms |
| 10 000 tareas cortas | 140 ms | 227 ms | **160 ms** | 250 ms | 431 ms |

Las tareas cortas quedan un 14 % más lentas que en la 6.24.1: es el costo
de comprobar y copiar las capturas al lanzar. `congelar` cuesta entre 40 y
130 ns por bloque (1 000 000 de objetos con una lista cada uno: 121 ms; un
árbol de 2²⁰ nodos: 134 ms); congelar algo ya congelado, menos de 1 ms.
`copiar` cuesta entre 3 y 6 veces más. Un programa sin hilos queda igual
(14 programas, entre −6 % y +5 %; `02_cpu_pi` sube un 6 % con 200 000
vueltas y baja un 4 % con 4 000 000: sin explicar).

Límites: una biblioteca (`--lib`) con variables de nivel superior que se
pueden modificar sigue atendiendo de a un hilo (ver "C sin huecos"). El
mensaje recuerda la línea de hasta 253 `congelar` distintos; después
dice «congelado» sin línea. Hasta 2³⁹ − 1 hilos por programa.

También con hilos: el generador aleatorio tiene un estado por hilo (4
hilos × 200 000 números: antes entre 68 000 y 247 000 repetidos entre
hilos, ahora 0) y la cobertura (`cforge test --coverage`) cuenta bien con
tareas. Una tarea que lee una global reasignada recibe un mensaje que dice
qué hacer, con el ejemplo de copiarla a una variable local.

**Más carreras al compilar.** De los 24 casos prohibidos que genera Fuzz
Lab, 21 se rechazan al compilar (87 %; antes 9, el 37 %) y los otros 3 al
ejecutar (`make carreras-check`). Los 3 que faltan son datos que llegan por
un parámetro, donde el compilador no sabe qué recibe la función.

### Textos por caracteres

`longitud(t)`, `t[i]`, `para c en t`, `subtexto`, `subcadena`,
`texto_indice`, `texto_buscar` y `texto_invertir` cuentan **caracteres**
(puntos de código Unicode), no bytes: `longitud("año")` es 3 y
`"año"[1]` es `"ñ"`.

- Para trabajar con bytes: `longitud_bytes(t)`, `byte_en(t, i)`,
  `subtexto_bytes`, `texto_indice_bytes`, `bytes(t)`. Los búferes de bytes
  y los textos que no son UTF-8 válido siguen por bytes.
- Un archivo que procesa bytes (un analizador, un formato binario) puede
  pedir el modo de antes con una línea: `// usar textos_por_bytes`.
- Mezclar las dos cuentas en una función (`byte_en(t, i)` con una variable
  y `longitud(t)`) es un error al compilar: con una tilde no coinciden.
- Costo medido (205 000 caracteres, ms): por bytes 7 · 7 · 6 (índice,
  `para`, `subtexto`); por caracteres con ASCII 10 · 10 · 10; con tildes
  12 · 12 · 15. Los analizadores de la stdlib quedan igual (csv 173 → 182,
  xml 617 → 615, markdown 303 → 295, json 15 → 15: empate).
- Límites: un carácter es un punto de código, no un grafema; la
  normalización NFC no es automática (`unicode_nfc` en `stdlib/unicode`);
  `mayusculas` y `minusculas` solo cambian ASCII; la stdlib trabaja por
  bytes por dentro.

### Matemática

`exp`, `ln`, `sin`, `cos`, `tan`, `atan`, `asin`, `acos` y `potencia`
adaptadas de musl libc (avisos en `THIRD_PARTY_NOTICES.md`). 5 000 entradas
por función, contra el resultado correctamente redondeado:

| Función | Antes: exactas · error máx. | Ahora | C (glibc) y Rust |
|---|---|---|---|
| `exp` | 1,0 % · 711 ulp | 99,9 % · 0,50 ulp | ~99,7–100 % · 0,50–0,53 |
| `ln` | 70,6 % · 1,5 | 100 % · 0,50 | |
| `sin` | 2,9 % · 90 363 | 97,0 % · 0,71 | |
| `cos` | 4,7 % · 99 252 | 96,8 % · 0,70 | |
| `tan` | 35,4 % · 8,99 | 96,2 % · 0,69 | |
| `atan` | 51,8 % · 3,70 | 98,8 % · 0,69 | |
| `potencia` | 15,5 % · 37,24 | 99,9 % · 0,50 | |

Un millón de llamadas: `exp` 617 → 121 ms, `ln` 185 → 117, `sin` 218 →
100, `cos` 229 → 103, `tan` 390 → 119, `atan` 262 → 104, `potencia` 408 →
145. **Los resultados cambian en el último dígito** respecto de la 6.24:
si comparas decimales con `==` contra valores guardados, revisa. No está
la segunda etapa (CORE-MATH, 0,5 ulp garantizado): queda para la 6.26.

### Velocidad

Mismo algoritmo y misma máquina (2 núcleos), tiempo de reloj:

| Programa | 6.24.2 | 6.25.0 | Referencia | Contra la referencia |
|---|---|---|---|---|
| Objetos y métodos | 1 150 ms | 266 ms | C++ 97,5 ms | 2,7× más lento |
| Cierres | 125 ms | 108 ms | Rust 68 ms | 1,6× más lento |
| JSON | 708 ms | 408 ms | Rust 375–451 ms | empate |

Las llamadas a métodos usan un caché por sitio de llamada, seguro con
hilos. Objetos y cierres mejoran pero siguen por detrás de C++ y de Rust:
acercarlos queda para la 6.26.0 (hace falta que el modo turbo acepte
llamadas a métodos y a cierres). Pausas del
recolector medidas (`benchmarks/10_pausas_recolector.cfv`): 3 000 000 de
objetos de vida corta, 6,8 ms detenido en total (máxima 3,5 ms); 1 000 000
de objetos vivos, pausa máxima de 46–53 ms; con 4 hilos, 74–84 ms.

### Lenguaje

- **Valores por defecto en métodos y constructores:**
  `funcion mover(dx, dy = 0)` dentro de una clase.
- **`claves(objeto)`** ya no incluye los campos privados (desde dentro de
  la clase, sí).
- **`importar "modulo" como m`** y luego `m.funcion(…)`. Es un alias para
  llamar: los nombres del módulo siguen también en el espacio global.
- En la biblioteca estándar, 1 713 funciones declaran opcional su último
  parámetro (`opciones = nulo` y parecidos); la lista está en
  `docs/avance/6.25.0-opcionales.txt`. `make argumentos-check` revisa que
  ningún ejemplo, receta, documento o prueba llame con argumentos de menos
  (11 900 funciones, 13 000 llamadas: 0).

### C sin huecos

- **Structs anidados y arreglos por valor:**
  `extern estructura Segmento { a: Punto, b: Punto, pesos: double[2] }`.
  Probado en System V x86-64, AAPCS64 y RISC-V (aquí) y en Windows x64 y
  macOS (CI). Sigue el tope de 64 bytes y no hay uniones.
- **Callbacks:** `c_callback(f)` da a C el puntero de una función con
  nombre (hasta 4 enteros o punteros). Probado con `qsort` desde el hilo
  principal y desde 4 tareas. **Solo x86-64** (Linux, macOS Intel, Windows
  x64); en ARM64 y RISC-V es un error al compilar.
- **Punteros de C entre hilos:** un puntero de `extern … : puntero` o de
  `c_reservar` no pasa a una tarea ni a un canal sin `c_compartido(p)`
  (error al compilar). Dentro de una lista o un mapa no se detecta.
- **`--lib` con varios hilos a la vez:** si las variables de nivel superior
  de la biblioteca no se pueden modificar (números, textos, `congelar`,
  `protegido`), los hilos del sistema entran sin cerrojo (2 hilos: 896 →
  452 ms). Si no, de a uno, como en la 6.24.2.
- **Linux:** un programa que usa `extern` crea sus tareas con
  `pthread_create`. Antes compartían el bloque por hilo de libc y `malloc`
  desde varias tareas rompía el programa (5 de 5 corridas; ahora 0 de 5).
  Crear una tarea cuesta un 35 % más en esos programas.
- **Puente de C++ y Rust en Windows x64** (`cforge bindgen` con clang++ y
  cargo; necesita el `sh` de Git para Windows en el PATH). Las pruebas de
  C#, C++ y Rust corren ahora también en el CI de Windows x64 y de macOS.
- Un hilo que reutiliza la pila de otro ya terminado gastaba dos
  identificadores y quedaba anotado dos veces en la lista de hilos. Ahora
  uno solo (`tests/nativo/limite_hilos_reuso.cfv`). Lo destapó el gate del
  release.
- Una clase que se extiende a sí misma, o un círculo de herencia, es un
  error (`herencia en círculo: …`); antes el compilador no terminaba. Lo
  encontró Fuzz Lab.

### Herramientas

- **`cforge revisar`** (`cforge lint`): linter con 10 reglas, en español e
  inglés, con `--arreglar` para 4 de ellas (SPEC §12.a).
- **`cforge perfilar`** (`cforge profile`): tiempo de CPU y memoria por
  función, por muestreo, sin costo medible. Solo Linux x86-64 (SPEC §12.b).
- **Tiempo de compilación** (2 000 funciones, 22 000 líneas, el mismo
  proyecto en los tres lenguajes): `cforge build` 0,98 s y `--release`
  1,5 s; `g++ -O0` 3,7 s; `rustc` sin optimizar 3,3 s
  (`benchmarks/tiempo_compilacion`).
- **Releases firmadas:** `SHA256SUMS` va firmado con la llave de C-Forge
  (RSA-4096) y `install.sh` e `install.ps1` comprueban esa firma siempre,
  con `openssl` (macOS y Linux) o .NET (Windows) y la llave pública que
  llevan dentro: sin firma válida no instalan (`CFORGE_SIN_FIRMA=1` instala
  con una advertencia). Además cada binario lleva una atestación de
  procedencia de Sigstore (se comprueba sola si hay GitHub CLI con sesión)
  y la versión publica su SBOM en SPDX 2.3.
- `docs/COMPATIBILIDAD.md` (política de compatibilidad), `SECURITY.md` al
  día, `CONTRIBUTING.md`, guía "Cómo publicar tu paquete", plantillas de
  issues y de pull request, y dos paquetes de ejemplo en
  `registry/ejemplos/`.

### Lo que queda para la 6.26.0

- Objetos y métodos (hoy 2,7× más lentos que C++) y cierres (1,6× más
  lentos que Rust).
- CORE-MATH (0,5 ulp garantizado) y la normalización NFC automática.
- WebAssembly: las listas y los decimales siguen en la máquina emulada, y
  `bindgen wasm:` sigue experimental. `mayusculas` a 2× de JavaScript no es
  alcanzable con texto ASCII mientras el texto cruce copiado (solo ir y
  volver cuesta 1,1 ms contra 0,1 ms).
- Callbacks de C en ARM64 (también Apple Silicon) y RISC-V: hoy
  `c_callback` da ahí un error claro al compilar. El profiler fuera de
  Linux x86-64.
- El registro de paquetes sigue vacío: los paquetes de ejemplo no están
  firmados ni publicados.

### Cuatro reglas más estrictas

- Llamar a una función con **argumentos de menos** es un error (antes
  llegaban como `nulo`).
- Leer o escribir un **campo que la clase no declara** es un error.
- **`nulo`** solo se puede guardar en un tipo opcional (`T?`).
- Un campo **`privado`** tampoco se puede leer con `objeto[clave]`.

En la biblioteca estándar, las funciones con un último parámetro opcional
(`opciones`, `config` y parecidos: 1 713) lo declaran así y se pueden
seguir llamando sin él, como antes.

### Migración

| Antes | Ahora |
|---|---|
| `f(a)` con `funcion f(a, b)` | `f(a, nulo)` o `funcion f(a, b = nulo)` |
| `esto.extra = 1` sin declarar `extra` | declarar el campo en la clase |
| `sea n: entero = nulo` | `sea n: entero? = nulo` |
| `objeto["llave"]` sobre un campo privado | un método público que lo entregue |
| Una tarea agrega a una lista de fuera | `protegido(lista)` + `con_bloqueo`, un canal, o devolver el resultado y juntarlo con `esperar` |
| Una tarea lee una lista o un mapa de fuera | `congelar(lista)` antes de lanzar, o `copiar(lista)` |
| `con_bloqueo(p, funcion(v) { agregar(v, x) retornar v })` para guardar | sigue funcionando; el valor devuelto ahora también es el resultado de `con_bloqueo` |
| `con_bloqueo(p, funcion(v) { retornar v + 1 })` | igual: con un valor simple, lo devuelto reemplaza al guardado |
| `mutex` + datos compartidos | `protegido`: un `mutex` solo ya no basta para compartir |
| Global que se reasigna, leída desde una tarea | copiarla a una variable local antes de lanzar, o `protegido` |
| `tipo(protegido(1))` daba `"mapa"` | da `"protegido"` |
| Enviar una lista por un canal y seguir modificándola para el otro lado | el otro lado recibe una copia |
| `enjambre` y `marea` | misma interfaz; las funciones que reciben se ejecutan sobre datos congelados |
| `longitud(t)` para saber cuántos bytes ocupa un texto | `longitud_bytes(t)` |
| `mientras (i < longitud(t)) { … byte_en(t, i) … }` | `longitud_bytes(t)` en el ciclo (si no, error al compilar), o `para c en t` |
| `subtexto(t, a, b)` con posiciones en bytes (de `byte_en`, de un protocolo) | `subtexto_bytes(t, a, b)` |
| Un archivo entero que analiza bytes | una línea `// usar textos_por_bytes` y queda como antes |
| `t[i]` devolvía un byte suelto de un carácter con tilde | devuelve el carácter completo |
| Comparar `sin(x)`, `exp(x)`… con `==` contra un valor guardado de la 6.24 | comparar con tolerancia: el último dígito puede cambiar |
| `claves(objeto)` para recorrer también los privados | hacerlo desde un método de la clase |
| Un método llamado con argumentos de menos | darle valor por defecto al parámetro: `funcion m(a, b = 0)` |
| Pasar un puntero de C a una tarea o a un canal | `c_compartido(p)`, si la biblioteca de C lo permite |
| Biblioteca `--lib` con una lista o un mapa global que modifica | sigue atendiendo de a un hilo; para varios a la vez: `protegido(…)` o `congelar(…)` |
| `largo(t)` exportado con `--lib` que devolvía `longitud(t)` a C | `longitud_bytes(t)` si C lo compara con `strlen` |

**En qué orden migrar:** (1) compila; los errores nuevos dicen la línea y
qué hacer. (2) Busca `longitud(`, `subtexto(` y `[i]` sobre textos que
vienen de archivos, de la red o de C: si cuentan bytes, cambia a las
versiones `_bytes` o pon `// usar textos_por_bytes`. (3) Corre tus pruebas:
lo que comparaba decimales exactos o medía textos con tildes es lo primero
que salta. (4) `cforge revisar .` sobre el proyecto.

### Por dentro

- Cabecera de bloque con hilo dueño (40 bits) y marca de congelado, sin
  agrandar ningún objeto: `docs/CABECERA.md`, comprobado con
  `make cabecera-check`.
- **Yunque**, el ensamblador propio de C-Forge (`docs/YUNQUE.md`): el
  marcado y el barrido rápidos del recolector se generan desde su fuente
  (`make ensamblado-check`).

### Pruebas

- `tests/cfv/69_hilos_compartidos.cfv` (fronteras), `70` a `75`
  (aleatorio con hilos, valores por defecto en métodos, matemática, textos
  por caracteres y por bytes, `importar … como`), `tests/nativo/12_hilos`,
  `13_cabecera`, `limite_hilos`, `tests/yunque/`, `tests/tipos/error_59` a
  `72`, `tests/carreras/` (24 casos), `tests/ffi` (structs anidados,
  arreglos, callbacks, libc desde tareas), `tests/revisar/`,
  `tests/perfilar/`. Comprobaciones nuevas en `make release-check`:
  `argumentos-check`, `carreras-check`, `perfilar-check`, `revisar-check`
  y `paquetes-ejemplo-check`. Reporte de Fuzz Lab: `docs/fuzz/6.25.0.md`.
- La salida real de cada bloque de trabajo está en
  `docs/avance/6.25.0.md`.

## 6.24.2 — 2026-12-11

<!-- web
fix | Hilos: un turno de ejecución | Corrección de seguridad para programas con hilos (`tarea`, `hilo`, `paralelo`, `async`): desde esta versión un solo hilo ejecuta código C-Forge a la vez. Los programas siguen funcionando igual; el cálculo puro repartido en hilos ya no se acelera con más núcleos hasta la 6.25. Si usas hilos, actualiza. | Threads: one execution turn | Security fix for programs with threads (`tarea`, `hilo`, `paralelo`, `async`): from this version on, only one thread runs C-Forge code at a time. Programs keep working the same; pure computation split across threads no longer speeds up with more cores until 6.25. If you use threads, update.
-->

### Corrección de seguridad (hilos)

Afecta a los programas que usan hilos y a las bibliotecas (`--lib`) llamadas
desde varios hilos, en todas las versiones anteriores. Los detalles están en
el aviso de seguridad del repositorio. **Si usas hilos, actualiza.**

- **Un turno de ejecución.** Con hilos, uno solo ejecuta código C-Forge a
  la vez. El turno se suelta mientras el hilo espera al sistema (red,
  `dormir`, `esperar`, canales, `con_bloqueo`, entrada) y se cede cada
  pocos milisegundos en los bucles, así que las esperas y la entrada/salida
  siguen corriendo a la vez. Los programas no cambian.
- **Qué se pierde, medido** (2 núcleos, tiempo de reloj): 4 tareas de
  cálculo puro, 45 ms en la 6.24.1 y 92 ms en la 6.24.2: el cálculo ya no se
  reparte entre núcleos. 10 000 tareas cortas: 112 → 181 ms. Un programa
  sin hilos no cambia (fib 69/70 ms, primos 111/110, bucle 341/341).
- **Límites:** una función de C (`extern`) que tarda no suelta el turno: los
  otros hilos esperan a que vuelva. Una función compilada en modo turbo
  (enteros con tipo) tampoco lo cede hasta terminar.
- Es una medida provisional: la 6.25 la reemplaza por "cada dato tiene un
  hilo dueño" (con `congelar` y `protegido` para compartir), que devuelve el
  paralelismo real.
- Las esperas con plazo (`dormir`, `esperar` con límite) ya no reservan
  memoria mientras el hilo está detenido para el recolector.

### Pruebas

- `tests/cfv/69_hilos_compartidos.cfv`: 4 hilos sobre el mismo mapa, la
  misma lista y el mismo objeto, espera activa, candados, canales y `dormir`.
- **Excepción documentada:** la corrida de Fuzz Lab de esta versión
  (`docs/fuzz/6.24.2.md`) tiene 1 falla y se publica igual por ser una
  corrección de seguridad. La falla es de una biblioteca externa (SDL se cae
  cuando una mutación de un ejemplo crea ventanas sin fin hasta agotar la
  memoria), C-Forge la informa con su pila y en la 6.24.1 ocurre igual.
  Desde la 6.25.0, otra vez 0 fallas sin excepciones.
- Fuzz Lab tiene un motor nuevo, `hilos`: programas generados en los que 2
  a 6 hilos modifican a la vez las mismas estructuras, la mitad con el
  recolector en estrés. Corre en cada auditoría y en la nocturna.

## 6.24.1 — 2026-12-09

<!-- web
fix | Hilos y funciones de C a la vez | Un programa que usaba hilos (`tarea`) y llamaba a funciones de C (`extern`) al mismo tiempo podía cerrarse con un fallo de memoria desde la 6.24.0. Corregido, con una prueba nueva en Linux x86-64, ARM64, RISC-V y macOS. | Threads and C functions together | A program that used threads (`tarea`) and called C functions (`extern`) at the same time could crash with a memory fault since 6.24.0. Fixed, with a new test on Linux x86-64, ARM64, RISC-V and macOS.
fix | Hilos que llaman a C en Linux ARM64 | En hardware ARM64 real, la primera función de C llamada desde una tarea terminaba en SIGBUS. Corregido y probado en un runner ARM64 real. | Threads calling C on Linux ARM64 | On real ARM64 hardware, the first C function called from a task ended in SIGBUS. Fixed and tested on a real ARM64 runner.
fix | Fallos dentro de C en Windows ARM64 | El mensaje con la pila de C-Forge cuando falla una función de C ahora también sale en Windows ARM64; probado en runners reales de Windows x64 y ARM64. | Crashes inside C on Windows ARM64 | The message with the C-Forge call stack when a C function crashes now also works on Windows ARM64; tested on real Windows x64 and ARM64 runners.
-->

### Correcciones

- **Hilos y `extern` a la vez** (regresión de la 6.24.0): el dato que
  recuerda desde qué línea se llamó a una función de C compartía lugar con
  el asignador de memoria del hilo principal. En un programa con hilos que
  además llamaba a funciones de C, eso podía terminar en un fallo de memoria.
  Ahora tiene su propio lugar. Prueba nueva: `tests/ffi/hilos.cfv` (4 tareas
  y el hilo principal reservando memoria y llamando a C, con el recolector
  en estrés). Si usas hilos y `extern`, actualiza.
- **Linux ARM64, hilos que llaman a C**: en hardware real, la primera
  función de C llamada desde una `tarea` terminaba en SIGBUS (la pila de C
  del hilo no quedaba alineada a 16 bytes; qemu no lo comprueba, por eso las
  pruebas con qemu pasaban). Existía desde que hay hilos en ARM64 y lo
  encontró la prueba nueva al correr en un runner ARM64 real.
- **Windows ARM64**: un fallo dentro de una función de C informa el mensaje
  y la pila de llamadas de C-Forge (antes el proceso moría sin decir nada).
  Límite: si esa función de C atendía el fallo con `__try`, igual se informa
  como fatal.
- Límite que queda (todas las plataformas): con varios hilos, el mensaje
  puede no indicar que el fallo ocurrió "dentro de una función de C" si otro
  hilo entró o salió de C en ese momento. El fallo se informa igual.

### CI

- Límite de tiempo en todos los jobs, `unzip` con respaldo en Windows y
  reintento automático de los jobs que GitHub cancela por falta de runner.

## 6.24.0 — 2026-12-09

<!-- web
change | Lo que escribes es lo que pasa | `interfaz` y `privado` ahora se exigen, los enteros de tamaño fijo (`u8` … `i64`) dan error si el valor no cabe (con `envolver` y `saturar` para pedirlo), `destruir` se llama sola al salir del bloque, `finalmente` corre también con `retornar`, y los tipos anotados se comprueban al ejecutar. Algunos programas que antes pasaban ahora dan error: la migración está en el changelog. | What you write is what happens | `interfaz` and `privado` are now enforced, fixed-size integers (`u8` … `i64`) raise an error when the value does not fit (with `envolver` and `saturar` to ask for it), `destruir` runs by itself on scope exit, `finalmente` also runs on `retornar`, and annotated types are checked at run time. Some programs that used to pass now fail: the migration is in the changelog.
new | Errores que dicen dónde | Al ejecutar: archivo, línea, función y pila de llamadas (división por cero, índice fuera de rango, nulo, recursión sin fin y hasta un fallo dentro de una función de C), en español o inglés. Al compilar: columna, `^` bajo el lugar exacto y "¿quisiste decir…?". | Errors that say where | At run time: file, line, function and call stack (division by zero, index out of range, null, endless recursion and even a crash inside a C function), in Spanish or English. At compile time: column, `^` under the exact spot and "did you mean…?".
fix | Decimales completos y otros silencios | `mostrar(1234567.891)` ya no se corta a 6 cifras, un escape desconocido (`"\q"`), una clave repetida en un mapa, un tipo que no existe o una global usada antes de su `sea` son errores de compilación. Nuevos: `0xFF`, `0b1010`, `1_000_000`, `\xHH`, `\u{…}` y nombres con ñ y tildes. | Full decimals and other silences | `mostrar(1234567.891)` is no longer cut to 6 digits; an unknown escape (`"\q"`), a duplicate map key, a type that does not exist or a global used before its `sea` are compile errors. New: `0xFF`, `0b1010`, `1_000_000`, `\xHH`, `\u{…}` and names with ñ and accents.
-->

### Lo que escribes es lo que pasa

Cosas que antes compilaban y hacían otra cosa, y ahora son un error o hacen
lo que dicen:

- **`interfaz`**: una clase que `implementa` una interfaz tiene que definir
  cada método (con la misma cantidad de parámetros); si no, error de
  compilación. `abstracto clase` no se puede instanciar.
- **`privado`**: `objeto.campo` y `objeto.metodo()` desde fuera de la clase
  son un error (de compilación si la clase se conoce; al ejecutar si no).
- **Enteros de tamaño fijo** (`i8` … `u64`, `f32`): `sea x: u8 = 300` es un
  error de compilación y guardar un valor que no cabe, un error al
  ejecutar con su línea. `envolver(u8, v)`, `saturar(u8, v)` y `cabe(u8, v)`
  (`wrap`, `saturate`, `fits`) lo piden explícitamente. Las cuentas siguen
  siendo sin límite: solo tiene que caber lo que se guarda.
- **`destruir` (RAII)**: `sea x = Clase(…)` con `destruir` la llama al salir
  del bloque (fin, `retornar`, `romper`, `continuar` o un error), en orden
  inverso y una sola vez por objeto. `retornar x` y `mover(x)` entregan el
  objeto.
- **`finalmente`** corre también al salir con `retornar`, `romper` o
  `continuar` (antes se saltaba), y si el `capturar` lanza.
- **Tipos anotados al ejecutar**: un parámetro o resultado `texto`,
  `numero`, `booleano`, `lista`, `mapa`, `funcion` o de una clase se
  comprueba al entrar y al retornar. Un tipo que no existe (`: entro`) y
  una función con tipo de retorno pero sin `retornar` no compilan.
- **Decimales**: `mostrar`, `a_texto` y `"" + x` dan el texto más corto que
  no pierde datos (`1234567.891`; `0.1 + 0.2` es `0.30000000000000004`).
  Antes se cortaban a 6 cifras (`1.23457e+06`).
- **Textos**: un escape desconocido es un error; nuevos `\xHH`, `\uHHHH`,
  `\u{H…}` y `\e`. Un texto sin cerrar dice en qué línea empezó.
- **Mapas**: `{"a": 1, "a": 2}` es un error de compilación.
- **Globales**: usar una en el nivel superior antes de su `sea` es un error
  (antes valía `nulo`).
- Nuevo: `0xFF`, `0b1010`, `0o17`, `1_000_000` y nombres con ñ y tildes.

### Errores con ubicación

- **Al ejecutar**: `[C-Forge] división por cero` seguido de la pila de
  llamadas (`en dividir (calc.cfv:3)` …), en todos los ejecutables y sin
  costo mientras no hay error. Mensajes con los datos del caso: `índice 7
  fuera de rango: la lista tiene 2 elementos (índices 0 a 1)`, `clave
  inexistente «nombr»; ¿quisiste decir «nombre»?`, `no se puede llamar al
  método «f»: el valor es nulo`. Con recursión sin fin, los 10 marcos de
  arriba y los 2 de abajo.
- **Fallos dentro de C** (`extern`): en vez de un "Segmentation fault"
  mudo, el fallo y la pila de C-Forge que llamó a la función de C. El
  proceso termina con la misma señal de antes.
- **Al compilar**: `archivo:línea:columna`, la línea de código con `^` y
  "¿quisiste decir «total»?" para variables, funciones, tipos e interfaces.
- En un programa escrito en inglés, en inglés (`division by zero`, `at
  divide (calc.cfv:3)`); al compilar, también con `CFORGE_IDIOMA=en`.
- Un error que nadie captura se informa donde ocurrió y después corren los
  `destruir` y `finalmente` pendientes.

### Migración

Programas que funcionaban en la 6.23 y ahora dan error, y qué cambiar:

| Antes (6.23) | Ahora (6.24) | Qué hacer |
|---|---|---|
| `mostrar(0.1 + 0.2)` → `0.3`; `mostrar(1 / 3)` → `0.333333` | `0.30000000000000004`; `0.3333333333333333` | `redondear(x, 2)` para mostrar menos cifras. Comparar decimales con tolerancia, no por su texto. |
| `funcion f(n: i64): i64` devolvía un entero grande si se salía de 64 bits; `f(1.5)` seguía con el decimal | error de desbordamiento; error de tipos | Usar `entero` (o no anotar) para el entero sin límite. |
| `sea x: u8 = 300` guardaba 300 | error de compilación | Un tipo más grande, o `envolver(u8, 300)`. |
| `funcion f(a: texto)` aceptaba cualquier valor que no se conociera al compilar | error de tipos al ejecutar | Corregir la anotación o el argumento. En la biblioteca: `canal_crear()`, `canal_poner(ch, …)` y `mutex_crear()` decían `numero` (ahora `canal` y `mutex`). |
| Una función exportada `: texto` que retornaba un número lo convertía al cruzar a JavaScript | error de tipos | `retornar a_texto(n)`. |
| `sea x: Cosa = …` con `Cosa` sin definir se aceptaba | `tipo desconocido: Cosa` | Definir la clase o corregir el nombre (`cualquiera` para "cualquier tipo"). |
| `clase C implementa I` sin los métodos de `I` compilaba | error de compilación | Definir los métodos o declarar la clase `abstracto`. |
| `privado sea x` se podía leer desde fuera | error | Usar un método público. |
| `intentar { retornar v } finalmente { … }` no corría el `finalmente` | lo corre | Nada, salvo que el programa dependiera de que no corriera. |
| Una clase con un método `destruir` que se llamaba a mano | también se llama sola al salir del bloque de `sea x = Clase(…)` (una vez por objeto: la llamada a mano sigue corriendo y la automática después también) | Quitar la llamada a mano, o renombrar el método si no era un destructor. `mover(x)` o `retornar x` si el objeto tiene que seguir vivo. |
| `"\q"` era `"q"`; `"\u0041"` era `"u0041"`; `"\x41"` era `"x41"` | error; `"A"`; `"A"` | Escribir `\\` para una barra invertida. |
| `{"a": 1, "a": 2}` se quedaba con el segundo | error de compilación | Quitar la clave repetida. |
| `mostrar(g)` antes de `sea g = 5` (nivel superior) mostraba `nulo` | error de compilación | Declarar antes de usar. |
| Mensajes: `índice de lista inválido`, `clave inexistente`, `acceso a campo de nulo: x`, y `archivo:3: … (cerca de 'x')` al compilar | `índice 7 fuera de rango: …`, `clave inexistente «x»…`, `no se puede leer el campo «x»: el valor es nulo`, y `archivo:3:13: …` con la línea y `^` | Si un programa compara el texto del error, actualizarlo. |

En este repositorio cambiaron por esto: `tests/cfv/44_funciones_i64.cfv`
(i64 fuera de rango), 5 pruebas de bibliotecas que comparaban decimales por
su texto, `ejemplos/rutas_compiladas.cfv` (tipo `Request` sin definir),
`stdlib/concurrencia.cfv` (anotaciones), `stdlib/analitica.cfv`, que usaba
`"\u0001"` como separador y en realidad separaba con el texto `u0001`, y
`ejemplos/app_produccion.cfv`, que respondía 500 a una petición con token
válido (leía una cabecera que no estaba; el mensaje nuevo lo dejó a la vista).

Un "hola" de `--release` pasa de 33,9 a 44,4 KB (la tabla de la pila de
llamadas y quien la escribe).

## 6.23.0 — 2026-12-09

<!-- web
new | Structs de C por valor | `extern estructura Punto { x: double, y: double }` y funciones de C que reciben o devuelven structs por valor, de 1 a 64 bytes, con enteros, decimales y mezclas, en registros o en memoria según cada ABI (System V, Windows x64, AAPCS64 de Linux y de Apple, RISC-V). Probado en CI en Linux, macOS y Windows. | C structs by value | `extern estructura Punto { x: double, y: double }` and C functions that take or return structs by value, 1 to 64 bytes, with integers, floats and mixes, in registers or in memory per each ABI (System V, Windows x64, Linux and Apple AAPCS64, RISC-V). Tested in CI on Linux, macOS and Windows.
new | Variádicas y float en todas las plataformas | `printf` y las demás variádicas ya funcionan en macOS Apple Silicon (todo por la pila) y en Windows x64 (decimales también en registros enteros); `...` marca dónde empiezan. `float` de 32 bits como parámetro y resultado de `extern`. | Variadics and float everywhere | `printf` and other variadics now work on Apple Silicon macOS (all on the stack) and on Windows x64 (floats also in integer registers); `...` marks where they start. 32-bit `float` as an `extern` parameter and result.
new | Java, C#, plantillas de C++ y genéricos de Rust | Java y C# con todos los tipos primitivos, `double` y `float` incluidos. `cforge bindgen` genera las plantillas de C++ y los genéricos de Rust que pidas (`--instancias "Caja<double>; Pila<i64>"`), además de std::map, std::optional, std::unique_ptr, HashMap y Option de números. | Java, C#, C++ templates and Rust generics | Java and C# with every primitive type, `double` and `float` included. `cforge bindgen` generates the C++ templates and Rust generics you ask for (`--instancias "Caja<double>; Pila<i64>"`), plus std::map, std::optional, std::unique_ptr, HashMap and Option of numbers.
-->

### Interoperabilidad

- **Structs de C por valor**: `extern estructura Nombre { campo: tipo, … }`
  declara la forma en memoria (alineación de C; campos `int8` a `int64`,
  `uint8` a `uint32`, `float`, `double`, `puntero`, `bool`; de 1 a 64
  bytes). Se pasa un mapa u objeto con esos campos y vuelve un mapa. Un plan
  por ABI decide qué va en registros y qué en memoria: System V (clases
  INTEGER/SSE por octeto, más de 16 bytes en la pila, resultado indirecto
  en rdi), Windows x64 (1, 2, 4 u 8 bytes como entero; el resto por
  referencia), AAPCS64 (HFA en v0–v7, hasta 16 bytes en x0–x7, más por
  referencia, x8 para el resultado; en macOS los argumentos en la pila ocupan
  su tamaño natural) y RISC-V lp64d (structs aplanados de uno o dos campos
  en fa/a, hasta 16 bytes en a0–a7).
- **Variádicas**: `...` en la declaración marca dónde empiezan los
  argumentos variables; `printf`, `sprintf`, `snprintf`, `fprintf`,
  `dprintf` y `scanf` se reconocen solas. macOS Apple Silicon las pasa todas
  por la pila; Windows x64 lleva los decimales también en el registro entero
  de su posición.
- **`float` de 32 bits** en `extern` (`float`, `float32`, `f32`). Cambio:
  `float` antes se trataba como `double`; ahora es el `float` de C.
- **Java**: `F` y `D` como resultado, y `B`, `C`, `S` con su propia llamada
  JNI. **C#**: `dotnet_llamar_firma(f, "(IDF)D", args)` con todos los
  primitivos.
- **C++**: `cforge bindgen … --instancias "Caja<double>; maximo<int>"` (o
  `[cpp] instancias` en `cforge.toml`) instancia las plantillas y genera
  sus métodos; `std::map` y `std::unordered_map` ↔ mapas, `std::optional`
  ↔ valor o nulo, `std::unique_ptr<Clase>` ↔ objeto.
- **Rust**: lo mismo para genéricos (`Pila<i64>`, `maximo<f64>`), con los
  métodos de traits genéricos del crate; `HashMap` ↔ mapas y `Option` de
  números.
- Nuevas pruebas: `tests/ffi` (biblioteca de C con 45 casos, en CI en Linux
  x64 y ARM64, macOS Intel y Apple Silicon, Windows x64 y RISC-V con
  qemu) y más casos en `tests/interop` (Java, C#, C++ y Rust; en CI en
  Linux).
- El puente de C++ y Rust (clang++ y cargo) funciona en Linux y macOS;
  todavía no en Windows.

## 6.22.0 — 2026-12-09

<!-- web
perf | WebAssembly deja de ser experimental | Las funciones que entran al modo turbo (enteros, booleanas, textos y bytes) se compilan a funciones wasm reales con enteros sin caja. En CI quedan a 0,9–1,6× de Rust wasm (antes 3,4–19,5×): fib 2,1 → 0,8 ms, primos 17,2 → 4,2 ms, adler 61,2 → 2,7 ms; 100 000 llamadas desde JavaScript, 30,6 → 0,7 ms. El código con listas, decimales u objetos sigue en la máquina emulada. | WebAssembly is no longer experimental | Functions that enter turbo mode (integers, booleans, texts and bytes) compile to real wasm functions with unboxed integers. In CI they run at 0.9–1.6× of Rust wasm (was 3.4–19.5×): fib 2.1 → 0.8 ms, primes 17.2 → 4.2 ms, adler 61.2 → 2.7 ms; 100,000 calls from JavaScript, 30.6 → 0.7 ms. Code with lists, floats or objects still runs on the emulated machine.
perf | Tipos anotados en el modo turbo | Una función con parámetros `entero`, `texto` o `bytes` y resultado `entero` ya puede entrar al modo turbo (antes la anotación lo impedía). | Annotated types in turbo mode | A function with `entero`, `texto` or `bytes` parameters and an `entero` result can now enter turbo mode (the annotation used to prevent it).
-->

### WebAssembly: funciones wasm reales

- `gen_wasm.cfv` compila las funciones del modo turbo (el mismo analizador
  e inferencia que en nativo) a funciones wasm propias: parámetros y
  locales `i64`, `block` / `loop` / `if` en vez del despacho por bloques,
  llamadas directas entre ellas y `retornar f(…) + x` como ciclo con
  acumulador. Entran las funciones con enteros, booleanas como condición
  y textos o `bytes` leídos con `byte_en` y `longitud` (sin copia). Las
  que usan listas, decimales u objetos siguen en la máquina emulada.
- Lo que la forma rápida no puede hacer igual (desborde de 64 bits,
  división no exacta o por cero, índice fuera del texto, más de 3000
  llamadas anidadas) se repite con la forma dinámica, que da el resultado
  o el error de siempre.
- `#[Exportar]` con solo enteros: JavaScript llama directo a la función
  wasm (`tbj_nombre`, con números de JavaScript); si un argumento no es
  entero o el resultado pasa de 2^53, usa el puente de siempre.
- Modo turbo (nativo y wasm): los parámetros anotados `entero`, `texto` o
  `bytes` y el resultado `entero` ya no impiden entrar.
- `benchmarks/wasm_js` (CI, ms; Rust entre paréntesis): fib 0,8 (0,5),
  primos 4,2 (4,6), adler 2,7 (2,8), sumar × 100 000 0,7 (3,0). Las cuatro
  bajo 2× de Rust: WebAssembly deja de ser experimental (`--target wasm`,
  `--wasm`, `--npm`). `cforge bindgen wasm:` sigue experimental.
- `benchmarks/wasm_js/medir.mjs`: calentamiento de al menos 3 llamadas y
  500 ms para las tres versiones (V8 optimiza en segundo plano) y la
  mediana de 7.
- Nueva prueba `tests/cfv/66_turbo_bordes.cfv` (desbordes, división,
  recursión profunda y mutua, romper / continuar, fallas en llamadas
  anidadas). La suite completa corre también en WebAssembly.

## 6.21.0 — 2026-12-09

<!-- web
perf | Textos y bytes en el modo turbo | Una función que recibe un texto o bytes y solo los lee con byte_en y longitud ahora entra al modo turbo (enteros sin caja en registros), sin copiar el texto: adler32 de 16 MiB baja de 161 a 52 ms (Rust: 64 ms). Las 5 pruebas contra Rust quedan bajo 1,2×. | Texts and bytes in turbo mode | A function that receives a text or bytes and only reads them with byte_en and longitud now enters turbo mode (unboxed integers in registers) without copying the text: adler32 over 16 MiB drops from 161 to 52 ms (Rust: 64 ms). All 5 benchmarks against Rust are now under 1.2×.
-->

### Enteros sin caja (segunda etapa)

- Modo turbo: un parámetro que se lee con `byte_en(t, i)` (y fuera de eso
  solo con `longitud(t)`) entra como el texto crudo, con elementos de 1
  byte y sin copia. Si llega algo que no es texto, la función se repite con
  su forma normal y da el mismo resultado o el mismo error (por ejemplo
  `byte_en: índice fuera del texto`). Una función turbo puede pasarle su
  texto a otra igual.
- Siguen dinámicas: `t[i]` sobre el mismo parámetro, escribirlo o pasarlo
  a una función que no es turbo.
- `benchmarks/nativo_vs` (Linux x86-64, ms): fib 61 (Rust 87), primos 107
  (105), adler 52 (64), bucle_suma 329 (392), ordenar 13 (16). Todas bajo
  1,2× de Rust; `ordenar` varía entre 0,81× y 1,13× según la corrida.
- Nueva prueba `tests/cfv/65_turbo_textos.cfv`.

## 6.20.0 — 2026-12-09

<!-- web
fix | Límites sin contradicciones | Los límites que muestra la web (aprende, estado) y SPEC se generan desde capabilities.json; generar.cfv --check falla si no coinciden. Aprende ya no dice «hasta 8 parámetros»: no hay límite práctico. | Limits without contradictions | The limits shown on the site (learn, status) and in SPEC are generated from capabilities.json; generar.cfv --check fails if they differ. Learn no longer says "up to 8 parameters": there is no practical limit.
new | Archivos para IA y caché | llms.txt y llms-full.txt se generan en cada versión desde VERSION_ESTABLE, capabilities.json y SPEC. Nuevos /version.json (versión, fecha y descargas, con CORS), sitemap.xml y robots.txt, todos sin caché. | Files for AI and caching | llms.txt and llms-full.txt are generated on every release from VERSION_ESTABLE, capabilities.json and SPEC. New /version.json (version, date and downloads, with CORS), sitemap.xml and robots.txt, all uncached.
new | Versión en cada página | El pie de cada página dice «C-Forge vX · actualizado el DD-MM-AAAA», generado solo. | Version on every page | Every page footer says "C-Forge vX · updated on DD-MM-YYYY", generated automatically.
-->

### Sitio y archivos para máquinas

- `capabilities.json` tiene una lista `limits` (`id`, `capability`, `es`,
  `en`). De ahí salen los límites de aprende, estado, el bloque de SPEC
  entre `<!-- limites:c-ffi -->` y `<!-- /limites -->`, y `llms.txt`.
  `generar.cfv --check` falla si alguno no coincide.
- `llms.txt` empieza con `Versión actual: X · Actualizado: fecha` y lista
  capacidades y límites de `capabilities.json`; `llms-full.txt` suma la
  versión en inglés y el SPEC completo. Se regeneran en cada versión.
- `/version.json`: versión, fecha, enlaces de descarga e instalación.
  `sitemap.xml` usa como `lastmod` la fecha de la versión publicada;
  `robots.txt` apunta a él.
- `_headers`: `*.txt`, `*.json` y `*.xml` sin caché; `version.json` y los
  `*.json` con `Access-Control-Allow-Origin: *`.
- El pie de cada página muestra `C-Forge vX · actualizado el DD-MM-AAAA`.
- `site/revisar_publicado.sh` revisa además el pie, `llms.txt`,
  `llms-full.txt`, `version.json`, `sitemap.xml`, `robots.txt` y los
  encabezados de caché y CORS después de publicar.
- Estado: «Lo que viene» actualizado (seguía diciendo 6.11).

## 6.19.0 — 2026-12-09

<!-- web
perf | Booleanas en el modo turbo | Las variables con verdadero / falso usadas como condición ya no sacan una función del modo turbo (enteros sin caja en registros): primos(1 000 000) baja de 311 a 110 ms, igual que Rust (104 ms). | Booleans in turbo mode | Variables holding true / false used as conditions no longer keep a function out of turbo mode (unboxed integers in registers): primes(1,000,000) drops from 311 to 110 ms, on par with Rust (104 ms).
perf | División de 32 bits | En el modo turbo, % y / con divisor variable usan div de 32 bits cuando los dos valores caben, como hace Rust. | 32-bit division | In turbo mode, % and / with a variable divisor use 32-bit div when both values fit, as Rust does.
-->

### Enteros sin caja (primera etapa)

- El modo turbo compila con enteros sin caja en registros y sin revisar
  tipos las funciones que lo admiten; las demás siguen dinámicas. Ahora
  también entran las que usan **variables booleanas**: `verdadero` /
  `falso` como valor y la variable sola como condición (`si (primo)`,
  `mientras (d * d <= c y primo)`, `no primo`). Viven como 0 / 1. Si una
  booleana se usa de otra forma (se devuelve, se pasa o entra en una
  cuenta), la función sigue dinámica.
- `%` y `/` con divisor variable: si el dividendo y el divisor caben en 32
  bits sin signo, se usa `div` de 32 bits, mucho más rápido que `idiv` de
  64. Si no caben, se usa `idiv` como antes.
- Runtime: `dyn_radix64` (ordenar enteros) tenía una variable llamada `y`,
  que es una palabra clave, y por eso no se compilaba en registros. Ahora
  sí, y `ordenar` de 1 millón de enteros fuera del modo turbo baja de 53
  a 31 ms.
- `CFORGE_TB_INFORME=1` también dice en qué token se detuvo el
  analizador.
- Prueba nueva: `tests/cfv/64_turbo_booleanos.cfv` (booleanas, restos y
  cocientes con signo, de más de 32 bits y por cero).

### Benchmark contra C, C++ y Rust (`benchmarks/nativo_vs`)

Mismo algoritmo en los cuatro lenguajes, sin anotaciones de tipo en
C-Forge. Milisegundos (Linux x86-64, gcc 13 -O2, rustc 1.97 -O3; menos es
mejor):

| Prueba | 6.18.0 | 6.19.0 | C | C++ | Rust | 6.19.0 / Rust |
|---|---:|---:|---:|---:|---:|---:|
| fib(38) | 60 | 70 | 54 | 57 | 84 | 0.83× |
| primos(1 000 000) | 311 | 110 | 183 | 171 | 104 | 1.06× |
| adler (16 MiB) | 144 | 161 | 59 | 57 | 61 | 2.64× |
| bucle_suma (100 M) | 338 | 328 | 353 | 357 | 378 | 0.87× |
| ordenar (1 M) | 16 | 13 | 109 | 59 | 16 | 0.81× |

- 4 de 5 pruebas quedan por debajo de 1,2× de Rust. Falta **adler**: recibe
  bytes (un texto) como parámetro y el modo turbo todavía solo acepta
  enteros, decimales y listas. Es la siguiente etapa.
- fib y adler varían ±10 % entre corridas; no cambiaron en esta versión.
- El job `nativo-vs` de CI corre la misma tabla.

## 6.18.0 — 2026-12-08

<!-- web
perf | WebAssembly más rápido | Llamadas desde JavaScript sin BigInt y menos trabajo al pasar entre trozos: fib 2,6× más rápido, sumar desde JS 2,1×, adler 1,7× y primos 1,5× (CI). Sigue experimental: 3,4–19,5× de Rust wasm. | Faster WebAssembly | Calls from JavaScript without BigInt and less work between chunks: fib 2.6× faster, calls from JS 2.1×, adler 1.7× and primes 1.5× (CI). Still experimental: 3.4–19.5× of Rust wasm.
fix | Instalador en Mac Intel | install.sh ya no firma el binario x86-64 (codesign lo rompía desde la 6.16.1). | Intel Mac installer | install.sh no longer signs the x86-64 binary (codesign broke it since 6.16.1).
change | Instalar encima en 6 plataformas | La prueba de instalar encima de la versión anterior cubre también Mac Intel, Linux ARM64 y Windows ARM64. | Upgrade test on 6 platforms | The install-over-previous test also covers Intel Mac, Linux ARM64 and Windows ARM64.
-->

### WebAssembly (sigue experimental)

- Las llamadas desde JavaScript ya no pasan por BigInt. Hay una exportación
  nueva, `llamar_js(f, área, pila)`, con parámetros i32. Los enteros, el
  estado y los resultados se leen y escriben con `getInt32`/`setInt32`;
  `bigint` sigue aceptado como argumento.
- Cada trozo carga y guarda solo los registros que usan sus bloques. Antes
  copiaba los 16 registros en cada entrada y salida.
- Los trozos tienen 2048 bloques (antes 1024), así hay menos saltos por el
  trampolín. Un trozo vuelve al trampolín cada 5000 iteraciones (antes
  50 000) para que V8 lo optimice antes.
- Benchmark en CI, en ms (menos es mejor; `benchmarks/wasm_js`):

  | Caso | 6.17.0 | 6.18.0 | JavaScript | Rust wasm | 6.18.0 / Rust |
  |---|---:|---:|---:|---:|---:|
  | fib(27) | 5.5 | 2.1 | 1.3 | 0.5 | 3.9× |
  | primos(100000) | 26.2 | 17.2 | 4.2 | 5.0 | 3.4× |
  | adler (1 MiB) | 106.5 | 61.2 | 2.4 | 3.1 | 19.5× |
  | sumar × 100 000 llamadas | 65.7 | 30.6 | 0.3 | 4.3 | 7.1× |

  Cada llamada desde JavaScript cuesta ~0,3 µs (antes ~0,6 µs).
- Sigue **experimental**: no llega a menos de 2× de Rust wasm en ningún
  caso. Para llegar falta un backend nuevo, con funciones wasm de verdad
  y enteros sin caja. Además, el compilador nativo también está a más de
  2× de Rust en primos y adler (12 ms y 10 ms locales), así que el costo
  viene sobre todo de los tipos dinámicos.

### Instalador

- `install.sh` ya no firma el binario de Mac Intel. Desde la 6.16.1 lo
  firmaba ad-hoc porque sale sin firma, y `codesign` lo rompía
  (`Segmentation fault: 11` al probarlo). Lo encontró la prueba nueva en
  Mac Intel. En Apple Silicon todo sigue igual: el binario trae firma
  ad-hoc.
- La prueba de instalar encima de la versión anterior cubre ahora las 6
  plataformas con instalador: Linux x64 y ARM64, macOS ARM64 e Intel, y
  Windows x64 y ARM64. Corre en el CI de cada cambio y en el workflow de
  release antes de publicar.

### Sitio

- Después de cada despliegue, el workflow purga la caché de Cloudflare
  (con `CLOUDFLARE_API_TOKEN` y `CLOUDFLARE_ZONE_ID`) y muestra la
  respuesta de la API.

## 6.17.0 — 2026-12-07

<!-- web
change | Versiones definitivas | Sin betas: cada versión sale como Latest solo si pasa el CI completo, make release-check, Fuzz Lab de 30 minutos con 0 fallas y la prueba de instalar encima de la anterior en macOS, Linux y Windows. | Final releases only | No more betas: every version ships as Latest only after full CI, make release-check, a 30-minute Fuzz Lab run with 0 failures and an upgrade-over-previous install test on macOS, Linux and Windows.
change | WebAssembly experimental | --target wasm, --wasm, --npm y bindgen wasm: salen marcados como experimentales en cforge --help y en la documentación. | WebAssembly marked experimental | --target wasm, --wasm, --npm and bindgen wasm: are labeled experimental in cforge --help and in the docs.
-->

Primera versión con el proceso nuevo: sin betas. Se publica como Latest.

### Cómo se publica

- Cada versión sale como **Latest** solo si pasa todo:
  1. CI completo en verde en el commit de la versión y `make release-check`.
  2. Fuzz Lab de 30 minutos con 0 fallas; el reporte se guarda en
     `docs/fuzz/VERSIÓN.md`.
  3. Actualizar encima de la versión publicada anterior con el instalador
     oficial en macOS (Apple Silicon), Linux y Windows.
  Si algo falla, el workflow no publica.
- El workflow de release lo comprueba todo antes de publicar:
  - `validate-version` revisa el reporte de Fuzz Lab.
  - `ci-verde` espera a los demás workflows del commit.
  - `verify-linux`, `verify-macos` y `verify-windows` instalan la Latest
    publicada y luego la nueva encima (`tests/instalar/actualizar.sh` y
    `actualizar.ps1`).
- El workflow marca el release como Latest solo, sin pasos a mano.
- Al publicar, el mismo workflow pone `VERSION_ESTABLE`, el README y el
  sitio en la versión publicada. La extensión de VS Code sale con la misma
  versión, como versión normal.
- La prueba de actualizar encima también corre en el CI de cada cambio
  (Linux, Windows x64 y macOS ARM64).
- Proceso completo: `docs/fuzz/README.md`.

### Experimental

- WebAssembly sale dentro de la versión, pero marcado como
  **experimental** en `cforge --help`, en `docs/SPEC.md`, en el README y en
  `capabilities.json`. Incluye `--target wasm`, `--wasm`, `--npm`, las
  `#[Exportar]` desde JavaScript y `bindgen wasm:`.
- Motivo: el código corre 3–28× más lento que Rust wasm, cada llamada
  desde JavaScript cuesta ~0,6 µs y no hay hilos reales.

## 6.16.1 beta — 2026-12-07

<!-- web
fix | Instalador de macOS | Al actualizar, install.sh copia el binario a un archivo temporal y lo reemplaza con mv; además comprueba la firma con codesign. | macOS installer | When upgrading, install.sh copies the binary to a temporary file and replaces it with mv; it also checks the signature with codesign.
-->

Versión preliminar. La versión estable pasa a ser la **6.11.5** (antes
6.10.1): ya trae `cforge nuevo` y pasó Fuzz Lab (6.11.4: 138 rondas y
6.11.5: 132 rondas de 30 minutos, 0 fallas).

### Instalador de macOS

- Al actualizar sobre una versión anterior en macOS ARM64, el binario nuevo
  moría con `Killed: 9` y el instalador decía "el binario instalado no
  arranca". `install.sh` copiaba el binario encima del archivo anterior y
  macOS seguía usando la firma guardada del archivo ya ejecutado.
- Ahora copia el binario a un archivo temporal en la misma carpeta
  (`.cforge.nuevo.PID`) y lo reemplaza con `mv`: el archivo instalado es
  siempre uno nuevo.
- En macOS comprueba la firma con `codesign -v` antes de instalar; si no es
  válida, lo firma ad-hoc. Los binarios publicados ya traen firma ad-hoc
  (la verifica el job `verify-macos` de cada release).
- CI (Apple Silicon): instala la 6.10.1 publicada, la ejecuta, instala
  encima la versión del commit con el mismo `install.sh` y comprueba
  `codesign -v` y `cforge --version`.

## 6.16.0 beta — 2026-12-07

<!-- web
new | C-Forge desde JavaScript y TypeScript | cforge build --wasm y --npm: las funciones #[Exportar] se llaman desde JS con sus tipos (string, number, boolean, Uint8Array), con index.d.mts generado y errores como ErrorCForge. | C-Forge from JavaScript and TypeScript | cforge build --wasm and --npm: #[Exportar] functions are called from JS with their types (string, number, boolean, Uint8Array), with a generated index.d.mts and errors as ErrorCForge.
perf | intentar más rápido | Entrar y salir de intentar ya no reserva memoria: 54 → 34 ns en nativo y 518 → 316 ns en WebAssembly. | Faster intentar (try) | Entering and leaving a try block no longer allocates: 54 → 34 ns native and 518 → 316 ns in WebAssembly.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

### C-Forge desde JavaScript y TypeScript

- `cforge build lib.cfv --wasm` (igual que `--target wasm`): las funciones
  `#[Exportar]` del archivo principal quedan como métodos de lo que devuelve
  `iniciar()`, con sus tipos. Antes solo existía `llamar(nombre, entero)`,
  con un único argumento entero.
- Tipos: `texto` ↔ `string` (UTF-8), `bytes` ↔ `Uint8Array` (también acepta
  `ArrayBuffer` y `number[]`), `entero` ↔ `number` o `bigint` (hasta 62
  bits), `numero` ↔ `number`, `booleano` ↔ `boolean`, sin resultado →
  `undefined`.
- Errores: `lanzar` y los errores del lenguaje (índice inválido, división
  por cero, tipos) llegan a JavaScript como `ErrorCForge` con el mismo
  mensaje. Un argumento de tipo equivocado da `TypeError` o `RangeError`
  antes de entrar a C-Forge.
- Los textos y bytes se copian a valores del lenguaje al entrar y el
  resultado se copia al salir, así el recolector funciona igual: 1 000 000
  de llamadas con textos nuevos dejan la memoria del módulo en 76 MB, sin
  crecer.
- `cforge build lib.cfv --npm -o mi-paquete`: paquete npm con el `.wasm`,
  `index.mjs` (el cargador), `index.d.mts` (tipos generados de las
  funciones exportadas) y `package.json` (`"type": "module"`, `exports` con
  tipos; no se pisa si ya existe). Funciona en Node.js y en el navegador.
- `--wasm` deja también `app.d.mts`, que es el archivo que TypeScript busca
  para `app.mjs` (el `app.d.ts` de siempre se mantiene).
- Ejemplos en TypeScript para Node.js y para el navegador
  (`ejemplos/typescript`), comprobados con `tsc --strict`.
- Límites: una llamada a la vez (una externa de JavaScript no puede volver
  a llamar a una exportada mientras corre otra) y solo las `#[Exportar]`
  del archivo principal.

### Pruebas

- `tests/js`: 56 casos de lo que cruza la frontera (textos con emoji y NUL,
  textos de 1,2 MB, bytes 0–255, vacíos y de 3 MiB, enteros, `NaN`,
  `Infinity`, booleanos, errores, tipos equivocados, una externa de
  JavaScript dentro de una exportada y 300 000 llamadas con basura). Corren
  en Node.js (`make wasm-check`, dentro de `release-check`) y en Chromium
  (Playwright, CI). También se instala el paquete con npm y se comprueba
  que `tsc` rechace un argumento de tipo equivocado.

### Rendimiento

- `intentar` ya no reserva memoria por cada bloque: el manejador va en tres
  casillas del vector de manejadores. Entrar y salir de `intentar`: 54 →
  34 ns en nativo y 518 → 316 ns en WebAssembly.
- `benchmarks/wasm_js`: la misma función en C-Forge wasm, JavaScript puro y
  Rust wasm, llamada desde Node.js (CI, ms, menos es mejor):

  | Caso | C-Forge wasm | JavaScript | Rust wasm |
  |---|---:|---:|---:|
  | fib(27) | 5.5 | 1.9 | 0.7 |
  | primos(100000) | 26.2 | 4.8 | 5.5 |
  | adler (1 MiB de bytes) | 106.5 | 3.2 | 3.8 |
  | sumar × 100000 llamadas | 65.7 | 0.5 | 5.9 |

  C-Forge wasm es más lento que JavaScript y que Rust en todos los casos
  (3–8× de Rust con enteros, 28× recorriendo bytes). Cada llamada desde
  JavaScript cuesta ~0,6 µs.

## 6.15.0 beta — 2026-12-07

<!-- web
new | Más plataformas para bibliotecas | Bibliotecas .dll para Windows ARM64 y .dylib para Mac Intel, probadas en CI con hilos y el recolector. El instalador detecta Rosetta y la arquitectura real. | More library platforms | Shared libraries as .dll for Windows ARM64 and .dylib for Intel Macs, tested in CI with threads and the garbage collector. The installer detects Rosetta and the real architecture.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

### Bibliotecas para Windows ARM64 y macOS Intel

- `cforge build lib.cfv --lib -o lib.dll --target windows-arm64`: `.dll`
  ARM64 (PE `ARM64`, reubicable, con la tabla de exportaciones). Usa la
  misma envoltura AAPCS64 que la `.dylib` de Apple Silicon; la clave de
  cada hilo es su TEB (`x18`).
- `cforge build lib.cfv --lib -o libx.dylib --target macos`: `.dylib`
  x86-64 (Mac Intel), relativa a rip y con la misma envoltura System V que
  la `.so`; la clave de cada hilo es su `pthread_t` (`gs:[0]`). Como la de
  ARM64, empieza en la dirección 0 y dyld reubica sus punteros de datos
  (876 en la biblioteca de prueba).
- Sin `--target`, `.dll` y `.dylib` salen para el equipo si es de ese
  sistema (antes, siempre x64 y ARM64).
- El compilador para Mac Intel y para Windows ARM64 ya existía (se publica
  en cada versión y se prueba en un Mac Intel y en un Windows 11 ARM
  reales). Ahora el CI también prueba sus bibliotecas:
  - Mac Intel: desde C y Python, con el recolector en estrés, y los
    16 hilos × 100 000 llamadas con TSan.
  - Windows ARM64: desde Python (ctypes, también reubicada) y 16 hilos de
    Python llamando a la vez (`tests/interop/hilos/hilos.py`).

### `archivo_estado` y `ejecutar_capturar` en macOS

- Con `stat` (`stat$INODE64` en Intel) y `fork` + `execve` de libSystem.
  `tests/cfv/63_archivo_estado.cfv` corre también en macOS.

### Instalador

- `install.sh`: en una terminal de Apple Silicon emulada con Rosetta
  (`uname -m` dice `x86_64`), instala el binario ARM64 nativo.
- `install.ps1`: en Windows ARM64 con PowerShell emulada como x64, instala
  el binario ARM64 (pregunta la arquitectura del sistema).
- Los dos aceptan `CFORGE_ARCH` para elegirla a mano.
- c-forge.org/instalar marca la descarga del equipo que visita (sistema y
  arquitectura: `userAgentData` o, en un Mac sin eso, la GPU).

### Corrección

- Con varios hilos, buscar el registro del hilo que corre recorría la lista
  de hilos sin cerrojo; si otro hilo se anotaba justo entonces, la lista
  podía cambiar de lugar y la búsqueda fallar (el hilo usaba por un momento
  el estado del hilo principal). Pasó una vez en el CI de esta versión,
  con 16 hilos entrando a una `.so` a la vez ("la lista está vacía"); no se
  pudo repetir en 300 corridas locales. Ahora se busca en el índice de bases
  de la 6.13, que solo crece y se lee sin cerrojo.

### Pruebas

- `tests/nativo/ejemplos.sh` detenía todos los `cforge-run-*` del equipo
  (también los de otro cforge que corría al mismo tiempo, como Fuzz Lab);
  ahora solo los que lanzó.
- `tests/cfv/61_servidor_hilos.cfv` prueba otro puerto si el elegido al
  azar está ocupado (falló una vez en `make release-check`).

## 6.14.0 beta — 2026-12-07

<!-- web
perf | Memoria por hilo (de la 6.13, que no llegó a publicarse) | Cada hilo reserva bloques chicos desde su propia caché: con 16 hilos el benchmark de memoria baja de 1504–2541 ms a 688–782 ms. | Per-thread memory (from 6.13, which was never published) | Each thread allocates small blocks from its own cache: with 16 threads the memory benchmark drops from 1504–2541 ms to 688–782 ms.
new | Bibliotecas .so con ASLR | Las bibliotecas de Linux se generan como código independiente de la posición (PIE) y se cargan en cualquier dirección. | Position-independent .so libraries | Linux shared libraries are built as position-independent code and load at any address.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

### `.so` reubicable (PIE, ASLR)

- La `.so` de `cforge build --lib` se armaba en una dirección fija
  (0x20000000 + 16 MiB según el nombre): si esa zona ya estaba ocupada en
  el proceso, la biblioteca no podía cargarse ("no pudo cargarse en su
  dirección"); pasaba a veces en el CI. Ahora es reubicable, como la `.dll`:
  - empieza en la dirección 0 (el cargador la pone donde quiera: ASLR);
  - el código es relativo a rip;
  - cada puntero absoluto de los datos lleva una reubicación
    `R_X86_64_RELATIVE` (879 en la biblioteca de prueba `mate`);
  - sin `TEXTREL`: el código no se modifica al cargarla.
- `CFORGE_BASE_SO=dirección` al compilar sigue armando la `.so` como antes,
  en esa dirección fija.
- Prueba nueva: dos procesos cargan la misma `.so` en direcciones distintas
  (`sumar()` en `0x7f49dc2937f0` y en `0x7f8d7ec937f0`).
- Rendimiento igual que con la dirección fija (1 hilo × 300 000
  iteraciones de `tests/interop/hilos`: 0,31–0,43 s fija, 0,32–0,34 s PIE).

## 6.13.0 beta — 2026-12-07

<!-- web
estado | no publicada
perf | Memoria por hilo | Cada hilo reserva bloques chicos desde su propia caché: con 16 hilos el benchmark de memoria baja de 1504–2541 ms a 688–782 ms. | Per-thread memory | Each thread allocates small blocks from its own cache: with 16 threads the memory benchmark drops from 1504–2541 ms to 688–782 ms.
-->

> Esta versión no llegó a publicarse: el job de macOS del workflow de release
> quedó sin runner y se canceló. Sus cambios salieron en la 6.14.0.

Versión preliminar. La versión estable sigue siendo la 6.10.1.

### Memoria por hilo

- Con hilos (`hilo()`, `tarea()` o una biblioteca usada desde varios hilos
  del sistema), cada reserva tomaba el cerrojo del asignador. Ahora cada
  hilo tiene su propio caché de bloques chicos (hasta 128 bytes: textos
  cortos, listas y mapas chicos, cajas): reserva sin cerrojo y solo lo toma
  para llenar el caché de a 32 bloques (de la lista libre o del final de la
  arena, sin pasar por el camino completo bloque a bloque).
- Los cachés se vacían en cada recolección (el mundo detenido): sus bloques
  no tienen marca y el barrido los devuelve a las listas libres. El
  recolector no recorre los cachés.
- El registro de cada hilo se encuentra por un índice de bases de pila (sin
  recorrer la lista de hilos).
- Un programa sin hilos no lleva este código (se llama por puntero desde
  el primer hilo): "Hola desde C-Forge" con `--release` sigue en 33 944
  bytes.

### Rendimiento (equipo de 2 núcleos, 5 corridas)

`benchmarks/09_memoria_hilos.cfv` (cada hilo, 200 000 iteraciones con un
texto, una lista y un mapa chicos):

| Hilos | 6.12.0 | 6.13.0 |
|---|---|---|
| 1 | 37–49 ms | 39–40 ms |
| 4 | 377–642 ms | 198–208 ms |
| 16 | 1504–2541 ms | 688–782 ms |

Biblioteca `.so` (`tests/interop/hilos`, 100 000 iteraciones por hilo):

| Hilos | 6.12.0 | 6.13.0 |
|---|---|---|
| 1 | 0,11–0,12 s | 0,10–0,11 s |
| 4 | 1,5–2,0 s | 0,82–1,40 s |
| 16 | 6,2–6,4 s | 3,8–4,9 s |

Con el recolector en modo estrés, la misma prueba: 6 504 800 llamadas,
5708 recolecciones, 0 errores; con TSan en el lado C, 0 avisos.

Con 16 hilos en 2 núcleos sigue habiendo espera: el barrido de la
recolección es uno solo para todo el montón y se hace de a trozos con el
cerrojo (lo hace el hilo que recarga su caché).

## 6.12.0 beta — 2026-12-07

<!-- web
new | Bibliotecas sin bloqueo global | Las bibliotecas generadas con --lib usan un contexto por hilo: 16 hilos × 100 000 llamadas en 6,2–6,4 s (antes 36–40 s) y sin errores. | Libraries without a global lock | Libraries built with --lib use a per-thread context: 16 threads × 100,000 calls in 6.2–6.4 s (previously 36–40 s) with no errors.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

### Bibliotecas sin cerrojo global (`.so`, `.dll`, `.dylib`)

- Antes, todas las llamadas a una biblioteca hecha con `cforge build --lib`
  pasaban por un solo cerrojo y una sola pila: un hilo a la vez. Ahora cada
  hilo del sistema que entra recibe su propio contexto: una pila de 8 MiB,
  su error, su último resultado y su registro para el recolector. Varios
  hilos corren dentro de la biblioteca a la vez y, cuando están fuera, no
  frenan al recolector.
- La clave de cada hilo es la dirección de su bloque de hilo (`fs:[0]` en
  Linux, `gs:[0x30]` en Windows, `tpidrro_el0` en macOS). La primera
  llamada de un hilo lo da de alta (con un cerrojo solo para las altas);
  las demás lo encuentran en una tabla sin cerrojo.
- `nombre_error()` devuelve el error de la última llamada **de ese hilo**
  (antes era uno compartido: con varios hilos un hilo podía leer el error
  de otro).
- Llamadas anidadas (C → biblioteca → C → biblioteca), que antes se
  quedaban esperando su propio cerrojo, ahora funcionan.
- Verificador interno, siempre activo: comprueba en cada entrada que el
  contexto sea del hilo que llama y que ningún otro hilo esté dentro de él.
- Con `--lib`, `variable_entorno()` lee el entorno del proceso (antes una
  biblioteca no veía ninguna variable, tampoco `CFORGE_GC_ESTRES`).
- El archivo estático `.a` (Xcode, sin recolector) sigue con cerrojo.
- "Hola desde C-Forge" con `--release` en Linux x86-64: 33 840 → 33 944
  bytes (la lectura del entorno del proceso).

### Pruebas (`tests/interop/hilos/`)

16 hilos del sistema × 100 000 iteraciones (6 504 800 llamadas: textos,
listas, mapas, errores y una llamada anidada cada 1000), cada resultado y
cada error comprobados por el hilo que llamó:

| | Normal | Recolector en estrés | TSan (lado C) |
|---|---|---|---|
| Linux x86-64 `.so` | 0 errores · 139 recolecciones | 0 errores · 8757 recolecciones | 0 avisos |

En el CI también corre con la `.dll` (Windows x64, MinGW) y la `.dylib`
(macOS ARM64, con TSan).

### Rendimiento (equipo de 2 núcleos, la misma prueba sin llamadas anidadas)

| Hilos | 6.11.5 (cerrojo) | 6.12.0 (contexto por hilo) |
|---|---|---|
| 1 | 0,08 s | 0,11 s |
| 4 | 2,3–2,6 s y ~15 000 errores | 1,5–2,0 s y 0 errores |
| 16 | 36–40 s y ~62 000 errores | 6,2–6,4 s y 0 errores |

Los "errores" de la 6.11.5 son textos de error leídos de otro hilo. Con
un solo hilo la 6.12 es más lenta (~0,1 µs por llamada): al haber hilos
anotados, el asignador toma su cerrojo en cada reserva. Eso es lo que
cambia la 6.13 (memoria por hilo).

## 6.11.5 beta — 2026-12-07

<!-- web
estado | estable
fix | Tamaño real al compilar | cforge build muestra el tamaño real del ejecutable en KB decimales. | Real size after building | cforge build shows the real executable size in decimal KB.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

- `cforge build`: el tamaño del mensaje usa KB decimales (1 KB = 1000
  bytes), como los gestores de archivos y las tablas de este CHANGELOG.
  Antes usaba 1024 y "Hola desde C-Forge" (33 840 bytes) salía como
  `33,0 KB`; ahora sale `33,8 KB`. `--bytes` y `--json` siguen dando el
  número exacto.
- `tests/herramientas/prueba.sh` comprueba que el tamaño del mensaje
  corresponda al archivo.

## 6.11.4 beta — 2026-12-07

<!-- web
fix | Prueba de crypto estable | crypto_cerrar con el orden de argumentos anterior avisa de forma consistente. | Stable crypto test | crypto_cerrar with the previous argument order now warns consistently.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

- `crypto_cerrar(texto, clave)`: el aviso que detecta el orden anterior
  (clave cruda de `crypto_clave()` como primer argumento) no reconocía
  alrededor de 4 de cada 1000 claves (las que no tenían bytes de control).
  Ahora también revisa que el texto no sea UTF-8 válido: 0 de 20 000 claves
  sin reconocer, y un texto normal de 32 bytes con tildes sigue sin
  confundirse con una clave.
- Eso hacía que `tests/cfv/62_crypto_orden.cfv` fallara a veces (falló una
  vez en el CI de `main` con la 6.11.3). La prueba ahora revisa 2000 claves
  y un texto con tildes.

## 6.11.3 beta — 2026-12-07

<!-- web
new | archivo_estado y ejecutar_capturar | Leer modo, dueño, tamaño y fecha de un archivo, y ejecutar un programa capturando su salida sin pasar por la shell. | archivo_estado and ejecutar_capturar | Read a file's mode, owner, size and date, and run a program capturing its output without going through the shell.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

- `archivo_estado(ruta)`: devuelve `{modo, uid, gid, tamano, modificado,
  tipo}` (`tipo`: `"archivo"`, `"carpeta"`, `"enlace"` u `"otro"`) o `nulo`
  si la ruta no existe. Sigue enlaces, como `stat`.
- `ejecutar_capturar(programa, argumentos)`: ejecuta un programa sin pasar
  por una shell (busca en `PATH` si el nombre no tiene `/`) y devuelve
  `{codigo, salida}` con la salida estándar y de errores juntas. Si el
  programa no se encuentra, lanza un error.
- Las dos están en Linux x86-64 y ARM64. En macOS y Windows todavía no:
  `archivo_estado` devuelve `nulo` y `ejecutar_capturar` lanza un error.
- Prueba nueva `tests/cfv/63_archivo_estado.cfv` (también con el recolector
  en modo estrés).
- Extensión de VS Code: la 6.11.2 se publicó sola como preliminar, pero el
  paso que comprueba el Marketplace la marcó como fallida porque
  `vsce show` no lista las versiones preliminares. Ahora la comprobación usa
  la API pública del Marketplace con todas las versiones.

## 6.11.2 beta — 2026-12-07

<!-- web
new | cforge nuevo | cforge nuevo nombre crea un proyecto (alias en español de cforge new). Ejecutables --release más chicos. | cforge nuevo | cforge nuevo name creates a project (Spanish alias of cforge new). Smaller --release executables.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

- `cforge nuevo nombre`: alias en español de `cforge new` y `cforge init`
  (crea el mismo proyecto).
- `cforge build` muestra `✓ saludo · 33,0 KB · nativo` (con `--target`, la
  plataforma: `Windows x86-64`, `macOS ARM64`…). `--bytes` da el formato
  anterior `✓ saludo (33840 bytes)` y `--json`,
  `{"salida", "bytes", "tipo"}`.
- Ejecutables `--release` más chicos. Un programa ya no lleva:
  - el formateo de números, listas y mapas si solo muestra textos
    (`mostrar` de un texto usa `mostrar_texto`, y los errores del runtime
    ya no pasan por `lanzar`);
  - la cobertura, el repl ni el recolector con hilos si no los usa (se
    llaman por puntero).
- "Hola desde C-Forge" con `--release`, antes → después:
  - Linux x86-64: 51 424 → 33 840 bytes (−34,2 %)
  - Linux ARM64: 67 808 → 46 128 bytes (−32,0 %)
  - Windows x86-64: 53 248 → 34 816 bytes (−34,6 %)
  - Windows ARM64: 67 072 → 46 080 bytes (−31,3 %)
  - macOS x86-64: 53 360 → 36 976 bytes (−30,7 %)
  - macOS ARM64: 82 995 → 66 387 bytes (−20,0 %)
  - Rendimiento sin cambios medibles en `benchmarks/` (diferencias dentro
    del ruido).
- `herramientas/videos/grabar.sh`: graba la terminal real (VHS o
  asciinema) para los videos.
- Extensión de VS Code: la publicación automática de la 6.11.1 se detuvo en
  la prueba (no publicó nada): la prueba aceptaba los fragmentos antes de que
  respondiera el servidor de lenguaje. Ahora espera la respuesta del servidor.
- Pruebas: `cforge nuevo` = `cforge new`, formato del mensaje, `--bytes`,
  `--json` y un límite de 34 816 bytes para "hola" en Linux x86-64.

## 6.11.1 beta — 2026-12-07

<!-- web
new | cforge vocabulario | Lista las palabras clave en español e inglés. La extensión de VS Code se publica sola con cada versión. | cforge vocabulary | Lists keywords in Spanish and English. The VS Code extension is published automatically with every version.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

- `cforge vocabulario` (o `vocabulary`): palabras clave en español e
  inglés, tipos, funciones del runtime y funciones de cada módulo de la
  biblioteca estándar, en JSON. El compilador usa las mismas tablas para
  traducir el inglés y leer los tipos, y `cforge lsp` las usa para
  autocompletar (antes solo ofrecía palabras clave en español).
- Extensión de VS Code: la gramática de colores se genera con
  `cforge vocabulario`, así que lo nuevo del lenguaje aparece sin editarla a
  mano. La CI falla si la gramática guardada no coincide con el compilador.
- La extensión se publica sola en el Marketplace con cada release (beta →
  versión preliminar, estable → versión normal), con la misma versión que
  C-Forge y sin tokens (Trusted Publishing). Antes de publicar se empaqueta
  y se prueba en un VS Code real; si algo falla, no se publica.

## 6.11.0 beta — 2026-12-07

<!-- web
change | Orden de argumentos en crypto | crypto_cerrar(texto, clave) y crypto_abrir(texto, clave): el texto va primero, como en el resto de la biblioteca. | Crypto argument order | crypto_cerrar(text, key) and crypto_abrir(text, key): the text comes first, as in the rest of the library.
-->

Versión preliminar. La versión estable sigue siendo la 6.10.1.

- **Cambio incompatible:** `crypto_cerrar(texto, clave)` y
  `crypto_abrir(caja, clave)`. Antes el orden era (clave, texto) y
  (clave, caja). Ahora va primero el dato y después la clave.
  - `crypto_abrir` también acepta el orden anterior: Poly1305 verifica la
    caja, así que nunca devuelve un texto equivocado.
  - `crypto_cerrar` con el orden anterior no siempre se puede detectar. Si
    el primer argumento es una clave de `crypto_clave()`, da un error que
    explica el orden. Con una clave escrita como texto no se detecta:
    revisa tus llamadas a `crypto_cerrar`.
  - Las cajas ya guardadas no cambian y se abren igual.
- Revisado: los textos guardan su largo y no se cortan en un byte 0x00
  (largo, `==`, `+`, `subtexto`, hash, HMAC, archivos y `mostrar`). Al
  pasar un texto a C se agrega un 0x00 al final. Ninguna versión estaba
  afectada.
- Nueva prueba `tests/cfv/62_crypto_orden.cfv` (orden nuevo, orden
  anterior, clave cruda, clave equivocada y textos con 0x00).
- Rendimiento: `crypto_cerrar` + `crypto_abrir` × 200 000 tarda lo mismo
  que en la 6.10.1 (6,3 s frente a 6,4 s, Linux x86-64).

## 6.10.1 — 2026-12-06

Servidor web con varios hilos.

- `servidor_http_compartir(id)` (y `web_compartir` en `web`): otro
  servidor sobre el mismo puerto, uno por hilo; el sistema reparte las
  conexiones. Nueva prueba `tests/cfv/61_servidor_hilos.cfv`.
- Argon2id guarda su matriz fuera del montón y la devuelve al sistema al
  terminar; además deja recolectar durante el cálculo. Con 8 hilos
  verificando contraseñas a la vez la memoria pasaba de ~5 MB a ~159 MB y
  no bajaba; ahora queda en ~5 MB.
- Encontrado con la prueba de la plataforma de informes (50 usuarios
  durante 10 minutos detrás de HTTPS): la memoria del servidor bajó de
  793 MB a 22 MB.

## 6.10.0 — 2026-12-06

Recolector con varios hilos.

- Con hilos de `hilo()`/`tarea()` el recolector ya funciona (antes se
  apagaba mientras hubiera hilos y la memoria crecía sin parar). Detiene a
  todos los hilos de forma cooperativa: cada uno se detiene en un punto
  seguro (al reservar memoria o al esperar un cerrojo) o cuenta como
  detenido mientras espera al sistema (`dormir`, `esperar`, futex, red,
  entrada). Se recorre la pila y los registros de cada hilo.
- Medido (Linux x64, 4 hilos reservando textos, listas y mapas):
  memoria máxima de 597 888 KB a 13 660 KB; en una prueba de 40 s
  (4 hilos × 30 000 vueltas) la memoria queda fija en ~12 MB.
- Las pilas de los hilos terminados se reusan.
- Nueva prueba `tests/cfv/60_recolector_hilos.cfv` (también en ARM64 y
  RISC-V).
- Límites honestos: la recolección detiene a todos los hilos (no es
  concurrente); un hilo en un ciclo largo que no reserva ni espera la
  retrasa: tras 100 ms se deja para después. Con hilos solo hay
  recolecciones completas (sin generaciones). Las bibliotecas
  (`.so`/`.dll`/`.dylib`) siguen con un cerrojo global (6.11).

## 6.9.2 — 2026-12-06

Recolector más robusto.

- Las anotaciones de la barrera de escritura se recorren por tramos, dentro
  de una misma región de memoria (arena o bloque grande).
- Encontrado por Fuzz Lab sobre la 6.9.0.

## 6.9.1 — 2026-12-06

`.dll` reubicable (ASLR).

- El código de la `.dll` es independiente de la posición: cada dirección
  de datos, globales, código o IAT se escribe relativa a `rip` (antes,
  absoluta de 32 bits). La `.dll` trae `.reloc` (`DIR64` para los punteros
  de los datos), `DYNAMIC_BASE | HIGH_ENTROPY_VA` y una dirección preferida
  por encima de 4 GiB.
- Probado en Windows: con la dirección preferida ocupada a propósito,
  Windows la carga en otra y todo funciona (también con el recolector en
  modo estrés). En Linux, la prueba de interoperabilidad compila el mismo
  código relativo a `rip` en una `.so` cargada por encima de 4 GiB.
- Si queda una dirección absoluta en código relativo a `rip`, el
  compilador se detiene con un error (no genera una `.dll` rota).
- Límite honesto: la `.so` de Linux sigue en una dirección fija.

## 6.9.0 — 2026-12-06

Bibliotecas `.dll` y `.dylib`.

- `cforge build lib.cfv --lib -o mate.dll` (Windows x64): PE con
  `IMAGE_FILE_DLL`, tabla de exportaciones ordenada y sin `DllMain`; además
  de `mate.h` escribe `mate.def` (`lib /def:mate.def` crea la `.lib` de
  MSVC). La envoltura usa la convención de Windows (argumentos por posición,
  `rsi`, `rdi` y `xmm6-15` conservados) y, mientras corre, el TEB apunta a
  la pila propia de la biblioteca.
- `cforge build lib.cfv --lib -o libmate.dylib` (macOS ARM64): `MH_DYLIB`
  reubicable con `LC_ID_DYLIB` (`@rpath/libmate.dylib`), trie de
  exportaciones, símbolos externos y firma ad hoc. A diferencia de la `.a`
  para Xcode, trae recolector y errores (`mate_error()`).
- Se compilan desde cualquier sistema. Probadas en el CI: la `.dll` en
  Windows desde Python (ctypes) y C (MinGW), y la `.dylib` en un Mac ARM64
  desde C (clang) y Python, ambas también con el recolector en modo estrés.
- Límites honestos: la `.dll` se carga en una dirección fija (si está
  ocupada, Windows no la carga; se elige otra con `CFORGE_BASE_SO`); no hay
  `.dll` para Windows ARM64 ni `.dylib` para macOS x86-64; las llamadas a la
  biblioteca se serializan con un cerrojo.

## 6.8.1 — 2026-12-06

Recolector y lectura de campos más rápidos con objetos chicos.

- El marcado rápido del recolector (ensamblador x86-64) reconoce los
  objetos chicos como reconoce las listas de un bloque: los recorre sin
  volver al ciclo general. Crear un árbol de 2 millones de estructuras
  pasaba 38 ms recolectando (listas, 27 ms); ahora 30 ms (listas, 29 ms).
- Leer un campo que declara una sola estructura usa su desplazamiento
  fijo, sin leer la celda del sitio (dentro y fuera de modo turbo).
- Medido en la misma máquina: árbol binario con `estructura`, igual que
  con listas (mediana 0,117 s contra 0,117 s; Rust, 0,103 s).
- Límites honestos: leer un campo cuesta ~1,1 veces lo que leer de una
  lista; las estructuras de 3 o 4 campos siguen en dos bloques; las
  funciones turbo no escriben campos (son puras: si algo se sale de i64 se
  repiten con la forma normal, y una escritura ya hecha se repetiría).

## 6.8.0 — 2026-12-06

Objetos chicos en un solo bloque y escritura de campos en línea.

- Objeto chico: una estructura de hasta 2 campos (o una instancia de clase
  que suele terminar con hasta 3 claves) vive en el mismo bloque que su
  caja, `[3][caja + 16][vivos][forma | 3][v0][v1][v2]`, 56 bytes como una
  lista junta. Al ganar una 4.ª clave, al quitar una o al separarse pasa a
  un bloque propio (`map_promover`); la caja apunta al nuevo y el viejo
  queda como reenvío (`map_real`).
- El recolector recorre un objeto chico como una lista de un bloque: solo
  sus valores, sin pasar por el camino lento.
- Clases con constructor: el objeto sale con `__clase` ya puesta
  (`dyn_instancia`); la clase aprende cuántas claves suele tener.
- `objeto.campo = v` en x86-64: caché por sitio (forma antes, desplazamiento
  y forma después); los valores que no son punteros se escriben en línea.
- Leer campos fuera de funciones turbo: la celda del sitio se compara con
  direcciones absolutas y sin el bit de objeto chico.
- Turbo: `x.campo == nulo` cuenta como guarda simple, y la recursión con
  acumulador y el caso base en línea funcionan con estructuras.
- Frente a la 6.7.0, en la misma máquina: árbol binario con `estructura`,
  0,24 → 0,11 s (Rust, 0,10 s; listas, 0,10 s); crear 1 millón de
  instancias de una clase con constructor, 128 → 44 ms (listas, 57 ms);
  leer 10 millones de campos fuera de turbo, 76 → 32 ms (listas, 32 ms).
- Límite honesto: el árbol con `estructura` queda ~1,1 veces lo que tarda
  en Rust; en funciones turbo, leer un campo cuesta ~1,15 veces lo que
  leer de una lista. Las estructuras de 3 o 4 campos siguen en dos bloques.

## 6.7.0 — 2026-12-06

Campos optimizados por el compilador.

- Una `estructura` sin constructor ni valores por defecto (de 1 a 4 campos)
  se arma de una vez: la primera instancia anota su forma en una celda de la
  clase y las siguientes salen como objeto compacto sin pasar por el mapa
  (`dyn_estructura_n`).
- Modo turbo para estructuras (x86-64): `x.campo` (también encadenado) y
  `Clase(a, b)` ya no sacan a la función del modo turbo. La lectura compara
  la forma con la celda del sitio y lee el valor en línea; el objeto se
  reserva en línea (bloque y caja) con la forma de la clase.
- Frente a la 6.6.0, en la misma máquina: árbol binario con `estructura`,
  1,02 → 0,24 s; crear 2 millones de estructuras, 314 → 70 ms (listas,
  62 ms); leer `o.izq` 20 millones de veces, 320 → 262 ms (listas, 225 ms);
  crear 1 millón de estructuras en un ciclo, 167 → 54 ms (listas, 83 ms).
- Límite honesto: un árbol con `estructura` todavía tarda unas 2 veces lo
  que en Rust (con listas, menos que Rust): cada objeto son dos bloques
  (caja y valores). Fuera de funciones turbo, leer un campo cuesta 1,7
  veces lo que leer de una lista, y las clases con constructor siguen
  creándose 1,5 veces más lento que una lista.

## 6.6.0 — 2026-12-06

Objetos en un solo bloque.

- Un mapa con forma de hasta 5 claves (una clase o estructura de hasta 4
  campos más `__clase`, un registro JSON chico) guarda sus valores en su
  propio bloque: `[vivos][forma | 1][v0..v4]`, 56 bytes en un bloque de 64.
  Leer un campo es caja → bloque → valor; sin hash (claves ≤ 5: por puntero
  y después por contenido). Con la 6.ª clave, al quitar una o al separarse,
  el bloque pasa en el sitio al formato de 7 palabras (`map_expandir`).
- El hash de una clave nueva solo se calcula si hay que crear su forma.
- Frente a la 6.4.2, en la misma máquina: crear 1 millón de objetos,
  846 → 149 ms; leer 10 millones de campos, 578 → 78 ms; memoria de la
  prueba, 930 → 194 MB; recorrer un árbol de 2 millones de nodos,
  2.759 → 310 ms; árbol binario con `estructura`, 5,2 → 0,88 s.
- Límite honesto: las clases y estructuras siguen siendo entre 1,5 y 3
  veces más lentas que las listas.
- gdb y lldb (también en la extensión de VS Code) muestran los objetos
  compactos.
- Recolector: con hilos activos, todas las recolecciones son completas (las
  menores dependen de anotaciones que los hilos comparten). Sin hilos, las
  pausas cortas de la 6.2 no cambian.
- Hilos en ARM (Apple Silicon, Windows ARM64, Linux ARM64) y RISC-V: los
  cerrojos del asignador, de los mutex/canales y del registro de hilos se
  sueltan con un intercambio (semántica de liberación). Verificado con 160
  corridas seguidas en Apple Silicon.
- CI de macOS: una prueba que falla muestra su código de salida y, si
  terminó por una señal, la traza de lldb.
- `tests/cfv/59_mapas_forma.cfv`: valores nuevos en objetos viejos (barrera
  del recolector), 6.ª clave, quitar y claves dinámicas en compactos.

## 6.5.0 — 2026-12-05

Mapas con formas compartidas.

- Los mapas con las mismas claves agregadas en el mismo orden (las
  instancias de una clase o estructura, los registros JSON) comparten una
  **forma**: claves, hashes y ranuras; cada mapa guarda solo sus valores
  (como las "hidden classes" de V8). Agregar una clave pasa a la forma hija;
  quitar una, pasar de 16 claves o de 16 hijas por forma separa el mapa en
  una copia propia. Las formas viven fuera del montículo (hasta 50 000).
- Con un literal como clave, buscar es comparar punteros (sin hash), y
  `valor.campo` tiene un camino directo.
- Medido en la misma máquina (1 millón de objetos de 2 campos): crear,
  1.042 → 254 ms; leer 10 millones de campos, 863 → 166 ms; memoria por
  objeto, ~860 → ~190 bytes. Árbol binario con `estructura`: 5,2 → 1,0 s.
- Límite honesto: las clases y estructuras siguen siendo unas 5 veces más
  lentas que las listas; el siguiente paso es un objeto en un solo bloque y
  caché por sitio de acceso.
- La semántica no cambia (`tests/cfv/59_mapas_forma.cfv` pasa también con
  la 6.4.3, en los cuatro modos del recolector).

## 6.4.3 — 2026-12-05

Textos más compactos.

- La cabecera de los textos de un solo bloque (caja + texto + bytes) pasa
  de 48 a 40 bytes: sin la palabra "propio", que se deduce de que los bytes
  empiecen justo después de la cabecera (`str_propio`). Un texto de hasta
  15 bytes ocupa un bloque de 64 bytes en vez de 128.
- Prueba de textos (misma máquina): 41 → 34 ms; Rust, 39 ms. Árboles y
  mapas sin cambios.
- `bytes_fijar`, `bytes_crecer` y los demás cambios de bytes se conservan
  correctamente después de cada recolección (`tests/cfv/58_textos_bytes.cfv`).
- Un texto literal ya no se puede modificar en el sitio: lo compartía todo
  el programa. `bytes_fijar`, `bytes_crecer` y `net_recibir_en` lo indican
  con un error; usa `bytes_ceros(n)`, `bytes_bufer(n)` o una copia.

## 6.4.2 — 2026-12-05

Pruebas para toda la biblioteca estándar.

- Los 485 módulos de `stdlib/` tienen prueba automática (480 directa; 5 a
  través de `cforge bindgen`, HTTPS o `mezcla`). Nuevas pruebas en
  `tests/bibliotecas/`: `auth`, `nlp`, `io`, `auditoria`, `numero`,
  `aleatorio`, `concurrencia`, `assets` y `sdl`, en modo normal y `--release`.
- **Cifra corregida**: la 6.3.0 decía que 125 módulos no tenían prueba. El
  conteo no consideraba las pruebas escritas en inglés (`import`); eran 14.
- `auth`: JWT compatible con el estándar (RFC 7519; probado contra tokens de
  Python en ambas direcciones), construido sobre `crypto` y `clave`;
  contraseñas con Argon2id (los hashes anteriores se siguen verificando);
  OAuth2 con parámetros codificados; `rate_limit` informa bien las
  solicitudes restantes; `sanitizar_input` escapa `&` correctamente.
- `nlp`: el vocabulario funciona (antes fallaba al crearlo); Levenshtein por
  caracteres UTF-8; `¡` y `¿` se separan al tokenizar; extracción de correos
  y números; negación a distancia en el sentimiento ("no es bueno").
- `io`: CSV según RFC 4180 (comas, comillas y saltos de línea en campos),
  líneas CRLF, JSON completo y barra de progreso acotada.
- `auditoria`: funciona (antes fallaba al registrar el primer evento); fechas
  ISO 8601, identificadores únicos, CSV seguro y rotación al máximo.
- `numero`: formato sin notación científica (`1234567.89`), moneda negativa
  `-$5.00`, CLP sin decimales, notación científica renormalizada y `-0xff`.
- `assets`: carga los archivos de verdad (antes la simulaba), parsea JSON,
  informa errores y no cuenta doble los registros repetidos.
- `sdl`: `sdl_barra` con máximo 0.

## 6.4.1 — 2026-12-05

Instalador sobrio.

- `install.sh` ya no dibuja el logo grande de C-FORGE, la mascota ni la
  demo tecleada. En una terminal muestra solo una línea de título, la barra
  de descarga, cada paso con ✅ o ❌ y un resumen final (tiempo, tamaño y
  SHA-256 verificado). Sin terminal (CI, logs) la salida no cambia.
- La descarga, la verificación SHA-256 y la instalación no cambian.

## 6.4.0 — 2026-12-05

Paquetes firmados y registro honesto.

- **`cforge pkg keygen`**: clave Ed25519 del publicador (PKCS#8 estándar;
  OpenSSL la lee). No sobrescribe una clave existente.
- **`cforge pkg build`**: `<nombre>-<versión>.tar.gz` reproducible (mismo
  contenido, mismos bytes) a partir de `cforge.toml`.
- **`cforge pkg sign`**: firma nombre + versión + SHA-256 y entrega la
  entrada lista para `registry/index.json`.
- **`cforge install nombre[@versión]`** (sin `CFORGE_REGISTRO`) y
  `cforge pkg install`: leen el índice (formato 2), descargan por HTTPS y,
  antes de extraer, verifican publicador activo, clave autorizada,
  revocaciones, tamaño, SHA-256 y firma Ed25519. Al extraer exigen rutas
  internas seguras y que el `cforge.toml` del paquete coincida. El proyecto
  guarda `pkg:nombre@versión` y su hash en `cforge.lock`.
- **Registro honesto**: `registry/index.json` queda vacío. Las 14 entradas
  anteriores eran de relleno: descargas inventadas, sin URL, sin hash y sin
  firma (`cforge install` las rechaza). Se quitan `herramientas/cfpkg.cfv`
  (v3.7, las mostraba) y la carpeta `paquetes/` que dejó.
- Prueba de punta a punta en `make release-check` con HTTPS real y 10
  rechazos (`tests/paquetes/firmados.sh`).

## 6.3.0 — 2026-12-05

Registro de paquetes.

- **`cforge publish`**: registra el paquete del proyecto en el registro
  (`CFORGE_REGISTRO`). Lee `[paquete] nombre`, `repo` y `descripcion` de
  `cforge.toml` (o el remoto `origin` de GitHub). Las versiones no se suben:
  son los tags del repositorio.
- **`cforge install nombre[@versión]`** (y `cforge add nombre`): resuelve el
  nombre en el registro a `usuario/repo@tag` y lo agrega con su candado
  (commit + sha256), como cualquier dependencia de GitHub.
- **Servidor del registro escrito en C-Forge** (`herramientas/registro/registro.cfv`):
  `GET /api/paquetes`, `/api/paquetes/<nombre>`, `/api/resolver/<nombre>` y
  `POST /api/publicar` (token opcional). Lee los tags con `git ls-remote`;
  probado contra GitHub real. Falta alojarlo en línea.
- Prueba de punta a punta en `make release-check` (`tests/paquetes/registro.sh`).
- Cifras honestas: la biblioteca estándar tiene 485 módulos que compilan;
  360 tienen prueba automática y 125 todavía no. La web decía 42.

## 6.2.0 — 2026-12-05

Recolector con generaciones: sin tirones.

- **Recolecciones menores**: lo que sobrevivió a una recolección queda
  marcado ("viejo") y la siguiente solo recorre lo nuevo. Con un mundo de
  200 000 objetos y basura en cada cuadro, las pausas bajan de ~40 ms a
  **0,01–0,3 ms** (mediana 0,03 ms). Las recolecciones completas siguen
  existiendo, pero son pocas.
- **Barrera de escritura**: guardar algo en una lista, un mapa o una celda
  ya existente lo anota para la próxima menor (en rangos: agregar a una
  lista es una sola anotación). Lo que estaba en la pila durante una
  recolección se vuelve a revisar en la siguiente.
- **Verificación**: con `CFORGE_GC_VERIFICAR=1` cada menor se compara con
  una completa y avisa si faltó una anotación; `make gc-check` corre la
  suite así, en estrés y sin generaciones. `CFORGE_GC_GENERACIONAL=0` las
  apaga.
- El runtime crece ~4 KB (x86-64) y ~8 KB (ARM64); en macOS ARM64 el
  "hola" en `--release` pasa de 66 KB a 83 KB (páginas de 16 KB).
- `recolector_ahora()` siempre hace una completa.
- Corrección: el búfer de `ordenar` ya no comparte espacio con la tabla de
  arenas del recolector.

## 6.1.7 — 2026-12-05

Control del recolector para juegos y tiempo real.

- `recolector_pausar()` / `recolector_reanudar()`: el recolector no limpia
  solo mientras está pausado (sin tirones en una partida o un cuadro
  crítico; la memoria crece).
- `recolector_ahora()`: limpia completo en el momento elegido (pantalla de
  carga, entre rondas), aunque esté pausado.
- `memoria_estadisticas()` mide las pausas: `pausa_maxima_us` y
  `pausa_total_us` (Linux; en macOS y Windows, 0 por ahora). Con 32 MB de
  objetos vivos, una pausa dura ~9–11 ms.
- Turbo: los largos de las listas que recibe una función se prueban en el
  registro del parámetro.

## 6.1.6 — 2026-12-03

Versión de rendimiento: decimales y ciclos.

- **Acumuladores en registros**: `l[i] = l[i] ± …` dentro de un ciclo, con
  `i` fijo, se hace en un registro y se guarda una vez al salir.
- Los ciclos con pocas vueltas sabidas (`mientras (j < 5)` tras `j = i + 1`
  en un ciclo desenrollado) se escriben sin saltos.
- Los largos de las listas que recibe una función sin llamadas se prueban
  una vez al entrar; los ciclos ya no los repiten.
- Con un decimal de por medio, `a / b` ya no prueba el cero (da ±inf o nan,
  como la dinámica); `v + k` con `v` un paso probado va sin prueba de
  desborde.
- Los ciclos quedan alineados a 16 bytes de verdad en Linux.
- Reservar de la lista libre no mira el umbral del recolector.
- Números (ms de CPU, el mejor de 5; esta máquina varía ±10 %): nbody 22–24
  (C++ 21–23, Rust 24–25); árboles 98–101 (C++ 106–116, Rust 94–99);
  textos 38–44 (Rust 45–47); mapas ~130 (C++ ~260, Rust ~210).

## 6.1.5 — 2026-12-03

Versión de rendimiento: decimales.

- Los ciclos de adentro reusan los datos de las listas que ya cargó el ciclo
  de afuera (sin volver a leerlos en cada vuelta).
- En ciclos sencillos con 6 o 7 listas, dos registros más para sus datos:
  ninguna se guarda en la pila.
- Números (ms de CPU, el mejor de 5): árboles 91 (C++ 103, Rust 93);
  textos 40 (C++ 906, Rust 43); mapas 104 (C++ 189, Rust 186); nbody 24
  (C++ 21, Rust 24).

## 6.1.4 — 2026-12-03

Versión de rendimiento: textos.

- `s = s + "…"` agrega en el sitio en una función chica, sin llamadas.
- `texto_dividir` y `texto_unir` copian los trozos cortos con dos palabras
  (sin llamar a `mem_copiar`) y el separador de un byte directo.
- El recolector no repite una pasada mientras el programa arma sus datos
  (casi todo vivo y todavía chico: espera más).
- Números (ms de CPU, el mejor de 5): textos ~41 (C++ 906, Rust 41);
  árboles 96–116 según la corrida (C++ 98–111, Rust 90–100); mapas 120
  (C++ 252, Rust 215); nbody 27 (C++ 22, Rust 24).

## 6.1.3 — 2026-12-03

Versión de rendimiento: árboles, textos y el recolector.

- **Turbo con valores del lenguaje**: las funciones que arman o recorren
  listas anidadas (`[a, b]`, `l[i]`, `== nulo`) ahora van en turbo. Una
  variable "valor" guarda el valor tal cual; si algo no es una lista o un
  índice no cabe, se repite con la dinámica (el resultado es el de siempre).
  Las guardas `p[k] == nulo` y los casos base `[nulo, nulo]` se resuelven
  antes de llamar.
- **Recolector**: el marcado y el barrido van en ensamblador en x86-64 (los
  mapas de bits de a palabras) y el barrido es perezoso (de a trozos, justo
  antes de reusar cada bloque). Un bloque libre conserva su bit de inicio:
  sacarlo de la lista libre no toca los mapas.
- **Runtime**: en cada llamada solo se guardan los registros vivos;
  comparaciones con un operando en memoria sin pasar por la pila; `para x en
  lista` y `longitud(x)` en línea; NOP de varios bytes para alinear ciclos.
- **Decimales**: operandos en memoria, cuentas directo en el registro de la
  variable, `l[k] = l[k] + E` con la suma en memoria y `raiz` sin dependencia
  falsa.
- Números (ms de CPU, el mejor de 5, `bash benchmarks/comparativa/medir.sh`):
  árboles 156 → ~96–110 (C++ 107, Rust 100); textos 54 → ~41 (Rust 40);
  mapas 125 (C++ 198, Rust 202); nbody 26 (C++ 23, Rust 26).

## 6.1.2 — 2026-12-03

Versión de rendimiento: decimales en ciclos anidados.

- Un ciclo de adentro ya no repite las pruebas de largo de listas que hizo
  un ciclo de afuera (dentro de él los largos no cambian).
- `raiz(x)` no prueba el signo si `x` no puede ser negativo, también cuando
  `x` es una variable con una sola definición (`sea d = dx * dx + dy * dy`).
- En el cuerpo puro no se revisa en cada vuelta un acumulado de vigilancia
  (casi nada se vigila), y las listas que van en un registro no se copian
  además a una casilla.
- nbody: 37 → 28 ms (C++ 22, Rust 25).

## 6.1.1 — 2026-12-03

Versión de rendimiento: decimales y textos más rápidos.

- **Modo puro del turbo**: cuando todo lo decimal que entra a una función
  (parámetros y elementos de listas) es un decimal de verdad, se usa un
  segundo cuerpo que no vigila cada cuenta (no hace falta: en la dinámica
  también serían decimales). Si llega algún entero, se usa el cuerpo de
  siempre. nbody: 63 → 37 ms (C++ 22, Rust 25).
- Una función turbo que no pudo compilarse por los tipos de otra se vuelve a
  intentar cuando esa otra recibe sus decimales.
- `texto_dividir` con separador de un byte recorre los bytes sin volver a
  leer el texto; `texto + entero` y `texto + texto` (en el sitio) crean un
  solo bloque; las copias cortas no llaman a otra función. Textos: 65 → 56
  ms (C++ 901, Rust 44).
- La reserva de memoria en línea no guarda ni repone registros, y el
  recolector no apila los bloques sin punteros ni las hojas.
- Prueba nueva: `tests/cfv/53_turbo_puro.cfv` (enteros, decimales, mezclas
  y números de más de 2^53 dan lo mismo que la dinámica).

## 6.1.0 — 2026-12-03

Versión de rendimiento: C-Forge ya le gana a C++ y a Rust en mapas, y la
brecha en árboles, textos y decimales bajó a la mitad o menos.

- Las funciones turbo se pasan listas y decimales entre sí **sin copiarlas**
  (también con más de 6 parámetros). Un bucle que llama a una función de
  física con 7 listas corre 5,8 veces más rápido (nbody: 370 → 64 ms).
- Los tipos decimales también van de quien llama a quien es llamado: una
  función que recibe `0.5` de otra función turbo se compila con decimales.
- Recolector de basura: marcado sin una llamada por bloque y solo los
  elementos vivos de cada lista (35 % menos trabajo); si casi todo sigue
  vivo, espera más antes de la siguiente recolección.
- Las arenas de memoria piden páginas grandes al sistema (Linux): cientos de
  veces menos fallos de página al crear muchos objetos.
- `texto_unir` mide y reserva una sola vez; `texto_dividir` con separador de
  un byte hace una pasada y crea cada trozo en un solo bloque.
- `claves(m)` ordena con inserción en tramos cortos y sin llamadas por byte;
  `texto + algo` va directo al camino de textos.
- El código del runtime usa 11 registros para variables en vez de 7, y el
  peso de cada variable cuenta menos dentro de un `si`.
- El compilador usa **47 MB** para compilarse a sí mismo (antes 6 GB) y
  tarda 0,2 s en vez de 4,5 s: la ruta de la biblioteca estándar se calcula
  una sola vez.
- Comparativa nueva en `benchmarks/comparativa/` (C-Forge, C++ y Rust con
  los mismos programas): `bash benchmarks/comparativa/medir.sh`.
- `CFORGE_TB_INFORME=1` muestra qué funciones del programa van en turbo y
  por qué alguna no.

## 6.0.1 — 2026-12-03

Versión de mantenimiento: Forge en la terminal, íconos para los archivos
`.cfv` y `cforge.exe`, instalador nuevo y c-forge.org renovado.

- Instalador nuevo (`install.sh` e `install.ps1`): el logo de C-Forge se
  calienta en la terminal, la descarga muestra una barra de metal fundido con
  avance, tamaño y velocidad reales, Forge martilla en cada paso y al final
  corre `mostrar("Hola, mundo")` con el compilador recién instalado, más un
  resumen (tiempo · MB · SHA-256 ✓). En CI, sin terminal, con `NO_COLOR` o
  `CFORGE_SIMPLE=1` sigue en texto simple.
- c-forge.org: Forge vuelve al inicio de la página; flota, parpadea y sus
  ojos siguen el puntero (sin animación con `prefers-reduced-motion`).
- CI de Windows: prueba `install.ps1` contra un servidor local (texto simple,
  animado y Windows PowerShell 5.1).
- Los archivos `.cfv` muestran el logo de C-Forge en el Explorador de Windows,
  en Linux (tipo `text/x-cforge`) y en el Finder de macOS, como `.java` o
  `.cpp`. Los instaladores lo registran solo para el usuario actual
  (`CFORGE_SIN_ICONOS=1` lo omite). Los íconos están en `herramientas/iconos/`
  y van dentro de cada paquete.
- `cforge build --target windows --icono app.ico`: el `.exe` lleva su ícono
  (sección `.rsrc` escrita por C-Forge, sin herramientas externas). `cforge.exe`
  ahora trae el logo de C-Forge.
- c-forge.org se publica solo en cada cambio a `main` (Cloudflare Pages).
- c-forge.org: la barra de arriba lleva a páginas propias (Comparar, Ejemplos,
  Instalar, Estado y Novedades, en español e inglés) y marca la página actual.
  Novedades incluye el registro de cambios de todas las versiones.
- c-forge.org: páginas completas y propias. Comparar (tabla con C, C++, Rust,
  Java, C#, Go y Zig, rendimiento medido y el mismo programa en Go y Rust),
  Ejemplos (23 ejemplos verificados por categoría y proyectos completos),
  Instalar (requisitos, opciones, descarga manual con SHA-256, código fuente,
  actualizar, desinstalar y problemas comunes), Estado (plataformas probadas,
  verificaciones del CI, límites y la 6.1) y Novedades (lo que está en
  desarrollo, sacado del CHANGELOG, y todas las versiones).
- CI de macOS: prueba `install.sh` y que el sistema reconozca `.cfv` con su ícono.
- c-forge.org: página 404 animada. Forge, con casco minero, forja el 404 en
  su yunque: cada martillazo saca chispas y calienta el número, que se enfría
  al naranja de C-Forge; un clic vuelve a martillar. Usa los colores del
  sitio (claro y oscuro) y queda quieta con «reducir movimiento».
- Forge en la terminal: `cforge --help` lo muestra arriba de la ayuda y
  `cforge build` lo muestra junto al ejecutable creado (con «Ejecútalo:
  ./app»). Solo en una terminal con color; con tuberías, CI, `NO_COLOR`,
  `CFORGE_SIMPLE` o Windows la salida sigue igual que antes.
- c-forge.org: Forge con un accesorio en cada página: lentes de soldar en
  Novedades, birrete en Aprende, casco de obra en Instalar, lentes en Ejemplos,
  vincha en Comparar y monóculo en Estado.

## 6.0.0 — 2026-12-02

Versión estable. Junta las betas 6.0.1 a 6.0.8 (el detalle de cada una
está más abajo).

- **Rendimiento:** modo turbo con registros para funciones con enteros,
  listas y decimales, y ahora también para el runtime y el compilador.
  fib(35) ~50 ms; criba, ordenar, collatz, enteros y mapas a la par o por
  delante de C++ y Rust; árboles y textos hasta 4 veces más rápidos que en
  la 5.1 (todavía detrás de C++ y Rust).
- **Decimales IEEE 754:** un decimal queda decimal (`1.5 * 2` es `3.0`) y
  los enteros siguen exactos; `mostrar(3.0)` muestra `3` y `3.0 == 3` es
  verdadero.
- **Bibliotecas de otros lenguajes:** C, C++, Rust, Java, C#, JS/TS, Go,
  Zig, Lua/LuaJIT, WebAssembly+WASI y FFI dinámico; C-Forge como `.so` con
  `#[Exportar]`.
- **Plataformas:** Windows ARM64, Linux RISC-V 64 y Android (ARM64 y
  x86-64), además de macOS, Linux y Windows.
- **Lenguaje y herramientas:** `enum` con datos, detección de carreras de
  datos con `protegido`/`con_bloqueo`, tipo `simd`, depurador (`cforge
  build -g`, `cforge depurar`, VS Code) y ejecutables de Linux con código no
  escribible.

Quedan para la 6.1: `.dll` y `.dylib` con `#[Exportar]`, APK de Android,
turbo en RISC-V, registro de paquetes y documentación en inglés.

## 6.0.8 beta — 2026-12-02

Octava versión preliminar de la 6.0 (paso 2 del plan: decimales IEEE). La
versión estable sigue siendo la 5.1.0.

- **Los decimales quedan decimales** (IEEE 754, como Python, Rust, C++ y
  Java): `1.5 * 2` es `3.0` y `0.0 + x` es decimal. Los enteros siguen
  exactos (`6 / 2` es `3`).
- `mostrar(3.0)` sigue mostrando `3` (los decimales sin parte fraccionaria
  menores que 1e18 se muestran con todas sus cifras) y `3.0 == 3` es
  verdadero.
- `lista[2.0]`, `rango(4.0)`, `lista_repetir(v, 2.0)` y los argumentos
  enteros de la biblioteca aceptan decimales sin parte fraccionaria.
- `a_numero("12")` da el entero 12; `a_numero("12.0")`, el decimal.
- Turbo: las cuentas con un decimal ya no se vigilan (nbody ~30 % menos
  instrucciones).

## 6.0.7 beta — 2026-12-02

Séptima versión preliminar de la 6.0 (paso 1 del plan: runtime y llamadas
más rápidos). La versión estable sigue siendo la 5.1.0.

- El runtime y el compilador se compilan con registros (x86-64): las
  funciones del dialecto nativo guardan sus variables en registros, leen y
  escriben memoria con una sola instrucción y comparan y saltan de una vez.
  Lo que no cabe se compila como antes.
- Listas literales cortas (`[a, b]`) y lecturas `lista[k]` con `k` literal
  en línea, sin llamadas.
- El recolector salta directo a cada bloque libre (`__ctz`; `rbit`/`clz` en
  ARM64).
- Reservas de tamaño fijo sin calcular la clase; copias cortas de a 8 bytes.
- Árboles ~725 → ~600 ms y textos ~200 → ~125 ms en la máquina de pruebas
  (la mitad de instrucciones en árboles); C++ y Rust siguen adelante.

## 6.0.6 beta — 2026-12-01

Sexta versión preliminar de la 6.0 (velocidad del runtime). La versión
estable sigue siendo la 5.1.0.

- Reservas de memoria chicas en línea, sin llamadas (x86-64): listas,
  textos y bloques del runtime.
- Funciones mínimas del runtime en línea (`dyn_tipo`, `dyn_dato`, largos).
- Números a texto sin divisiones.
- Árboles 899 → ~600 ms, mapas 1350 → ~1000 ms (a la par de C++ y Rust),
  textos 181 → ~120 ms.

## 6.0.5 beta — 2026-12-01

Quinta versión preliminar de la 6.0 (velocidad). La versión estable sigue
siendo la 5.1.0.

- Listas chicas y textos nuevos en un solo bloque de memoria (antes tres):
  programas con muchos objetos (árboles, mapas) hasta 2,3 veces más rápidos.
- Reservas de memoria por caminos rápidos y mapas que leen sus tablas sin
  intermediarios.
- Comparación de textos de a 8 bytes.

## 6.0.4 beta — 2026-11-30

Cuarta versión preliminar de la 6.0 (bibliotecas de otros lenguajes). La
versión estable sigue siendo la 5.1.0.

- **Go:** `cforge bindgen go:paquete` e `importar "go:paquete"` (módulos,
  biblioteca estándar o una ruta local): funciones, structs con métodos,
  slices, `error` y pánicos.
- **Zig:** `cforge bindgen zig:archivo.zig` e `importar "zig:archivo"`:
  funciones, structs con métodos, slices, uniones de error y `Allocator`.
- **Lua y LuaJIT:** `importar "lua"` ejecuta Lua dentro del programa (API C);
  tablas ↔ listas y mapas, `require` y errores capturables.
- **WebAssembly:** `cforge bindgen wasm:lib.wasm` e `importar "wasi"` para
  bibliotecas y programas WASI (C, Rust, Zig, Go…); el intérprete es hasta
  75 veces más rápido con programas grandes.
- **C-Forge como biblioteca de otros lenguajes:** `cforge build lib.cfv
  --lib -o libnombre.so` (Linux x86-64) genera una `.so` con las funciones
  `#[Exportar]` y su cabecera `.h`; se usa desde C, C++, Python (ctypes),
  Go (cgo), Rust y cualquier lenguaje con FFI. Los errores se leen con
  `nombre_error()` y el recolector de basura funciona dentro de la
  biblioteca.
- **FFI dinámico:** `c_biblioteca`, `c_simbolo` y `c_llamar` con textos.
- Nuevas funciones de búfer: `bytes_ceros`, `bytes_fijar`,
  `bytes_escribir_entero`, `bytes_copiar_en`, `bytes_llenar`, `bytes_crecer`.

## 6.0.3 beta — 2026-11-30

Tercera versión preliminar de la 6.0. La versión estable sigue siendo la
5.1.0.

- **`extern` en Linux ARM64 y RISC-V:** las librerías C se cargan con el
  cargador del sistema; en ARM64 la pila del lenguaje va en su propia memoria
  y C usa la del sistema.
- **Depurador en macOS, Windows y RISC-V:** `cforge build -g` agrega DWARF y
  símbolos también a los ejecutables Mach-O (lldb), PE (lldb) y RISC-V;
  `cforge depurar` usa lldb en macOS y Windows, y la extensión de VS Code usa
  CodeLLDB allí.
- **Carreras de datos a través de funciones:** la revisión sigue las funciones
  que llama la tarea (y las que esas llaman) y detecta las globales y los
  argumentos que modifican.

## 6.0.2 beta — 2026-11-30

Segunda versión preliminar de la 6.0 (herramientas). La versión estable
sigue siendo la 5.1.0.

- **Windows ARM64:** `--target windows-arm64` (PE reubicable con .reloc,
  pila del lenguaje propia y llamadas a Windows con la ABI de ARM64).

- **RISC-V 64:** `--target linux-riscv64`, con un backend propio; las pruebas
  pasan en qemu y el compilador se compila a sí mismo en RISC-V.
- **Android:** `--target android-arm64` y `android-x64` (ejecutables de
  consola para adb shell o Termux).
- **Ejecutables de Linux más seguros:** el código ya no se puede escribir y
  los datos no se pueden ejecutar.

- **SIMD:** nuevo tipo `simd` (decimales contiguos) con `+ - * /`, mín, máx,
  raíz, suma y producto punto de a varios números a la vez (SSE2 en x86-64,
  NEON en ARM64). Con bloques de 4.096 decimales, ~140 veces más rápido que
  con listas.
- **Memoria:** los bloques grandes liberados se reutilizan sin volver a pedir
  páginas al sistema.

- **Hilos seguros:** el compilador detecta carreras de datos en `tarea`,
  `hilo`, `paralelo` y `async` (modificar desde varios hilos lo mismo sin
  protección). Nuevo `protegido(v)` + `con_bloqueo(p, f)` para compartir
  datos con un mutex.

- **Depurador:** `cforge build -g` agrega información DWARF (líneas,
  funciones, parámetros, variables y marcos) a los ejecutables de Linux
  x86-64 y ARM64, y `cforge depurar archivo.cfv` abre gdb o lldb con los
  valores de C-Forge legibles. En VS Code: puntos de parada en los `.cfv`
  y F5 para depurar.

- **`enum`:** variantes con y sin datos (`enum Forma { Circulo(radio), Vacio }`),
  patrones en `coincidir` que ligan los datos y aviso al compilar si faltan
  casos, sobran datos o la variante no existe. Se pueden imprimir, comparar
  y leer por nombre (`f.radio`).

## 6.0.1 beta — 2026-11-29

Versión preliminar de la 6.0 (fase de rendimiento). La versión estable sigue
siendo la 5.1.0.


- **Funciones `i64` con registros (x86-64):** las funciones con parámetros y
  resultado `i64` que solo hacen cuentas con enteros se compilan con
  variables en registros, comparar-y-saltar y resto por constante sin
  dividir: un bucle de 100 millones pasa de ~390 ms a ~86 ms (Rust: 79 ms) y
  `fib(35)` de ~105 ms a ~55 ms. Mismos resultados que siempre (si algo se
  sale de i64, se repite con la forma normal).
- **Más rápido aún:** recursión `f(a) + f(b)` como ciclo con acumulador,
  caso base en línea en cada llamada, operandos directo desde registros,
  operaciones en el sitio (`x = x + E`) y entradas de función y ciclos
  alineadas: `fib(35)` ~50 ms y el bucle de 100 M por delante de Rust.
- **Modo turbo para más código:** parámetros sin tipo, funciones anónimas,
  `+=`/`-=`/`*=` y listas locales de enteros (lectura, escritura, `agregar`,
  `longitud`, `lista_repetir`, `ordenar` con radix nativo). Reparto de
  registros por uso, restos por potencias de dos sin dividir, llenado y
  reserva de una vez en ciclos con `agregar`. Criba de 2 M: ~55 → ~8 ms;
  ordenar 200 k: ~51 → ~4 ms.
- **Recursión desenrollada un nivel:** en `retornar f(a) + f(b)` la llamada
  que no es de cola se hace en línea con su propio ciclo: `fib(35)` ~60 →
  ~48 ms.
- **Modo turbo con `/`:** división exacta en registros (si no es exacta,
  el decimal de siempre). Además: elección sin salto (`cmov`/`csel`) en
  `si (c) { x = A } sino { x = B }`, `x·3 + k` con `lea`, pruebas de
  bits para `x % 2^k == 0`. Collatz de 2 M: 5,2 s → 0,35 s.
- **Listas crudas del modo turbo sin recorrer por el recolector.**
- **ordenar reusa su búfer auxiliar** entre llamadas (sin volver a pedir
  memoria al sistema).
- **Modo turbo en ARM64:** el mismo modo turbo (registros, listas,
  recursión en línea, radix nativo) en Linux, macOS e iOS ARM64, con los
  mismos resultados que en x86-64.
- **Modo turbo más fino:** recursión en línea hasta tres niveles y sin
  contador de vueltas cuando el argumento baja de a poco; restas y pasos
  sin revisar desborde donde no puede haberlo; variables que nunca son
  negativas (restos con solo una máscara); ciclos de dos vueltas por
  prueba; ciclos con paso probado sin revisar índices; radix que cuenta
  todas las cifras en un solo recorrido. Contra Rust (`rustc -O`) en las
  pruebas de Fuzz Lab: fib30 −7 %, suma 10 M −9 %, criba 2 M y ordenar
  200 k a la par o mejor.
- **Modo turbo con decimales y listas como parámetros:** cuentas decimales
  en registros (con `raiz`), listas de enteros o decimales que llegan como
  parámetro, hasta 12 parámetros y funciones chicas en línea, siempre con
  los mismos resultados que la dinámica. nbody: ~21 s → ~0,14 s; spectral
  norm: ~9,6 s → ~0,09 s; mandelbrot: ~25 s → ~0,1 s.
- **`x += k` justo después de una división** da siempre el resultado
  correcto en el modo dinámico.
- **Runtime y recolector más rápidos:** el código del runtime y del
  compilador sale más corto en x86-64 y ARM64 (operandos simples directo al
  registro, sin pasar por la pila, inmediatos en la misma instrucción y
  comparar-y-saltar en `si`/`mientras`, también con `y`);
  listas literales cortas del tamaño justo; reservas sin cerrojo cuando no
  hay hilos; el barrido del recolector recorre los mapas de bits y no toca
  los bloques vivos; `x == nulo` sin llamar al runtime. Árboles binarios:
  ~6,9 s → ~1,6 s; mapas con 3 M de operaciones: ~4,3 s → ~2,2 s; textos:
  ~0,8 s → ~0,3 s. El compilador también sale ~7 % más chico.
- Listas de 0 y 1 en un bit por elemento: criba 50 M ~0,34 s → ~0,21 s, por delante de C++ y Rust.
- **Listas cortas llenas con ceros:** siempre empiezan en cero, también
  cuando reusan memoria recién liberada.
- **`ordenar` más rápido:** con muchos elementos, primero por la cifra
  alta y luego cada grupo dentro de la caché; y `sea o = ordenar(l)` sin
  copia cuando `l` ya no se usa. Ordenar 5 M: ~0,20 s → ~0,13 s.
- **Textos más rápidos:** los datos de los textos y de las listas crudas
  no los recorre el recolector; texto + entero de una vez (sin el texto
  intermedio del número), y `texto_reemplazar`, `texto_buscar` y
  `texto_mayusculas` sin copias ni llamadas por byte. Textos: ~0,3 s →
  ~0,15 s; mapas con claves de texto: ~2,2 s → ~1,6 s.
- **comptime con tope de 10 s:** si la evaluación al compilar no termina, el
  compilador da un error claro en vez de quedarse esperando.
- **Regex:** tope de trabajo por llamada (error capturable) y el motor es
  unas 4 veces más rápido.

## 5.1.0 — 2026-11-26

- **cforge fmt:** sin espacio entre una coma final y `)`, `]` o `}`, ni entre
  dos comas seguidas; formatear dos veces da el mismo texto.
- **Bucles y listas más rápidos:** `lista.agregar(x)` en línea (sin llamada
  al runtime cuando hay capacidad); las listas grandes crecen con `mremap`
  en Linux (sin copiar); `lista_repetir` reserva de una vez; `x % N` con N
  constante usa multiplicación en vez de división (x86-64 y ARM64); el
  recolector descarta enteros sin llamada. Criba de 2 millones ~2× más
  rápida. La variable de un `para` ya no sigue viva después del ciclo (antes
  tapaba una variable del mismo nombre declarada más adelante).
- **Rendimiento del runtime:** multiplicación de enteros grandes con
  Karatsuba y NTT (`potencia` de 2 millones de cifras en ~1 s; tope de 4
  millones de cifras con error claro); nuevo motor de expresiones regulares
  de tiempo lineal con semántica de primera alternativa y cuantificadores
  perezosos (`*?`, `+?`, `??`); `ordenar` con mergesort estable sobre memoria
  cruda (200.000 enteros en ~40 ms) y orden total para listas mixtas;
  `t = t + x` y `+=` con textos agregan en el sitio cuando se puede
  (100.000 sumas en ~30 ms).
- **Robustez:** `xml_analizar` da un error capturable con secciones `<![`
  incompletas; `markdown_html` es lineal (URL con hasta 32 paréntesis
  anidados y citas con hasta 32 niveles); la
  recursión profunda da el error capturable "desbordamiento de pila" en vez
  de SIGSEGV (hilo principal e hilos de `tarea()`, x86-64 y ARM64; más de
  128.000 niveles en Linux); `retornar` fuera de una función es un error de
  compilación. Nuevo `texto_indice_desde(t, buscado, desde)`.
- **Auditoría de robustez:** ningún programa en C-Forge puede cerrar el
  runtime ni leer memoria ajena con valores raros. Se atacaron las 272
  funciones integradas con argumentos extremos (60 problemas → 0) y 2.100
  programas mutados (0 cierres). Las funciones internas del runtime ya no se
  pueden llamar desde un programa (error de compilación claro); una función
  del programa con el nombre de una interna ya no cambia lo que hace el
  runtime; las conexiones TLS y las funciones de .NET no aceptan un número
  cualquiera; `quitar_ultimo`, `bytes_entero`, `rango`, `potencia`,
  `texto_repetir`, `pbkdf2_sha256` y otras dan errores capturables en vez de
  colgarse o terminar el programa. El fuzz por mutaciones corre en cada PR.
- **Enteros sin límite:** los enteros ya no se desbordan en silencio (antes
  `9223372036854775807` se mostraba como `-1` y pasado ~4,6 trillones el
  resultado era incorrecto). Ahora suma, resta, multiplicación, `potencia`,
  `a_numero` y los literales dan el número exacto, del tamaño que sea, en
  x86-64, ARM64 y WebAssembly. Los enteros normales siguen en la ruta
  rápida con una comprobación de desborde en línea.
- **Navegador (`importar "navegador"`, `--target wasm`):** lienzo 2D completo
  desde C-Forge (degradados lineales y radiales, rutas con arcos y rombos,
  recortes, transparencia, modos de mezcla, sombras y grano de película) y
  elementos por índice (`nav_cuantos`, `nav_clase_n`, `nav_estilo_n`,
  `nav_caja` para saber dónde está algo en pantalla) más `nav_medio` para
  media queries. Con esto la web de Vemoris Software anima todo en C-Forge.
- **C-Forge es de uso libre:** la nueva licencia (`LICENSE`) deja usar
  C-Forge gratis y sin pedir permiso para cualquier fin, también en el trabajo,
  empresas y producción. Los programas que se hagan con C-Forge son de sus
  autores. C-Forge sigue siendo de Vemoris Group: no se puede vender C-Forge en
  sí ni distribuir versiones modificadas sin autorización. El sitio, el
  registro de paquetes y WinGet lo dicen así.
- Librerías de C++ y de Rust desde C-Forge, sin código puente:
  `cforge bindgen geo.hpp` (clang++) y `cforge bindgen rust:crate` (cargo,
  desde crates.io o una ruta) generan la capa con interfaz C, la compilan y
  dejan el módulo listo para `importar "cpp:geo"` / `importar "rust:crate"`.
  Clases y structs como objetos, métodos, campos, sobrecargas, textos,
  listas, `Result`, `Option`, excepciones y pánicos como errores de C-Forge
  (`stdlib/puente.cfv`, probado en `tests/interop`).
- Lote 40 de bibliotecas (tres más que pasan de enlaces a nativas):
  `mando`/`hidapi` (enumeración por sysfs, E/S con hidraw y analizador de
  descriptores HID con los mismos campos que hid-tools), `usb`/`libusb`
  (descriptores USB 2.0/3.x, enumeración por sysfs y transferencias por
  usbfs) y `flujo`/`kafka` (protocolo de Kafka con lotes v2, productor,
  consumidor y un broker propio que sirve a kafka-python).
- Lote 39 de bibliotecas (tres más que pasan de enlaces a nativas):
  `lector`/`tesseract` (OCR de texto impreso con plantillas generadas desde
  cualquier fuente TrueType: Otsu, renglones, glifos de varias partes,
  separación de glifos pegados, cajas y confianza; lee exacto páginas de
  20 a 40 px, incluso texto claro sobre oscuro), `oido`/`whispercpp`
  (espectrograma log-mel de Whisper, modelos ggml de whisper.cpp,
  codificador y decodificador con caché, detección de idioma y
  transcripción; mismos valores que una referencia en NumPy) y
  `estudio`/`portaudio` (flujos con callback o bloqueantes, formatos con
  redondeo y recorte, reloj y latencia; dispositivos SDL2, bucle, WAV y
  nulo).
- Lote 38 de bibliotecas (tres más que pasan de enlaces a nativas):
  `oraculo`/`llamacpp` (modelos LLaMA en GGUF con tensores F32, F16, Q8_0
  y Q4_0, caché KV, tokenizador SentencePiece y muestreo; mismos logits que
  una referencia en NumPy), `robotica`/`mujoco` (dinámica de árboles con
  bisagras y deslizamientos leídos de MJCF, inercias de geometrías,
  amortiguamiento, resortes, Euler y RK4; mismas trayectorias que MuJoCo 4)
  y `tuberia`/`gstreamer` (descripciones de gst-launch con fuentes de audio
  y video de prueba, WAV, PNG, volumen, conversión, remuestreo y level).
- Lote 37 de bibliotecas (tres más que pasan de enlaces a nativas):
  `vision`/`opencv` (color, umbrales con Otsu y adaptativo, filtros,
  Canny, morfología, componentes, contornos, momentos y plantillas; mismos
  resultados que OpenCV 5, salvo el gaussiano con σ > 0, a 1 nivel),
  `formato_web`/`libwebp` (WebP sin pérdida: decodificador completo y
  codificador propio; el WebP con pérdida y AVIF siguen por enlaces) y
  `escaner`/`leptonica` (Sauvola idéntico a scikit-image, detección de
  inclinación, enderezado, morfología binaria, renglones y bloques).
- Lote 36 de bibliotecas (tres más que pasan de enlaces a nativas):
  `sintaxis`/`treesitter` (árboles de sintaxis de Python y JSON con los
  mismos nodos, campos y posiciones que tree-sitter, y consultas con su
  lenguaje de patrones), `revelado`/`vips` (procesamiento de imágenes con
  remuestreo idéntico a Pillow, filtros, alfa, histogramas y un codificador
  JPEG propio) y `cerebro`/`onnxruntime` (inferencia de modelos ONNX con unos 70
  operadores; mismos resultados que ONNX Runtime).
- Lote 35 de bibliotecas (tres más que pasan de enlaces a nativas):
  `emulador`/`unicorn` (emulador de CPU x86-64 y ARM64 con registros de 64
  bits exactos, banderas, memoria por páginas y ganchos; mismo estado final
  que Unicorn en 24 programas), `consola_remota`/`libssh2` (cliente SSH 2
  con curve25519, ed25519 y AES-CTR, comandos, SFTP, túneles y claves
  OpenSSH; probado contra un servidor paramiko) y `analitica`/`duckdb` (SQL
  analítico en memoria sobre tablas, CSV y JSON con joins, ventanas, CTE y
  subconsultas; mismos resultados que DuckDB en 59 consultas). `desarma`
  suma stc/clc/cmc, ldpsw, inmediatos de 64 bits en ARM64 y etiquetas en
  la misma línea.
- Lote 34 de bibliotecas (tres más que pasan de enlaces a nativas):
  `desarma`/`capstone` (ensamblador y desensamblador de x86-64 y ARM64 con
  el formato de Capstone; probado instrucción por instrucción contra
  Capstone 5 y Keystone), `molecula`/`rdkit` (SMILES, fórmula, pesos,
  anillos, aromaticidad, TPSA, Lipinski, SMILES canónico y subestructuras;
  mismos valores que RDKit en 65 moléculas) y `antivirus`/`clamav` (firmas
  .hdb, .hsb, .ndb y .ldb de ClamAV, ZIP y GZIP anidados, carpetas y EICAR).
- Lote 33 de bibliotecas (tres que antes se usaban por enlaces, ahora
  nativas): `sonda`/`libpcap` (archivos pcap y pcapng, decodificación de
  Ethernet, VLAN, ARP, IPv4, IPv6, TCP, UDP, ICMP y DNS, filtros con la
  sintaxis de tcpdump, construcción de paquetes y captura en vivo en Linux;
  probado contra Scapy y dpkt), `huella`/`yara` (reglas YARA con cadenas de
  texto, hexadecimales y expresiones regulares, condiciones completas;
  mismos resultados que yara-python) y `transporte`/`libcurl` (HTTP, FTP,
  TFTP, file y data con una sola API; probado contra pyftpdlib y tftpy).

## 5.0.0 — 2026-11-23

- **Licencia aclarada en c-forge.org:** el sitio decía "código abierto,
  licencia MIT", pero C-Forge tiene licencia propietaria (`LICENSE`): el
  código se puede ver y evaluar, y usarlo en producción, modificarlo o
  redistribuirlo requiere autorización escrita de Vemoris Group. El sitio,
  `releases.json` y el registro de paquetes ya lo dicen así.
- **WinGet:** en Windows, `cforge.exe` sigue los enlaces simbólicos para
  hallar su `stdlib` (WinGet lo instala con un enlace en `Links`), y
  `packaging/winget/generar.sh VERSION` arma los manifiestos de
  `VemorisSoftware.CForgeLang` con la licencia, las URL y el SHA256
  correctos. El CI de Windows prueba la instalación con enlace y valida los
  manifiestos.
- **Cambio de comportamiento — `==` compara listas y mapas por contenido:**
  `[1, [2]] == [1, [2]]`, `[] == []` y `{"a": 1} == {"a": 1}` ahora son
  `verdadero` (antes comparaban la referencia). Los objetos de clase siguen
  comparándose por identidad; `es_mismo(a, b)` / `is_same` dice si son el
  mismo objeto. Vale también para `lista_contiene` y `coincidir`.
- **Cambio de comportamiento — servidor HTTP seguro por defecto:**
  `servidor_http_escuchar(puerto)` escucha solo en `127.0.0.1` (antes en
  todas las interfaces) y ya no agrega `Access-Control-Allow-Origin: *`.
  Para atender a la red: `servidor_http_escuchar_en("0.0.0.0", puerto)`,
  `CFORGE_HTTP_HOST=0.0.0.0` o la opción `host` de `api_rapida`, `extremo`
  y `proxy`; `extremo_servir` acepta `cors`. Nuevo
  `servidor_http_responder_con(id, estado, cuerpo, tipo, cabeceras)`:
  `api_rapida`, `extremo` y `proxy` ya envían sus cabeceras (antes se
  perdían: CORS, `Location`, `Set-Cookie`…). Servidor y cliente
  (`http_solicitud`) rechazan saltos de línea en métodos, rutas y cabeceras
  (inyección de cabeceras).
- **Corregido:** `sys_info()["sistema"]` decía `"linux"` en todos los
  sistemas; ahora da `linux`, `macos` o `windows`, `cpu` da `x86_64` o
  `arm64` y hay `plataforma`. `cristal`, `jit`, `teclado` y `ventanas_api`
  lo usan en vez de mirar archivos del sistema.
- **JSON nativo:** `json_parsear` unas 7 veces más rápido y
  `json_serializar`/`json_bonito` unas 3 veces (3,6 MB en medio segundo),
  pares sustitutos `\uD83D\uDE00`, rechazo de escapes y números inválidos
  y límite de anidamiento. Los decimales se escriben exactos con el texto
  más corto que vuelve al mismo número (`0.1`, `100.28571428571429`); antes
  15 cifras con redondeo podían cambiar el valor.
- **`extern` sin límite de 6 argumentos:** en System V (Linux, macOS Intel)
  y AAPCS64 los argumentos que no caben en registros van por la pila.
- **Interpolación sin sorpresas:** `"{Binding Nombre}"`, `"{B29F-CA47}"` o
  `"<b>{nombre}</b>"` sin una variable `nombre` quedan literales en vez de
  fallar al compilar: solo se interpola si cada nombre es una variable o
  función conocida.

- **Corregido:** `esperar(t)` podía quedarse colgada para siempre si la
  tarea terminaba justo entre la comprobación y la espera del futex (volvía
  a leer el tid y esperaba con 0). Ahora espera con el mismo valor que
  comprobó.
- **Bibliotecas del ecosistema (lote 1):** `tinta` (colores ANSI, NO_COLOR),
  `ident` (UUID v4/v7, ULID, NanoID), `csv` (RFC 4180, exportación segura
  contra fórmulas), `progreso` (barras y spinners) y `dinero` (decimales
  exactos, redondeo bancario, reparto sin perder centavos). Pruebas en
  `tests/bibliotecas` (normal y `--release`).
- **Bilingües:** `import "ink"`, `"ids"`, `"progress"`, `"money"` y los
  nombres en inglés de `csv` (`csv_read`, `csv_write`…); `money_round`
  acepta `"even"` y `"up"`. Pruebas escritas en inglés.
- **Lote 2 (bilingüe):** `marcado`/`markdown` (Markdown a HTML sin HTML
  crudo ni enlaces `javascript:`/`data:`), `orden`/`cli` (opciones, banderas,
  posicionales y ayuda automática), `bitacora`/`logger` (niveles, texto o
  JSON, sin inyección de líneas), `resiste`/`resilience` (reintentos con
  espera exponencial y cortacircuitos) y `plantilla`/`template` (`{{ }}`
  escapado, `#si`/`#if`, `#cada`/`#each`). Pruebas en español e inglés.
- **Lote 8 (bilingüe):** `traza`/`tracing` (spans, W3C traceparent, OTLP),
  `cobro`/`payments` (idempotencia, webhooks firmados, estados de pago),
  `ciencia`/`science` (Nelder–Mead, Levenberg–Marquardt, splines, RK4),
  `simbolo`/`symbolic` (derivadas, simplificación, LaTeX), `astro`/`astronomy`
  (salida y puesta del sol, fases de la Luna, estaciones), `archivador`/
  `archive` (ZIP y TAR contra zip slip y bombas), `hoja`/`xlsx` (crear
  .xlsx) y `lee_excel`/`read_xlsx` (leer .xlsx); probados contra unzip, tar
  y openpyxl.
- **Lote 9 (bilingüe):** `fourier`/`fft` (cualquier largo, espectros,
  filtros, convolución), `sobre`/`envelope` (cifrado a claves públicas o con
  contraseña, por bloques), `mensaje_bancario`/`iso8583` (ISO 8583 con PAN
  enmascarado), `infra`/`hcl` (configuración estilo HCL), `multitud`/`crowd`
  (bandadas y multitudes sin choques), `grafica`/`chart` (líneas, barras,
  torta y dispersión en SVG), `secretos`/`secrets` (valores cifrados en JSON
  y .env) y `alerta`/`errors` (reporte de errores compatible con Sentry).
- **Lote 10 (bilingüe):** `estadistica`/`stats` (t de Student, Welch,
  pareada, χ², ANOVA, Pearson, intervalos; contra SciPy), `gradiente`/
  `autograd` (autodiferenciación en modo reverso, redes con Adam o SGD),
  `vela`/`trees` (árboles, bosques aleatorios, Naive Bayes gaussiano y de
  texto), `hibrida`/`hybrid` (BM25 + vectores con RRF, para RAG), `molde`/
  `serde` (serialización con esquema a JSON, CSV, query string y binario,
  con migraciones), `genoma`/`bio` (FASTA/FASTQ, traducción, ORFs,
  Needleman–Wunsch y Smith–Waterman), `registro`/`logging` (fachada con
  niveles por jerarquía, destinos, rotación y contexto) y `planilla`/`pivot`
  (pivote, melt, ventanas móviles, rangos; contra Pandas).
- **Lote 11 (bilingüe):** `codigo_qr`/`qrcode` (QR 1–40 idéntico a
  python-qrcode, EAN-13, UPC-A y Code 128; leídos con ZXing),
  `panal`/`hexgrid` (hexágonos de igual área en todo el planeta, sin
  costura en el antimeridiano, y grillas planas con A*), `malla_geo`/
  `geometry2d` (Delaunay como SciPy, Voronoi, orejas, recorte, Welzl),
  `unicode`/`unicode_en` (NFC/NFD, mayúsculas con ß e İ, grafemas, ancho y
  orden en español), `agenda`/`schedule` (zonas TZif y POSIX, cron que
  respeta el cambio de hora; contra Python zoneinfo), `consulta_archivos`/
  `sqlfiles` (SQL con JOIN, GROUP BY y parámetros sobre CSV y JSON),
  `entidades`/`entities` (ECS con conjuntos dispersos y señales) y
  `federa`/`oidc` (PKCE, state, nonce y validación de ID tokens RS256,
  EdDSA y HS256).
- **Lote 12 (bilingüe):** `curva`/`secp256k1` (ECDSA RFC 6979, recuperar
  clave, Schnorr BIP-340; contra python-ecdsa y los vectores oficiales),
  `semilla`/`hdwallet` (BIP-39 en inglés y español, BIP-32, direcciones
  P2PKH, bech32 y Taproot), `cadena`/`evm` (Keccak, EIP-55, RLP, ABI,
  transacciones EIP-155 y EIP-1559 idénticas a eth_account),
  `apreton`/`noise_protocol` (Noise XX/IK/KK… byte a byte como
  noiseprotocol), `objetos`/`s3` (SigV4 con los ejemplos de AWS),
  `llamada`/`protobuf` (.proto, binario como protoc, marcos gRPC),
  `recolecta`/`crawler` (cookies RFC 6265, formularios, robots.txt,
  rastreo) y `sensor`/`mqtt` (paquetes MQTT, QoS 2, mini broker).
- Lote 32 de bibliotecas (cinco que antes se usaban por enlaces y ahora son
  propias, con alias en inglés y pruebas en ambos idiomas):
  `cientifica`/`gsl` (gamma, beta, digamma, zeta, erf/erfc, gamma y beta
  incompletas, Bessel J/Y, elípticas K y E, Runge-Kutta 4 y Dormand-Prince
  adaptativo con salida densa, Gauss-Kronrod adaptativo con límites
  infinitos, Brent para raíces y mínimos, splines cúbicos; comparadas con
  SciPy), `blas`/`openblas` (niveles 1 a 3, LU, Cholesky, QR, mínimos
  cuadrados, valores propios simétricos, SVD, rango, condición y
  pseudoinversa; comparadas con NumPy) y `proyeccion`/`proj` (UTM con la
  serie de Krüger de orden 6, Web Mercator, Mercator, Lambert cónica,
  ECEF, Helmert, cadenas "+proj", EPSG comunes incluidos SIRGAS-Chile y
  PSAD56, y geodésicas de Vincenty; comparadas con PROJ 9.8) e
  `historia`/`libgit2` (Git nativo: objetos sueltos y empaquetados con
  deltas, referencias y revisiones con ~ y ^, commits, árboles, log,
  diferencias, índice y estado; escribe commits, ramas y etiquetas que
  `git fsck --strict` acepta) y `territorio`/`gdal` (capas vectoriales:
  Shapefile con .shp/.shx/.dbf/.prj/.cpg, WKT, WKB, GeoJSON, áreas,
  límites, punto en polígono y reproyección; probado contra pyshp y Shapely).
- Las fuentes de mapa de bits (`fuente_basica`) dibujan las letras con
  tilde y la eñe como su letra ASCII más cercana en vez de "?".
- Lote 31 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `gpu`/`wgpu` (API al estilo WebGPU con backend de software: buffers,
  texturas, muestreadores, tuberías de render y de cómputo, pases,
  instancias, índices, profundidad, descarte de caras, recorte contra el
  plano cercano, regla arriba-izquierda y corrección de perspectiva),
  `cristal`/`tauri` (apps con interfaz web: servidor en 127.0.0.1 con token,
  revisión de Host y Origin, comandos registrados, eventos en los dos
  sentidos, CSP y ventana del navegador en modo app; el puente JS también
  expone `window.__TAURI__`) y `ventanas_api`/`windows` (UTF-16, GUID,
  HRESULT, FILETIME, archivos .reg y lector de PE en cualquier sistema;
  registro, portapapeles, entorno, carpetas conocidas, versión, memoria,
  MessageBox, ShellExecute e instancia única en Windows, probados en el CI
  de Windows).
- Lote 30 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `directo`/`webrtc` (WebRTC propio: ICE con STUN, DTLS 1.2 cliente y
  servidor con cookies y retransmisión, SCTP con fragmentación y
  retransmisión, canales de datos DCEP, SDP de oferta y respuesta, y SRTP
  con claves del exportador DTLS. Interopera con aiortc en los dos sentidos;
  el DTLS, con OpenSSL; el SRTP da los mismos bytes que libsrtp).
- Lote 29 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `rayo_json`/`simdjson` (JSON bajo demanda con punteros RFC 6901 que salta
  lo que no se pide con búsquedas nativas, validación estricta con línea,
  columna y UTF-8, minificado, NDJSON y un parser completo unas 8 veces más
  rápido que `json_parsear` en documentos grandes), `trazo`/`vello`
  (vectores al estilo Vello: escena codificada, aplanado con la fórmula de
  Wang, expansión de trazos, mosaicos de 16×16 con cobertura por área,
  degradados lineal/radial/cónico, capas con recorte y 12 modos de mezcla;
  comparado con librsvg), `nativa`/`iced` (GUI reactiva al estilo Iced:
  arquitectura Elm, disposición flex y rejilla, entradas con cursor y
  selección, casillas, radios, interruptores, deslizadores, selectores,
  desplazamiento y suscripciones, probada sin ventana) y
  `escritorio`/`avalonia` (XAML con estilos por selector, enlaces de datos
  de dos vías, comandos, plantillas, Grid, DockPanel y StackPanel sobre
  `nativa`).
- `panel_dibujar` respeta el tamaño de texto de cada comando ("tam").
- Lote 28 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `malla`/`libp2p` (libp2p propio: identidad Ed25519 y PeerId, multiaddr,
  multistream-select, Noise XX con la firma de libp2p, yamux, identify,
  ping y protocolos propios; interopera con js-libp2p en los dos sentidos)
  y `analiza`/`code_analysis` (el compilador como servicio: tokens, árbol
  con recuperación de errores, diagnósticos, definición, referencias,
  completado, información, renombrar, símbolos y plegado; lee los 405
  módulos de la stdlib sin errores de sintaxis) y `solido`/`jolt` (física
  3D de cuerpos rígidos: esferas, cajas, cápsulas y planos, contactos con
  SAT y recorte, solver con arranque en caliente, fricción y rebote,
  restricciones de punto, distancia/cuerda, bisagra con límites y fija,
  islas, sueño, rayos y consultas por esfera).
- `aes_gcm_cifrar` y `aes_gcm_descifrar` aceptan claves de 16 bytes
  (AES-128-GCM) además de las de 32.
- Lote 27 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `blindaje`/`rustls` (TLS 1.3 propio, cliente y servidor sin E/S o sobre
  TCP: X25519 y P-256/P-384, AES-GCM y ChaCha20-Poly1305, firmas Ed25519,
  ECDSA y RSA PSS/PKCS#1, X.509 con cadena hasta las raíces del sistema,
  SNI, ALPN, HelloRetryRequest, KeyUpdate, exportador, modo QUIC y
  certificados propios; probado contra OpenSSL en los dos sentidos) y
  `veloz`/`quinn` (QUIC v1 y HTTP/3 propios sobre `blindaje`: protección de
  paquetes y cabeceras, ACK, retransmisión, flujos con control de flujo,
  Retry, QPACK estático con Huffman, cliente y servidor sobre UDP; probado
  contra aioquic en los dos sentidos).
- `aes_bloque(clave, bloque)`: un bloque AES-128 o AES-256 (ECB).
- Lote 26 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `panel`/`imgui` (GUI de modo inmediato al estilo de Dear ImGui: ventanas
  que se mueven, pliegan, apilan y desplazan, y los elementos de siempre,
  con lista de comandos de dibujo para cualquier motor), `mini_gui`/`nuklear`
  (al estilo de Nuklear, con filas dinámicas y estáticas y propiedades) y
  `pines`/`gpio` (GPIO por el uAPI v2 del kernel, I2C, SPI y PWM, con
  simulador, el conector de la Raspberry Pi y controladores de BME280 y
  SSD1306), `mezcla_mp3`/`mp3` (decodificador MP3 propio: MPEG-1, 2 y 2.5
  capa III, CBR y VBR, estéreo conjunto, bloques cortos, ID3v2 y recorte
  sin huecos de LAME; difiere en a lo más 1 de 32767 de ffmpeg) y
  `mezcla_vorbis`/`vorbis` (decodificador Ogg Vorbis propio con IMDCT por
  FFT, etiquetas y largo exacto por el gránulo). `mezcla_abrir` ahora abre
  también MP3 y Ogg Vorbis.
- Lote 25 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `nucleo`/`ebpf` (máquina virtual de eBPF: ensamblador, desensamblador,
  verificador, intérprete exacto de 64 bits, mapas, ayudas y carga de ELF
  de clang; 1800 programas al azar dan lo mismo que el kernel de Linux) y
  `jit`/`jit_asm` (IR de bloques a código máquina x86-64 y ARM64, con
  compilador de expresiones; se ejecuta en Linux x86-64) e
  `intermedio`/`ssa_ir` (SSA al estilo LLVM: lector, verificador,
  intérprete, mem2reg, plegado, CSE, LICM, código muerto, simplificar el
  grafo y bajada a `jit`).
- Lote 24 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `sombreador`/`shader` (WGSL a GLSL 450 y ES 3.0, MSL, HLSL y WGSL con
  comprobación de tipos y reflexión; las salidas de los shaders de
  ejemplo de wgpu pasan glslangValidator y naga), `manipulador`/`gizmo3d`
  (gizmos 3D de mover, rotar y escalar al estilo ImGuizmo, sin GUI),
  `atributo`/`hypermedia` (runtime propio al estilo htmx, probado con
  jsdom, y ayudas de servidor), `teclado`/`input_sim` (simular teclado y
  ratón: X11 con XTest, macOS y Windows) y `tunel`/`wireguard` (protocolo
  de WireGuard con BLAKE2s propio, cookies y ventana anti-repetición;
  interopera con boringtun como iniciador y como respondedor) y
  `certifica`/`acme` (ACME RFC 8555 con ECDSA P-256 propio, CSR y PEM;
  emite y revoca certificados de punta a punta contra Pebble).
- Lote 23 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `enjambre`/`parallel` (paralelismo de datos al estilo Rayon: mapear,
  filtrar, reducir y ordenar en hilos), `marea`/`asyncrt` (tareas, canales,
  select, difusión, semáforos, barreras y cancelación al estilo Tokio),
  `torrente`/`pipeline` (tuberías de manejadores y códecs al estilo Netty,
  con canal embebido para probar), `pizarra`/`canvasobjects` (objetos
  interactivos al estilo Fabric.js: arrastrar, escalar, girar, deshacer y
  JSON), `animacion`/`lottie` (reproductor de Lottie, cruzado con
  python-lottie), `anillo`/`iouring` (io_uring sin liburing: archivos,
  sockets, temporizadores, cadenas y cancelación) y
  `esqueleto`/`skeleton2d` (esqueletos de Spine 3.8 y 4.x con IK, pieles,
  mallas con pesos, atlas y mezclas entre animaciones).
- Lote 22 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `piloto`/`browser` (automatizar Chrome por DevTools al estilo Playwright,
  probado con Google Chrome), `mapeador`/`dbmapper` (ORM sobre SQLite con
  migraciones generadas, relaciones y seguimiento de cambios),
  `determinista`/`fixedphysics` (física 2D en punto fijo, reproducible bit
  a bit, con capturas para rollback), `importa3d`/`meshio` (STL, PLY, OFF,
  OBJ, glTF y 3MF, cruzado con trimesh) y `nodos`/`scenetree` (árbol de
  escena con señales al estilo Godot).
- Lote 21 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `vector`/`vectorgfx` (dibujo al estilo Cairo con salida SVG, PDF y PNG;
  las tres coinciden con rsvg-convert y pdftoppm), `voz_activa`/`vad` (port
  bit a bit del VAD de WebRTC: mismas decisiones que py-webrtcvad),
  `grafia`/`shaping` (moldeado OpenType con GSUB y GPOS, igual que
  HarfBuzz en 45 casos con 5 fuentes), `latido`/`eventloop` (bucle de
  eventos con temporizadores, tubos y TCP sin bloqueo) y `depura`/`dap`
  (cliente del Debug Adapter Protocol, probado contra debugpy).
- Lote 20 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `memoria_rapida`/`redisx` (Redis con RESP3 y clústeres: ranuras, MOVED y
  ASK, tuberías por nodo; probado contra un clúster real), `cartero`/
  `httpclient` (cliente HTTP con interceptores, reintentos y cancelación),
  `bus`/`dbus` (D-Bus completo, interopera con dbus-daemon y dbus-python),
  `contenedor`/`docker` (API del motor de Docker, probada contra dockerd),
  `entorno`/`testcontainers` (contenedores desechables para pruebas) y
  `senal`/`signalr` (cliente de SignalR probado contra ASP.NET Core 8).
- Lote 19 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `cofre`/`embeddb` (base B+tree ACID con copia en escritura y recuperación
  ante caídas), `huesped`/`wasm` (intérprete de WebAssembly, igual que
  Wasmtime), `centinela`/`suricata` (pcap/pcapng y reglas tipo Suricata),
  `buzon`/`zeromq` (ZMTP 3.0, interopera con libzmq) y
  `correo_rapido`/`nats` (cliente NATS probado contra nats-server).
- Lote 18 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `columnas`/`columnar` (Parquet con páginas v1 y v2, diccionario y
  compresión snappy/gzip/zstd/lz4, y Arrow IPC en flujo y archivo; se
  cruzan con pyarrow en ambos sentidos), `empaca`/`bundler` (empaquetador
  de JavaScript con módulos ES y CommonJS, node_modules y "exports",
  enlaces vivos, IIFE/CJS/ESM y compactado; la salida corre en Node igual
  que el original), `optimalla`/`meshopt` (remapeo y fetch idénticos a
  meshoptimizer, caché de vértices de Forsyth y simplificación cuádrica),
  `textura`/`texcompress` (BC1, BC3, BC4, BC5 y ETC1 con DDS y KTX; los
  decodificadores coinciden con texture2ddecoder), `colas`/`amqp` (AMQP
  0-9-1 byte a byte igual que pamqp, con cliente completo),
  `orquesta`/`kubernetes` (kubeconfig, rutas, CRUD, parches, escalar,
  logs, aplicar y watch) y `descubre`/`discovery` (etcd v3 y Consul).
- Lote 17 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `espacial`/`audio3d` (audio 3D con los modelos de distancia, conos y
  Doppler de OpenAL 1.1, paneo con retardo entre oídos y reverberación),
  `mezcla`/`mixer` (FLAC propio para leer y escribir, probado contra
  ffmpeg, y mezcla de pistas con fundidos, paneo y remuestreo),
  `serie`/`serialport` (puertos serie por termios, analizadores de tramas,
  SLIP, COBS y Modbus RTU), `archivo_kv`/`kvstore` (clave-valor en disco
  con árbol LSM, WAL, Bloom, compactación e instantáneas),
  `sin_copia`/`flatbuffers` (esquemas .fbs y formato FlatBuffers, leído y
  escrito igual que la biblioteca oficial), `carga3d`/`gltf` (glTF 2.0 y
  GLB, con salida que pasa el validador de Khronos), `vecinos`/`zeroconf`
  (mDNS y DNS-SD) y `puertos`/`portmap` (UPnP IGD y NAT-PMP).
- Lote 16 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `compacta`/`compress` (zstd completo para descomprimir con FSE, Huffman,
  diccionarios y varios marcos; LZ4 de bloque y marco; Snappy; gzip con
  inflate propio; crc32, adler32 y xxh32; probado contra zstandard, lz4,
  cramjam y gzip de Python), `terminal`/`tui` (búfer, diseño por
  restricciones y widgets al estilo Ratatui), `recolector`/`logpipe`
  (fuentes, transformaciones con un lenguaje remap y destinos como
  Elasticsearch y Loki, al estilo Vector), `proxy`/`reverseproxy` (rutas,
  balanceo round robin/ponderado/menos conexiones/hash de IP, reintentos,
  salud pasiva y activa, límite por cliente y caché), `proceso`/`workflow`
  (flujos durables con historial, temporizadores, señales, sagas y
  versionado, al estilo Temporal) y `conversor`/`docconvert` (markdown,
  html y texto hacia html, LaTeX, markdown, texto, rst, asciidoc y json;
  html igual a markdown-it en los casos de CommonMark).
- Lote 15 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `correo`/`mailer` (SMTP con AUTH y TLS implícito, firma y verificación
  DKIM rsa-sha256 y ed25519-sha256 compatibles con dkimpy), `formatos`/
  `dataformat` (conversión JSON/YAML/TOML/XML/CSV, JSON Pointer, Patch,
  Merge Patch, JSONPath del RFC 9535 y JSON Schema 2020-12 igual que
  jsonschema), `ligero`/`dapper` (micro-ORM con @parámetros, listas en IN,
  mapeo múltiple y lotes), `ensayo`/`vitest` (describir/prueba, ganchos,
  mocks, espías, reloj falso e instantáneas), `estilos`/`tailwind` (CSS de
  utilidades idéntico a Tailwind v4 en 198 reglas y unión como
  tailwind-merge), `extremo`/`trpc` (protocolo de tRPC v11, probado con
  @trpc/client, y tipos de TypeScript), `sistema`/`sysinfo` (CPU, memoria,
  discos, red, procesos y sensores, igual que psutil) y `vigia`/`notify`
  (inotify en Linux y sondeo en el resto).
- `sqlite`: `db_cada_cols` entrega cada fila como lista de [columna, valor]
  en el orden del SELECT (sirve con columnas repetidas).
- Lote 14 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `clave`/`password` (bcrypt y scrypt propios, más Argon2id y PBKDF2 con
  una sola interfaz), `ajustes`/`config` (TOML 1.0 y YAML 1.2 estrictos,
  idénticos a tomllib y ruamel en 350 archivos reales), `caja`/`cache`
  (cachés LRU/LFU con vencimiento, carga y estadísticas; multimapa,
  bimapa, multiconjunto, tabla, rangos, Bloom y limitador de tasa),
  `grafos`/`graph` (Dijkstra, A*, Bellman-Ford, Floyd-Warshall, Yen, Tarjan,
  Kruskal, Dinic, Hopcroft-Karp, PageRank, intermediación y más, igual que
  NetworkX), `navegacion`/`navmesh` (A*, JPS, mapas de flujo y NavMesh con
  embudo), `fichas`/`tokenizers` (BPE y WordPiece compatibles con
  tokenizer.json de Hugging Face), `algebra`/`linalg` (LU, QR, Cholesky,
  valores propios, SVD, pseudoinversa y exponencial, igual que NumPy) y
  `cuaternion`/`quaternion` (Euler en 24 secuencias, slerp y matrices 4×4,
  igual que SciPy).
- Lote 13 de bibliotecas (con alias en inglés y pruebas en ambos idiomas):
  `grafo_api`/`graphql` (servidor GraphQL con SDL, variables, fragmentos,
  directivas e introspección), `api_rapida`/`fastapi` (rutas tipadas,
  validación 422, dependencias, Bearer y OpenAPI 3.1 con /docs),
  `modelo_db`/`orm` (esquemas, consultas y migraciones para SQLite,
  Postgres y MySQL), `documento`/`pdf` (crear y leer PDF con fuentes
  base-14, imágenes y enlaces), `composicion`/`typeset` (documentos con
  párrafos justificados, tablas, markdown y pie "Página X de Y"),
  `bandeja`/`mailbox` (MIME, IMAP y POP3), `consenso`/`raft` (Raft con
  red simulada) y `buscador`/`fulltext` (BM25, raíces en español e
  inglés, tolerancia a errores, frases y facetas).
- `sqlite`: los nombres de columnas se leen tras el primer paso, así ya no
  quedan viejos después de un `ALTER TABLE`.
- `planilla` y `consulta_archivos`: el separador interno ya no usa el
  texto literal "\u0001".
- `rastreo`/`glob`: recorrer carpetas y buscar con comodines (`**`, `{a,b}`,
  `[a-z]`). El lenguaje suma `listar_carpeta`, `es_carpeta` y `crear_carpeta`
  (como `mkdir -p`).
- **Textos:** una coma fuera de paréntesis dentro de una llave tampoco
  interpola, así los globs (`"*.{cfv,txt}"`) se escriben tal cual.
- **Lote 6 (bilingüe):** `regla`/`validator` (formularios campo a campo,
  RUT chileno), `permisos`/`rbac` (roles con herencia, dominios, denegar y
  condiciones ABAC), `interruptor`/`flags` (feature flags con despliegue
  gradual estable y variantes A/B), `telefono`/`phone` (E.164, móvil/fijo,
  WhatsApp), `indicadores`/`ta` (SMA, EMA, RSI de Wilder, MACD, Bollinger,
  ATR, estocástico), `derivados`/`quant` (Black–Scholes con griegas,
  volatilidad implícita, binomial, bonos, VAN/TIR, amortización),
  `ruido`/`noise` (Perlin, simplex, celular, fractal) y
  `diagnostico`/`diagnostics` (errores con el código subrayado).
- **Lote 7 (bilingüe):** `segundo_factor`/`totp` (TOTP/HOTP con los vectores
  de los RFC 6238 y 4226), `metricas`/`metrics` (formato Prometheus),
  `gramatica`/`parser` (combinadores con precedencia y errores con
  línea/columna), `mosaico`/`tilemap` (Tiled, colisiones, A*),
  `dialogo`/`dialogue` (narrativa con condiciones y variables),
  `geometria`/`geo` (haversine, polígonos, envolvente, GeoJSON),
  `cronometro`/`bench` (benchmarks con estadística) y `paseo`/`paseto`
  (PASETO v4.public, verificado con el vector oficial).
- **`a_numero` y JSON:** aceptan exponentes (`"2.5e1"`) y redondean una sola
  vez, igual que los literales del compilador.
- **Lote 5 (bilingüe):** `indice`/`search` (texto completo con BM25, pesos
  por campo, tildes, plurales, prefijos y exclusiones), `vecindad`/`vectors`
  (k vecinos por coseno, euclídea o punto, con filtros), `numerica`/`numeric`
  (estadística, regresión, FFT, integrales y raíces), `aprende`/`ml`
  (k-medias, k vecinos, regresión lineal y logística, métricas),
  `elenco`/`ecs` (entidades, componentes, sistemas y eventos),
  `pregunta`/`prompt` (preguntas en la terminal con validación),
  `tabla`/`dataframe` (filtrar, agrupar, unir, CSV) y `flex`/`flexbox`
  (diseño Flexbox completo).
- **Lote 4 (bilingüe):** `paquete_bin`/`msgpack` (MessagePack con vectores
  de la especificación y límites contra mensajes hostiles), `css`
  (minificador y analizador), `subida`/`multipart` (formularios con
  archivos, nombres seguros, límites), `cola`/`queue` (trabajos con
  prioridad, retrasos, reintentos y guardado), `calco`/`mapper` (mapeo
  declarativo), `contrato`/`openapi` (OpenAPI 3.1 desde los esquemas),
  `cosecha`/`scrape` (HTML real con selectores CSS) y `matriz`/`ndarray`
  (N dimensiones, difusión, producto matricial).
- **Números decimales:** los literales se redondean una sola vez (antes
  `123.456` o `1e300` podían quedar a 1 ulp); mostrar un subnormal como
  `5e-324` ya no falla, y `bytes_entero` acepta decimales enteros como `2^53`.
- **Textos:** una llave con `:` o `;` dentro no interpola, así CSS
  (`"a{color:red}"`) y objetos de JS (`"{a: 1}"`) se escriben tal cual.
- Las pruebas de bibliotecas se llaman `prueba_*.cfv` para que nunca tapen
  a un módulo al importarlo.
- **Lote 3 (bilingüe):** `esquema`/`schema` (validación con rutas de error y
  mensajes en ambos idiomas), `freno`/`ratelimit` (cubeta de fichas por
  clave, cabeceras RateLimit-*), `casco`/`helmet` (CSP, HSTS, nosniff,
  anti-clickjacking, sin inyección de cabeceras), `idiomas`/`i18n` (claves
  anidadas, plurales, respaldo, números por idioma), `ficticio`/`faker`
  (datos reproducibles, RUT válido, dominios reservados), `xml` (sin
  DOCTYPE/ENTITY: nada de XXE), `reloj`/`cron` (próxima ejecución sin
  recorrer minuto a minuto, desfase horario) y `vitrina`/`rich` (tablas,
  paneles y árboles con anchos Unicode correctos).
- **Textos:** una llave doble `{{` ya no interpola, así las plantillas
  (`"{{nombre}}"`, `"{{#si x}}"`) se escriben sin espacios ni escapes.
- Nuevas funciones del lenguaje: `escribir(v)` (sin salto de línea) y
  `variable_entorno(nombre)`.

## 4.9.0 — 2026-11-21

- **Java dentro de C-Forge** (`importar "java"`, JNI): `java_iniciar`,
  `java_estatico`, `java_nuevo`, `java_metodo`, `java_soltar`; las
  excepciones de Java llegan como errores capturables con su mensaje.
- **C# / .NET dentro de C-Forge** (`importar "dotnet"`, hostfxr):
  `dotnet_iniciar`, `dotnet_funcion` (métodos `[UnmanagedCallersOnly]`),
  `dotnet_llamar` y `dotnet_llamar_texto`.
- **TypeScript:** `cforge bindgen archivo.d.ts --lib paquete` genera las
  declaraciones `extern "npm:…"` (uniones, opcionales, `export default`).
- Interoperabilidad documentada en el README, `capabilities.json` y
  `c-forge.org/llms.txt`; prueba `tests/interop` (Java y C#) en el CI.

- **Paquetes npm** en `--target wasm`: `extern "npm:lodash" funcion
  kebabCase(t: texto): texto` importa el paquete solo (Node.js desde
  `node_modules`; en el navegador, el empaquetador o esm.sh). Funciona con
  paquetes CommonJS y ESM (`como "default"` para la exportación por
  defecto); si falta el paquete, el error dice qué instalar.

## 4.8.0 — 2026-11-21

- **`cforge bindgen cabecera.h [--lib nombre] [-o modulo.cfv]`**: genera un
  módulo C-Forge con las funciones (`extern`), constantes (`#define`
  numéricos y de texto, `enum`) y tipos de una cabecera C, siguiendo los
  `#include "…"` locales y desenvolviendo macros como `ZEXPORT` u
  `OF((…))`. Sirve para C y para Rust, C++ o Zig con interfaz C. Probado con
  zlib (86 funciones) y SQLite (329). Lo que `extern` no puede declarar
  (float de 32 bits, structs por valor, `...`, más de 6 enteros) se omite
  con un comentario. También como biblioteca: `importar "bindgen"`.

## 4.7.0 — 2026-11-21

- **Web sin JavaScript ni CSS aparte** (`importar "navegador"`):
  `nav_evento("tecla" | "id" | "origen" | "destino" | "x" | "y" | "valor")`
  con los datos del evento, `nav_al_tecla("Escape", f)`,
  `nav_al_soltar(origenes, destinos, f)` (arrastrar y soltar con
  delegación, también para elementos creados después) y `nav_css(…)`.
  `cforge build --target wasm --html` genera la página. Ejemplo
  `ejemplos/web/tablero` y prueba en Chromium real en el CI.
- WebAssembly: las funciones de la biblioteca estándar y del runtime ya no
  son raíces (solo las del usuario): módulos algo más chicos.

- **Parámetros `entero` probados:** se comprueban una sola vez al entrar a
  la función (error de tipos claro y capturable si llega otra cosa) y, si el
  cuerpo solo les reasigna enteros, sus operaciones y comparaciones se
  emiten sin volver a comprobarlos. Las variables `sea x: entero = …` también
  quedan probadas. Primos con tipos (`benchmarks/08_primos_tipados.cfv`):
  ~43 → ~35 ms con `--release`.
- Corregido: los tipos de los parámetros de cierres y métodos se alineaban
  con el nombre oculto (la función o `esto`) en vez del parámetro.

## 4.6.0 — 2026-11-19

- **`Ok(v)` / `Error(e)` y `Alguno(v)` / `Ninguno`** de primera clase,
  integrados con `?`, y **`coincidir`** (`match`): expresión con patrones de
  variante, de valor y `_`.
- **`async funcion` / `await`** (también `asincrona` / `aguardar`) sobre las
  tareas con hilos nativos; los errores se relanzan en el `await`.
- **Versionado semántico en paquetes:** `@^1.2.0` y `@~1.2.0` eligen el tag
  más alto que cumple; `cforge.lock` guarda commit, SHA-256 del árbol y tag,
  y compilar verifica la integridad.
- **`cforge test --coverage`** (cobertura de líneas, también si una prueba
  falla) y **`cforge doc`** (Markdown o HTML desde los comentarios `///`).

- **Seguridad:** todas las reservas de píxeles y audio (PNG, JPEG, BMP,
  lienzos, z-buffer, PCM) pasan por `md_buffer_seguro` con aritmética
  saturada. `cforge add` rechaza antes de separar la especificación
  cualquier carácter fuera de `[A-Za-z0-9._/-]` y una `@` (secuencias
  `%2e`/`%2f`/`%5c`, `\u002e`, barras invertidas, bytes nulos) y valida el
  alias de `--como`. Vectores nuevos en `tests/seguridad`.

## 4.5.0 — 2026-11-19

- **Seguridad:** endurecimiento contra entradas hostiles tras una auditoría
  ofensiva (detalle en `SECURITY.md`): `cforge add` sin path traversal,
  límites de imágenes y de descompresión, servidor HTTP con límites,
  timeouts y rechazo de smuggling, WebSocket con límites y validación RFC
  6455, TLS 1.2+ con suites AEAD, borrado de secretos con barrera de memoria,
  tope de anidamiento en el parser y JPEG progresivo con bandas validadas.
- **`byte_en`** fuera de rango ahora es un error capturable.
- **`zlib_descomprimir`, `gzip_descomprimir` e `inflar`** aceptan un límite
  de salida; **`servidor_http_limites`** y **`ws_limites`** configuran los
  del servidor.
- Pruebas `tests/seguridad` (las tres plataformas) y `ataques.py` (CI).
- **TLS 1.3 en Windows:** Schannel con `SCH_CREDENTIALS` (TLS 1.3 y 1.2,
  cifrados AEAD, SSL 2/3 y TLS 1.0/1.1 desactivados), respaldo automático a
  `SCHANNEL_CRED` en Windows anteriores a 1809 y mensajes de sesión de TLS
  1.3 con el host real. Nueva **`tls_version(t)`**; el CI de Windows exige
  `TLSv1.3`.
- **`--release` más rápido** (benchmark de enteros: 73 → ~45 ms; listas y
  mapas ×2): plegado de constantes, reducción de fuerza (× / % por potencias
  de 2 → desplazamientos y máscaras en x64, ARM64 y WASM), comparación y
  salto fusionados, mirilla que quita cargas tras un guardado, marco
  principal sin celdas cuando no hay cierres, asignador con máscara de
  listas libres y concatenación de enteros sin texto intermedio.
- **GC:** corregida una corrupción latente — con una arena de 64 MiB llena,
  limpiar su mapa de marcas pisaba un byte de la arena vecina. Prueba de
  regresión `tests/memoria/arena_llena.cfv`.
- **Búferes:** `ws_recibir` reutiliza un búfer por conexión, desenmascara en
  el sitio (de a 8 bytes) y no copia los mensajes de una sola trama
  (`bytes_bufer`, `net_recibir_en`, `bytes_desenmascarar`); `db_insertar` y
  `db_actualizar` reutilizan el SQL validado (20 000 inserciones: 490 → 293
  ms); `motor_textura` cachea por ruta (`motor_textura_olvidar`) y las
  cachés de juego tienen tope; inflar copia de a 8 bytes (×2) y deflate
  compara coincidencias de a 8 bytes; validación temprana de índices WASM
  (< 2^32).
- **`CFORGE_MAPA=archivo`** escribe el mapa de símbolos del ejecutable ELF
  (para perfiladores).

## 4.4.0 — 2026-11-18

- **Criptografía estable:** ChaCha20-Poly1305, XChaCha20, AES-256-GCM,
  X25519, Ed25519, BLAKE2b, BLAKE3, Argon2id, SHA-384/512, HKDF y RSA-OAEP en
  C-Forge puro, con vectores oficiales en CI; API sin nonces manuales,
  contraseñas PHC y JWT con `exp`.
- **Bases de datos estables:** SQLite con caché de sentencias, `?N` y
  `:nombre`, BLOB, transacciones anidadas, pool e identificadores validados;
  MySQL 8 con `caching_sha2_password` completo (RSA).
- **Gráficos y juegos estables:** `imagen` (PNG, JPEG, BMP, zlib), `graficos`
  (2D con antialiasing y 3D por software), `fuente` (TrueType), `modelo`
  (OBJ y primitivas), física 2D/3D de verdad, audio con mezclador y salida
  SDL2, OpenGL con texturas. Igual bit a bit en todas las plataformas.
- **WebAssembly estable:** más rápido (saltos directos y paso al código
  optimizado de V8), validación de cada `.wasm` en CI, `nav_mostrar_lienzo` y
  ejemplo `ejemplos/web/cubo3d`.
- **Lenguaje:** `m["k"] ?? defecto` ya no falla con claves ausentes;
  `__ccall`/`c_llamar` admiten hasta 10 argumentos (también en ARM64);
  JSON guarda los números con 15 cifras.

## 4.3.0 — 2026-11-18

- **WebAssembly (`cforge build --target wasm`):** nuevo backend
  `gen_wasm.cfv` sobre la misma capa `gen.cfv`. Genera `app.wasm`, el
  cargador `app.mjs` (navegador y Node.js) y `app.d.ts`. 28 de las 29 suites
  del lenguaje pasan en Node.js (la otra usa librerías C).
- **`extern "js"`** y llamadas de JavaScript a funciones de C-Forge
  (`cf.llamar("nombre", n)`).
- **`stdlib/navegador.cfv`:** DOM, eventos, animación, lienzo 2D y partículas
  WebGL2. Ejemplo: `ejemplos/web/particulas`.
- **c-forge.org:** la física de las partículas del sitio está escrita en
  C-Forge (`site/forja/forja.cfv`) y corre en WebAssembly.
- **`cociente(a, b)`** (división entera) y **`bits_y`, `bits_o`, `bits_xo`**,
  en línea entre enteros; `lista[i]` y `lista[i] = v` en línea.
- **`lista_direccion(l)`** para compartir los elementos de una lista sin
  copiarlos.

## 4.2.0 — 2026-11-18

- **`cforge repl`:** consola interactiva con estado (variables, funciones de
  varias líneas, `:programa`, `:limpiar`); una expresión suelta muestra su
  valor y los errores no cortan la sesión.
- **Interpolación estricta:** `{` interpola solo si la sigue una letra, `_` o
  `(` y cierra en la línea; JSON y GLSL ya no necesitan `\{`.
- **Notación científica:** `1e5`, `2.5e-3`, `6.02E+23`.
- **Recolector de basura:** marcado y barrido conservador sobre el asignador
  propio (raíces: globales, variables de nivel superior y pila del
  lenguaje), con bloques reciclados en cero y división de bloques libres.
  2 M iteraciones creando textos: de 1,7 GB a 9 MB de pico; un servidor HTTP
  con 10 000 solicitudes: de 231 MB a 8,6 MB. `memoria_estadisticas()`,
  `CFORGE_GC=0` (desactivar) y `CFORGE_GC_ESTRES=1` (pruebas). No recolecta
  mientras haya hilos de `tarea()` vivos.
- **Verificador de tipos estáticos:** `cforge check`, `build` y el LSP
  detectan antes de ejecutar los errores de tipo con anotaciones (`sea x:
  numero`, parámetros y retorno) e inferencia local (`sea n = 5`, si la
  variable no se vuelve a asignar): asignaciones, argumentos, valores de
  retorno, operadores (`texto - numero`, comparar lista con número),
  condiciones y `no` que no son booleanas. Lo que no se conoce sigue siendo
  dinámico (tipado gradual): ningún programa válido deja de compilar.
- **Velocidad:** `+ - * %` y comparaciones de enteros en línea (sin llamar
  al runtime), enteros probados por el verificador sin comprobar etiquetas y
  condiciones booleanas de una instrucción. Primos hasta 200 000 + fib(30):
  de 460 ms a 73 ms (Java 21: 67 ms, gcc -O2: 25 ms).
- **`cforge build --release`:** elimina las funciones que el programa no usa
  (dos pasadas). "hola": de 231 KB a 34 KB en Linux.
- **Punteros seguros:** `*T` nunca es nulo y `?T` / `?*T` se comprueba antes
  de usarse (`si (q) |nodo| { … }` o `si (q != nulo)`); los errores salen en
  `cforge check`, `build` y el LSP.
- **`comptime`:** `comptime(expr)` y `comptime { … }` se ejecutan al compilar
  y quedan como literales; genéricos `comptime T` verificados por llamada.
- **WebSocket real (RFC 6455)** en `stdlib/red.cfv`: cliente (`ws_conectar`,
  `ws_conectar_url`) y servidor (`ws_aceptar` sobre `servidor_http_*`),
  texto, binario, fragmentación, ping/pong y cierre con código. Reemplaza el
  atajo por UDP.
- **PostgreSQL nativo** (`stdlib/postgres.cfv`): protocolo v3 sin libpq,
  SCRAM-SHA-256 (con verificación de la firma del servidor), MD5, consultas
  con parámetros por el protocolo extendido y tipos convertidos.
- **MySQL / MariaDB nativo** (`stdlib/mysql.cfv`): protocolo 4.1,
  mysql_native_password y caching_sha2_password (autenticación rápida),
  parámetros `?` escapados. La autenticación completa de caching_sha2 sin TLS
  (RSA) no está soportada.
- **Runtime:** `cfv_sha1`, `sha1_bytes`, `sha256_bytes`, `hmac_sha256_bytes`,
  `pbkdf2_sha256`, `bytes_entero`, `bytes_leer_entero`, `bytes_xor`,
  `bytes_buscar`, `bytes_de_hex`, `hex_de_bytes`, `net_recibir_exacto`,
  `servidor_http_tomar_conexion`.
- **`docs/GLOBALES.md`:** mapa de las casillas globales del runtime. Corrige
  dos choques de 4.1: las tablas de AES usaban la caché de `argv` en Windows
  (ahora casilla 15) y el handle de libssl la casilla de `sys_casilla` (16).

## 4.1.0 — 2026-11-18

- **Biblioteca estándar completa en C-Forge:** los 35 módulos de `stdlib/`
  cargan con el compilador nativo; `stdlib/PENDIENTES` desaparece.
- **Red:** cliente HTTP/1.1 (`http_solicitud`, chunked, redirecciones,
  cabeceras en un mapa), TCP (`net_*`), UDP (`udp_*`) y DNS propio en Linux
  (`/etc/hosts` y consulta A por UDP); `getaddrinfo` en macOS y Windows.
- **HTTPS:** `stdlib/tls.cfv` con OpenSSL 3/1.1 (Linux, macOS con
  `openssl@3`) y Schannel (Windows), verificando certificados y nombre.
- **SQLite:** `stdlib/sqlite.cfv` y `db.cfv` sobre la biblioteca del sistema
  (`libsqlite3`, `/usr/lib/libsqlite3.dylib`, `winsqlite3.dll`).
- **OpenGL 3.3 core:** `runtime/gl3d.cfv` (shaders, VBO, uniformes,
  profundidad, `glReadPixels`) y `gl_ventana`; matrices con trigonometría real.
- **Cripto:** `hmac_sha256`, AES-256-CBC compatible con OpenSSL y
  `crypto_rand_bytes` con el generador del sistema.
- **Lenguaje y runtime:** `lista + lista`, `__ccall` con la ABI de Windows y
  hasta 8 argumentos, `c_llamar`, `c_f32`, `c_cadena`, `c_leer64`; nombres de
  3.x que faltaban (`subarray`, `separar`, `unir`, `texto_subcadena`, …).
- Correcciones en módulos que estaban rotos en 3.x: `redis` (respuestas con
  CRLF), `auth` (OAuth con `http_solicitud`), `db_actualizar`/`db_eliminar`
  devuelven filas afectadas, el ejemplo de `gl`.

## 4.0.0 — 2026-11-18

- **100 % C-Forge: se retiró el C++.** El intérprete `cforgev.cpp`
  (`cforge-clasico`), el Stage 0 en C++20, `include/` y la cadena de
  arranque antigua (compilador Core, backends `bootstrap/direct`) salen del
  repositorio. La semilla `bootstrap/semilla/cforge-linux-x64` compila
  `cforge` (Stage 2 = Stage 3); Makefile, CI, release, Docker, `.deb`,
  Homebrew e instaladores usan solo C-Forge. Releases nuevas: Linux ARM64
  (`.tar.gz` y `.deb`) y macOS Intel.
- `cforge test`, `cforge new` (alias de `init`), `cforge doctor`,
  `paralelo(f, lista)`, `tiempo_actual()` y los
  alias `file_write` / `file_read`.
- **Pendiente para 4.1:** 14 módulos de la stdlib que usaban funciones del
  intérprete C++ (`stdlib/PENDIENTES`: cripto, bases de datos, cliente
  HTTP/TLS, WebSocket, UDP, OpenGL, audio…), un recolector de basura para
  cadenas temporales y `cforge repl`.

- **Backend nativo ELF sin libc** (`bootstrap/nativo/`): código máquina x86-64
  directo con marcos de pila y recursión; ejecutables estáticos de pocos KB.
- **Runtime 100 % C-Forge** (`runtime/`): syscalls de Linux aisladas en
  `sys_linux.cfv`, asignador propio sobre `mmap` con listas libres, textos y
  listas dinámicas, archivos y formato de decimales.
- **Primer hito de autoalojamiento**: el lexer de C-Forge escrito en el
  dialecto nativo produce los mismos tokens que el lexer Core.
- `make nativo-check` y job de CI "Backend nativo (Linux, sin libc)".
- **Compilador autoalojado** (`bootstrap/nativo/cforge_self.cfv`): compilador
  de una pasada escrito en el dialecto nativo que se compila a sí mismo.
  Stage 2 = Stage 3 byte por byte, sin libc ni C++ (`make autoalojado-check`).
- **Listas y mapas nativos** en el compilador autoalojado: valores dinámicos
  etiquetados, `runtime/map.cfv` (tabla hash) y `runtime/dyn.cfv`. Las pruebas
  de colecciones de la suite pasan compiladas a ELF sin libc.
- **Clases nativas** en el compilador autoalojado: clases, estructuras,
  herencia, `super`, interfaces, despacho dinámico de métodos, palabras clave
  en inglés y errores con `archivo.cfv:línea`.
- **Funciones anónimas y errores nativos**: cierres con captura por
  referencia, globales, `intentar`/`capturar`/`finalmente`/`lanzar`, `??`.
  15 de 25 pruebas de la suite compiladas a ELF sin libc.
- **Biblioteca estándar nativa** (`runtime/biblioteca.cfv`, JSON y regex en
  `runtime/lenguaje.cfv`), interpolación de textos y `si(c, a, b)`:
  24 de 25 pruebas de la suite compiladas a ELF sin libc.
- **`extern` nativo**: `cforge_self` genera ELF dinámicos por sí mismo
  (PT_INTERP, PT_DYNAMIC, GOT, ABI System V). **25 de 25 pruebas de la suite
  compiladas por el compilador autoalojado.**
- **`cforge` 100 % C-Forge en Linux**: CLI nativo (`run`, `build`, `check`)
  con runtime incrustado, semilla de arranque sin C++ verificada en CI, y
  releases/instalador que distribuyen el compilador nativo como `cforge`
  (con `cforge-clasico` para lo que aún no es nativo).
- **22/22 `ejemplos/` con el compilador nativo**: `extern` genérico con
  `dlopen` (SDL2, sqlite3, cualquier `.so`), hilos reales con `clone` y
  `futex`, canales y mutex, servidor HTTP con sockets, SDL2 en C-Forge,
  `?.`, ternario, `expr?`, genéricos, valores por defecto, variádicos,
  `inseguro` con punteros verificados y atributos `#[...]`.
- **Windows x86-64 100 % C-Forge**: backend PE64 con IAT, ABI x64 de
  Windows, `runtime/sys_windows*.cfv`, hilos con `CreateThread`, Winsock y
  `extern` con `LoadLibrary`. En Windows real: Stage 2 = Stage 3 = compilación
  cruzada desde Linux; 25/25, 32/32 y 22/22.

## 3.7.3 — extern C + idioma del programa

- **FFI con C**: `extern "libreria" funcion nombre(p: tipo): tipo` carga la
  librería (dlopen / LoadLibrary) y llama con la ABI de C de la plataforma.
  Tipos: entero, largo, numero, texto, puntero, booleano, vacio (y sus nombres
  en inglés). `"libc"` y `"libm"` se resuelven solos. Hasta 8 parámetros, sin
  variádicas. Prueba `24_extern_c.cfv`.
- **Idioma del programa**: si predominan las palabras clave en inglés, los
  booleanos/nulo se muestran como true/false/null y los errores comunes en
  inglés. Prueba `25_idioma_ingles.cfv`.
- **docs/SPEC.md**: especificación oficial con estado real de cada pieza.
- Ejemplos de `extern` en c-forge.org (Aprende / Learn).

## 3.7.2 — sintaxis bilingüe + nuevo c-forge.org

- **Sintaxis bilingüe**: las palabras clave en inglés (`let`, `function`,
  `return`, `if`, `else`, `while`, `for`, `in`, `try`, `catch`, `throw`,
  `class`, `this`, `import`, `break`, `continue`, `and`, `or`, `not`, `true`,
  `false`, `null`, `print`, `assert`) son alias exactos del español y se pueden
  mezclar en un mismo archivo. Tras un `.` no se traducen.
- **Funciones integradas en inglés**: `length`, `append`, `sort`, `upper`,
  `lower`, `replace`, `to_text`, `to_number`, `json_parse`, `json_stringify`,
  `json_pretty`, `json_valid`. Si el programa define una función o variable con
  ese nombre, se usa la suya.
- **c-forge.org rehecho**: sin inicio de sesión ni panel; páginas Inicio y
  Aprende generadas desde el repo. Ejemplos, versión, estado y novedades salen
  de fuentes verificables y `site/verificar.sh` los comprueba en CI.
- **Corrección**: una función definida por el programa ya no queda tapada por
  una integrada con el mismo nombre (p. ej. `dividir`, `contiene`).
- `capabilities.json`: multiplataforma pasa a estable (CI verde en Linux,
  macOS y Windows).

## 3.7.1 — instalación en un comando + Windows estable

- **install.sh único** (repo y c-forge.org): descarga el binario de GitHub
  Releases, verifica SHA-256 y compila desde fuente si no hay binario para la
  plataforma. Instala en `~/.local` si no hay `sudo`.
- **install.ps1** nuevo para Windows: `irm https://c-forge.org/install.ps1 | iex`.
- **Stdlib automática**: `cforge` busca la stdlib junto al ejecutable; ya no se
  necesita `CFORGE_STDLIB`.
- **Windows**: el fallo de la suite con MSVC era la pila de 1 MB; se enlaza con
  64 MB y la suite completa vuelve a ser obligatoria en CI y release.
- **macOS x86-64 nativo (Mach-O)**: `--target macos`, escritor Mach-O propio
  enlazado a `libSystem.B.dylib`, `runtime/sys_macos*.cfv` y CI en macOS real
  (Stage 2 = Stage 3 = compilación cruzada; 25/25, 32/32, 22/22).
- **Capa intermedia del generador** (`gen.cfv`, `gen_x64.cfv`, `gen_a64.cfv`)
  y **backend AArch64**: `--target macos-arm64` (Mach-O PIE con firma ad-hoc
  SHA-256 propia) y `--target linux-arm64`. Apple Silicon: Stage 2 = Stage 3
  = compilación cruzada desde Linux y Windows; 25/25, 32/32, 22/22.
- **Gestor de paquetes**: `cforge init`, `cforge add usuario/repo[@ref]`,
  `cforge remove`, `cforge install`, `cforge.toml` y `cforge.lock`; caché
  global de descargas de GitHub e `importar "alias"` / `"alias/modulo"`.
- **`cforge fmt`** (formateador idempotente que conserva los tokens) y
  **`cforge lsp`** (diagnósticos, autocompletado, definición, información y
  formateo), con la extensión de VS Code como cliente del servidor (`.vsix`).
- **Apple**: `cforge build --lib` (`.a` + `.h` de las funciones `#[Exportar]`),
  `--target ios-arm64` / `ios-sim-arm64`, `cforge xcode-init` (regla de
  Xcode, cabecera puente para Swift, `CForge.xclangspec`) y `stdlib/apple.cfv`
  (puente con Objective-C).
- **CI**: smoke test con rutas absolutas; se elimina `build-native.yml`
  (duplicado).
- **Web**: c-forge.org vive en `site/` y se despliega en Cloudflare Pages; se
  quitan comandos de brew/winget/scoop que no existían.
- Repositorio oficial: `VemorisSoftware/cforge`.

## 3.7.0 — CLI completo + versión centralizada + SDL2 estable + release automatizado

- **Versión centralizada**: Makefile es la única fuente de verdad para VERSION.
  `cfv_version()` lee la constante compilada; `--version` y el REPL son siempre
  coherentes. Procedimiento de bump documentado en Makefile.
- **CLI completo**: añadidos `cforge new <nombre>`, `cforge init` y `cforge doctor`.
  - `new` crea directorio, `main.cfv` y `cforge.json` en un solo paso.
  - `init` genera `cforge.json` en el directorio actual sin sobrescribir archivos.
  - `doctor` diagnostica versión, CFORGE_STDLIB, compilador C++ disponible,
    OpenSSL y SQLite.
- **SDL2 estable**: corregido "índice de lista inválido" en `sdl_eventos()` causado
  por el despacho del API antiguo que intentaba leer argumentos vacíos.
  Todos los eventos pasan ahora por el despacho dlopen unificado.
  `sdl_quiere_salir` y el bucle de evento de trafico_visual.cfv usan try/catch
  para claves ausentes en eventos de teclado.
- **release.yml**: artefactos versionados (`cforge-3.7.0-linux-x64.tar.gz`, etc.),
  validación de que el tag coincide con Makefile VERSION, generación de
  `release-manifest.json` para c-forge.org.
- **install.sh**: auto-detecta la versión más reciente desde la GitHub Releases API;
  fallback a 3.7.0 si la red no está disponible. Añadidos `new`, `init` y `doctor`
  al texto de ayuda post-instalación.
- **capabilities.json**: actualizado a 3.7.0; scope de `native-cli` refleja los
  comandos reales implementados.
- **Extensión VS Code 3.7.0**: CHANGELOG reescrito con información real; eliminadas
  referencias a puentes Java/Python/JS que no existen en esta versión.
- Herramientas de tipo y compilación escritas en C-Forge (`cftype.cfv`, `cfpkg.cfv`);
  los archivos Python anteriores (`cftype.py`, `cf2c.py`) no forman parte del
  repositorio — toda la toolchain es autónoma.

## 3.2.0 — dominio oficial + concurrencia real + compilación nativa

- Dominio oficial adquirido: **c-forge.org**
- Concurrencia real con `std::thread`: `hilo_crear`, `hilo_esperar`, `hilo_id`, `hilo_activo`.
- Mutex reales: `mutex_crear`, `mutex_bloquear`, `mutex_desbloquear`, `mutex_intentar`.
- Canales thread-safe integrados con el sistema de hilos.
- Soporte Unicode avanzado: bytes ≥ 0x80 aceptados en identificadores.
- Herramientas de tipo e introspección implementadas en `.cfv`.
- LSP básico funcional en la extensión VS Code.
- BDD testing stdlib (`describir/cuando/entonces`).
- Backends directos (Mach-O ARM64, ELF x64, PE x64) en estado parcial.

## 2.6.0 — primer núcleo estable

- Eliminados de las dos fuentes C++ los puentes heredados de Python, Java/JNI y
  JavaScript.
- Motor y CLI unificados bajo el ejecutable `cforge`.
- Biblioteca activa reducida a 31 módulos `.cfv` que pasan sintaxis y carga.
- Suite nativa ampliada a 15 archivos `.cfv`.
- Parser JSON endurecido frente a entradas truncadas, tokens inválidos y datos
  sobrantes.
- Construcción oficial reducida de 292 avisos a cero en el entorno local.
- Gate reproducible para build, sintaxis, carga real de 31 módulos, pruebas,
  CLI, entradas dañadas, ASan/UBSan, emisores directos e instalación aislada.
- Empaquetado Homebrew y Debian migrado al motor nativo, sin Python.
- Flujos de CI y release renovados para compilar el motor nativo en macOS,
  Linux y Windows.
- Backends directos reclasificados correctamente como prototipos limitados a
  `mostrar("texto")`.
- Artefactos históricos, caches y módulos incompletos retirados del árbol
  activo de forma recuperable.
- Runtime, CLI, JSON y núcleo de biblioteca declarados estables; red, bases de
  datos, criptografía, gráficos, backends completos y autoalojamiento conservan
  explícitamente sus estados experimental, parcial o planeado.

Las versiones anteriores mezclaban prototipos y afirmaciones no respaldadas.
Su historial permanece disponible en Git, pero no define las capacidades del
producto actual. La fuente de verdad es `capabilities.json`.
