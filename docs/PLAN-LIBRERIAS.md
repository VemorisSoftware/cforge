# Plan de librerías de C-Forge

[Español](PLAN-LIBRERIAS.md) · [English](PLAN-LIBRERIAS.en.md)

**Meta:** que las librerías de C-Forge sean mejores que las de Rust y C++,
medido honestamente. Go, Python y los demás sirven solo de referencia.

**Estado:** aprobado el 20 dic 2026, con las decisiones del §3. Nada de esto cambia la stdlib ni el
compilador: la stdlib se está pasando al modelo de propiedad en la 6.29 y no
se toca hasta que termine. El inventario completo, módulo por módulo, está en
[LIBRERIAS.md](LIBRERIAS.md).

## Reglas

- Ningún cambio al compilador ni publicación de versiones de C-Forge desde
  este trabajo: eso es del chat principal. Lo que una librería necesite del
  lenguaje va como issue (§6).
- Ramas propias (`librerias/…`), PR con squash, commits como Vemoris Software.
- «Mejor que» solo con medición reproducible (§4). Lo que no se midió dice
  **sin medir**.
- Criptografía sin auditoría externa: **no apta para producción**, y así lo
  dice su documentación.
- Todo en español y en inglés.

## 1. Lo que hay hoy (resumen del inventario)

| | |
|---|---:|
| Archivos en `stdlib/` | 486 |
| Módulos con implementación | 269 |
| Alias en inglés (solo traducen nombres) | 217 |
| Nivel A: ≥ 30 aserciones y vectores oficiales | 10 |
| Nivel B: ≥ 10 aserciones | 156 |
| Nivel C: 1 a 9 aserciones | 80 |
| Nivel D: sin aserciones propias | 23 |
| Con vectores oficiales en sus pruebas | 56 |
| Que cargan una biblioteca del sistema | 34 |

Lo bueno: la amplitud. Ni el `std` de Rust ni el de C++ traen HTTP, JSON,
bases de datos ni TLS; C-Forge trae 269 módulos, casi todos escritos en
C-Forge sin dependencias. Lo que falta: **profundidad medida**. Solo 10
módulos tienen pruebas fuertes con vectores oficiales, ningún módulo tiene
una medición publicada contra su equivalente de Rust o C++ (salvo JSON en
`benchmarks/comparativa`), y ninguno tiene página de documentación con
ejemplos probados.

## 2. Comparación por área

Primero contra lo mejor de Rust y de C++. «Distancia» es una estimación del
trabajo que falta para superarlas; **ninguna cifra de esta sección es una
medición**, salvo donde se cita una.

### Criptografía

| | |
|---|---|
| **Mejor de Rust** | RustCrypto (primitivas en Rust puro, `ml-kem` y `ml-dsa` incluidos) y `aws-lc-rs`/`ring` (ensamblador, aceleración por hardware) |
| **Mejor de C++** | OpenSSL 3.5 (C; ML-KEM, ML-DSA y SLH-DSA desde abril de 2025, X25519MLKEM768 por defecto en TLS) y BoringSSL |
| **Tenemos** | SHA-1/256/384/512, BLAKE2b, BLAKE3, HMAC, HKDF, AES-128/256-GCM, ChaCha20-Poly1305 y XChaCha20, X25519, Ed25519, ECDSA P-256/P-384, secp256k1, RSA (OAEP, PSS, PKCS#1 v1.5), Argon2id, bcrypt, scrypt, PBKDF2, Noise, TLS 1.3 propio (`blindaje`), QUIC, PASETO, TOTP. `crypto` tiene 67 aserciones con vectores de RFC 8439, 7748, 8032, 7693, 5869, 4231, 9106 y NIST GCM. |
| **Nos falta** | Vectores de Wycheproof y NIST CAVP/ACVP completos; **tiempo constante comprobado** (no hay ninguna medición); post-cuánticos (ML-KEM, ML-DSA, SLH-DSA, híbrido X25519MLKEM768 en `blindaje`); SHA-3/SHAKE como API pública; Ed448/X448; HPKE; aceleración por hardware (AES-NI, PCLMULQDQ, SHA-NI, extensiones de ARMv8); auditoría externa. |
| **Distancia** | Correctitud: media (sumar Wycheproof y arreglar lo que salga). Tiempo constante: desconocida hasta medir. Post-cuánticos: grande pero acotada (FIPS 203/204 están bien especificados y tienen vectores). Velocidad frente a OpenSSL y `aws-lc-rs`: **larga**; sin intrínsecos del procesador no se puede ganar, y no se debe prometer. |

### JSON y serialización

| | |
|---|---|
| **Mejor de Rust** | `serde` + `serde_json` (tipado con `derive`); `simd-json` y `sonic-rs` |
| **Mejor de C++** | simdjson (varios GB/s con SIMD); Glaze y nlohmann/json |
| **Tenemos** | `json` (en el runtime), `rayo_json` (bajo demanda, sin SIMD), `molde` (estilo Serde, con esquema al ejecutar), `paquete_bin`, `sin_copia`, `ajustes` (TOML/YAML), `xml`, `csv`. Medido: JSON 408 ms contra 375–451 ms de serde en `benchmarks/comparativa/json` (empate en esa prueba). |
| **Nos falta** | Conformidad con JSONTestSuite (sin medir); conversión tipada generada al compilar (lo que hace `derive`); deserializar sin copiar; SIMD de enteros para competir con simdjson. |
| **Distancia** | Contra serde: media, y depende de la reflexión en compilación (ya está en la hoja de ruta). Contra simdjson: larga, depende de SIMD de enteros. |

### HTTP

| | |
|---|---|
| **Mejor de Rust** | `hyper` (HTTP/1.1 y HTTP/2) con `reqwest` (cliente) y `axum` (servidor) sobre Tokio |
| **Mejor de C++** | Boost.Beast (sobre Asio), Drogon; libcurl (C) como cliente |
| **Tenemos** | `red` (cliente, funciones del runtime; HTTPS con el OpenSSL del sistema), `cartero`, `transporte` (estilo libcurl, con FTP), `web` (servidor básico), `torrente`, `proxy`, `veloz` (QUIC y HTTP/3 propios), `blindaje` (TLS propio), tramas HTTP/2 dentro de `llamada` (gRPC). |
| **Nos falta** | HTTP/2 completo de cliente y servidor; servidor con E/S asíncrona real (hoy cada tarea es un hilo del sistema); conformidad medida (h2spec, pruebas de HTTP/1.1); `red` y `web` con pruebas propias (hoy `red` tiene 0 aserciones). |
| **Distancia** | Larga en servidor: depende del modelo async del lenguaje (§6). Media en cliente. |

### Bases de datos

| | |
|---|---|
| **Mejor de Rust** | `sqlx` (consultas comprobadas al compilar), `tokio-postgres`, `rusqlite`, `diesel` |
| **Mejor de C++** | libpqxx, SQLiteCpp, Boost.MySQL, redis-plus-plus |
| **Tenemos** | `sqlite` (biblioteca del sistema), `postgres` y `mysql` nativos (sin libpq ni libmysqlclient), `redis`/`memoria_rapida`, `cofre` (ACID en un archivo), `archivo_kv` (LSM), `analitica`, `mapeador`, `ligero`, `modelo_db`, `columnas` (Parquet y Arrow). |
| **Nos falta** | Pruebas en CI contra servidores reales (`postgres` y `mysql` tienen 0 aserciones); pool de conexiones y uso asíncrono; consultas comprobadas al compilar. |
| **Distancia** | Media. Lo primero es probar contra servidores reales; después medir. |

### Texto y Unicode

| | |
|---|---|
| **Mejor de Rust** | ICU4X, `unicode-normalization`, `unicode-segmentation` |
| **Mejor de C++** | ICU |
| **Tenemos** | `unicode` (NFC/NFD, grafemas, plegado, ancho, colación por idioma), `grafia` (moldeado OpenType), `buscador`, `fichas`, `idiomas`, `marcado`. |
| **Nos falta** | Pasar los archivos oficiales de Unicode (`NormalizationTest.txt`, `GraphemeBreakTest.txt`, `WordBreakTest.txt`); datos de CLDR para formatos por país. |
| **Distancia** | Corta en correctitud (las pruebas oficiales existen), media en datos de idiomas. |

### Colecciones

| | |
|---|---|
| **Mejor de Rust** | `std::collections` (`HashMap` sobre hashbrown/SwissTable, `BTreeMap`, `VecDeque`), `indexmap` |
| **Mejor de C++** | STL, Abseil (`flat_hash_map`), Boost.Unordered |
| **Tenemos** | `lista`, `mapa`, `colecciones` (cola, pila, conjunto y montículo sobre mapas; 6 aserciones), `algoritmos`, `caja` (LRU), `grafos`. |
| **Nos falta** | Colecciones con genéricos comprobados, compactas y sin caja por elemento; mapa ordenado; iteradores sin copiar. |
| **Distancia** | Larga, y depende casi todo de la 6.29 (propiedad, sin recolector) y de genéricos con restricciones. |

### Fechas

| | |
|---|---|
| **Mejor de Rust** | `jiff` (zonas, RFC 9557), `chrono`, `time` |
| **Mejor de C++** | `std::chrono` de C++20 (calendario y zonas) |
| **Tenemos** | `fecha` (10 funciones, sin zonas), `agenda` (zonas reales desde TZif, horas que faltan o se repiten, cron con cambio de hora), `reloj`. Ojo: `docs/BRECHAS.md` dice «zonas horarias ❌» aunque `agenda` ya las tiene; hay que corregirlo. |
| **Nos falta** | Tipos de fecha en el núcleo (instante, fecha con zona, duración); RFC 3339 y RFC 9557; aritmética de calendario; pruebas contra todas las zonas de la base IANA. |
| **Distancia** | Corta a media. |

### Compresión

| | |
|---|---|
| **Mejor de Rust** | `zstd`, `flate2` con `zlib-rs`, `lz4_flex` |
| **Mejor de C++** | zstd, zlib-ng, libdeflate, lz4 |
| **Tenemos** | `compacta`: zstd **descomprime** cualquier frame pero **comprime solo con bloques RLE y crudos** (sin compresión real); LZ4 y Snappy en los dos sentidos; gzip sobre el zlib propio. `archivador` (ZIP y TAR seguros). |
| **Nos falta** | Compresor zstd real (niveles); brotli; xz; medición con el corpus de Silesia (relación y MB/s). |
| **Distancia** | Larga en zstd; corta en LZ4/gzip si las mediciones acompañan. |

### Imágenes

| | |
|---|---|
| **Mejor de Rust** | `image` con `zune-*`, `fast_image_resize` |
| **Mejor de C++** | libjpeg-turbo, libspng/libpng, libvips, OpenCV |
| **Tenemos** | `imagen` (PNG completo, JPEG base y progresivo, y otros), `formato_web` (WebP sin pérdida), `revelado`, `vision`, `codigo_qr`, `lector` (OCR). |
| **Nos falta** | AVIF y WebP con pérdida; conformidad con PngSuite; velocidad medida (sin SIMD se espera quedar atrás de libjpeg-turbo). |
| **Distancia** | Larga en velocidad, media en formatos. |

### Expresiones regulares

| | |
|---|---|
| **Mejor de Rust** | `regex` (tiempo lineal, DFA perezoso, prefiltros con `memchr`) |
| **Mejor de C++** | RE2 (lineal), PCRE2 con JIT, Hyperscan, CTRE (en compilación) |
| **Tenemos** | `regex` sobre una máquina Pike: **tiempo lineal**, sin ReDoS, la misma garantía que `regex` de Rust y RE2. 30 aserciones, sin suite oficial. |
| **Nos falta** | DFA perezoso, motor de una pasada, prefiltros de literales; pasar la suite de pruebas de `regex` de Rust; medir con rebar (el banco de BurntSushi, que ya incluye Rust, RE2, PCRE2 y Hyperscan). |
| **Distancia** | Correctitud: corta. Velocidad: larga (sin DFA ni prefiltros, una máquina Pike suele ser varias veces más lenta). |

### CLI y terminal

| | |
|---|---|
| **Mejor de Rust** | `clap`, `ratatui`, `indicatif` |
| **Mejor de C++** | CLI11, FTXUI |
| **Tenemos** | `orden` (estilo clap), `pregunta`, `progreso`, `tinta`, `vitrina`, `terminal` (estilo Ratatui). |
| **Nos falta** | Definir la CLI desde una estructura tipada (lo que hace `derive` en clap); generar autocompletado. |
| **Distancia** | Corta. |

### Async y concurrencia

| | |
|---|---|
| **Mejor de Rust** | Tokio (tareas ligeras con robo de trabajo, epoll/kqueue/IOCP), `rayon` |
| **Mejor de C++** | Asio con corrutinas de C++20, Seastar, oneTBB |
| **Tenemos** | `async`/`await` del lenguaje (cada tarea es un hilo del sistema), `marea` (API estilo Tokio sobre hilos), `latido` (poll), `anillo` (io_uring), `enjambre` (estilo rayon), `torrente`. |
| **Nos falta** | Tareas ligeras (muchas tareas por hilo) y un reactor de E/S integrado. |
| **Distancia** | Larga y casi toda del lenguaje (§6). Las librerías no pueden cerrarla solas. |

## 3. Núcleo y paquetes oficiales

### Criterio

Un módulo va al **núcleo** si cumple las tres:

1. Lo usa el compilador o el runtime, o casi todo programa.
2. Su API puede prometerse estable desde la 7.0 (COMPATIBILIDAD.md).
3. No necesita bibliotecas del sistema ni datos grandes.

Todo lo demás pasa a **paquetes oficiales**: versionados aparte, publicados
en `pkg.c-forge.org` con firma, y libres de sacar versiones sin esperar al
compilador (como RustCrypto, Tokio o Serde respecto de Rust).

### Propuesta

| Dónde | Qué | Cuántos |
|---|---|---:|
| **Núcleo** (`stdlib/` en `cforge`) | `aleatorio`, `algoritmos`, `base64`, `colecciones`, `concurrencia`, `errores`, `fecha`, `agenda` (fecha y zonas juntas), `io`, `json`, `lista`, `mapa`, `matematica`, `numero`, `rastreo`, `regex`, `unicode`, `tls` | 18 |
| **Repo `cforge`**, fuera de la stdlib | Interop y herramientas del propio compilador: `puente`, `bindgen`, `java`, `dotnet`, `apple`, `navegador`, `analiza`, `revisar` | 8 |
| **`VemorisSoftware/cforge-cripto`** | La criptografía: `crypto`, `blindaje`, `apreton`, `cadena`, `certifica`, `clave`, `curva`, `federa`, `paseo`, `secretos`, `segundo_factor`, `semilla`, `sobre` | 13 |
| **`VemorisSoftware/cforge-paquetes`** | Los 230 restantes, en familias: `datos`, `red`, `bd`, `texto`, `async`, `terminal`, `imagenes`, `graficos`, `juegos`, `audio`, `gui`, `ciencia`, `geo`, `documentos`, `sistema`, `web`, `observabilidad`, `seguridad`, `herramientas` | 230 |

El destino de cada módulo está en la última columna de
[LIBRERIAS.md](LIBRERIAS.md).

### Cómo se organizan los dos repos

```
cforge-paquetes/
  datos/molde/            cforge.toml, src/, pruebas/, LEEME.md, README.md
  red/web/
  …
  vectores/               suites oficiales (commit fijado)
  comparativa/            bancos contra Rust y C++ (§4)
  .github/workflows/      CI por familia + medición nocturna

cforge-cripto/
  blindaje/  crypto/  …   un paquete por carpeta
  vectores/               Wycheproof y NIST (commit fijado)
  medicion/               Wycheproof, dudect y bancos contra RustCrypto y OpenSSL
  SECURITY.md             política de seguridad propia
```

`cforge-cripto` tiene reglas más estrictas: dos revisiones por PR, ningún
cambio sin vectores oficiales que lo cubran, avisos de seguridad privados y
«no apta para producción» en cada paquete hasta la auditoría externa.

- **Un repo, muchos paquetes** (como RustCrypto y Boost): un PR puede cambiar
  dos paquetes relacionados a la vez, y el CI corre solo lo que cambió.
- **Cada paquete exporta sus dos idiomas desde un solo archivo.** Los 217
  alias en inglés desaparecen como archivos aparte.
- **Niveles de soporte** en cada paquete: estable, vista previa o
  experimental.
- **Nada se rompe:** cada versión de C-Forge trae fijada una versión de los
  paquetes oficiales, así que `importar "blindaje"` sigue funcionando sin
  red. `cforge pkg` permite actualizar un paquete antes de la siguiente
  versión del compilador.

### Decisiones (20 dic 2026)

1. **Cuándo:** la mudanza termina antes de la 7.0 (16 jun 2027). Cada
   versión 6.x trae los paquetes oficiales incluidos, así que nada se rompe.
2. **Repos:** la criptografía va en `cforge-cripto`, con su propio
   `SECURITY.md`, revisiones más estrictas y «no apta para producción» hasta
   la auditoría. El resto va en `cforge-paquetes`.
3. **`red` y `web`:** pasan a paquetes, cuando el runtime tenga la API
   estable de sockets (§6, issue 4).

## 4. Método de medición

Cada librería se compara contra **la mejor de Rust y la mejor de C++** en
cuatro ejes. Todo vive en `cforge-paquetes/comparativa/` y se corre con un
solo comando.

| Eje | Cómo | Ejemplo |
|---|---|---|
| **Correctitud** | Suites oficiales, con su versión fijada por commit: Wycheproof, NIST CAVP/ACVP, JSONTestSuite, pruebas de Unicode, suite de `regex` de Rust, PngSuite, h2spec. Se publica «pasa N de M»; un fallo no se oculta. | `blindaje`: Wycheproof `aes_gcm_test.json`, `x25519_test.json`… |
| **Velocidad** | Misma tarea y misma entrada en los tres lenguajes. Compilación optimizada en los tres (`--release`, `cargo --release`, `-O3`). 10 corridas tras calentar; mediana y rango intercuartil; resultado como razón contra el mejor. | JSON: `twitter.json`, `canada.json`, `citm_catalog.json` |
| **Memoria** | Pico de memoria residente (`/usr/bin/time -v` en Linux, `-l` en macOS) y número de reservas cuando se pueda. | |
| **API** | Rúbrica fija por área: qué funciones cubre, líneas para las tareas típicas, si el uso incorrecto es difícil (claves débiles, nonces repetidos), mensajes de error. | Cripto: ¿se puede reutilizar un nonce sin darse cuenta? |

**Tiempo constante (cripto):** método dudect. Dos clases de entradas (fija
y aleatoria), millones de mediciones intercaladas, prueba t de Welch; se
publica el |t| máximo. Se considera sin fuga observable si |t| < 4,5 tras
10 millones de mediciones, en x86-64 y ARM64. dudect no prueba que no haya
fuga; solo que no se vio una.

**Reproducible:** cada resultado guarda el commit de C-Forge, las versiones
exactas de Rust y C++ (`Cargo.lock`, commit de cada librería de C++), el
procesador, el sistema y la configuración de energía. Corren en una máquina
fija (el VPS o un runner dedicado), nunca en runners compartidos para
números que se publiquen.

**Cuándo una librería es «mejor»:** solo si pasa el 100 % de los vectores
que aplican, es igual o más rápida que la mejor de Rust y la de C++ fuera del
ruido de medición, usa igual o menos memoria y su API no es peor en la
rúbrica. Si gana en algo y pierde en otro, se publica así: 🟡.

## 5. Prioridades

Cada fase termina con su tabla de mediciones en `docs/` y nada se anuncia
antes.

**Fase 0 (ahora, sin tocar la stdlib).** Este inventario. Crear
`cforge-cripto` y `cforge-paquetes` con la estructura y el CI. Traer los
vectores (Wycheproof y NIST). Primera **línea base**: correr Wycheproof y
dudect contra la cripto de `main` tal como está, y medirla contra RustCrypto
y OpenSSL. Solo se mide; los arreglos esperan a que termine la 6.29.

**Fase 1: criptografía** (contra RustCrypto y OpenSSL).

1. Wycheproof y NIST completos para todo lo que ya existe; arreglar lo que
   falle.
2. Tiempo constante con dudect para AES, GHASH, Poly1305, X25519, Ed25519,
   ECDSA, RSA y las comparaciones; reemplazar lo que dé fuga.
3. ML-KEM-512/768/1024 (FIPS 203) y ML-DSA-44/65/87 (FIPS 204) con vectores
   ACVP y de Wycheproof; después el híbrido X25519MLKEM768 en `blindaje`.
4. SHA-3/SHAKE pública, HPKE, Ed448/X448.
5. Velocidad, cuando el lenguaje tenga los intrínsecos (§6).

Meta honesta de la fase: **igual de correcta que RustCrypto y con tiempo
constante comprobado**. Superar a OpenSSL en velocidad no es una meta de esta
fase.

**Fase 2: JSON** (contra serde y simdjson). JSONTestSuite al 100 %; los tres
archivos estándar de nativejson-benchmark; conversión tipada en cuanto exista
la reflexión en compilación; SIMD cuando haya SIMD de enteros.

**Fase 3: HTTP** (contra reqwest/hyper y Boost.Beast). Pruebas propias para
`red` y `web`; HTTP/2 completo; h2spec; cliente y servidor medidos con `oha`
o `wrk` en la misma máquina.

**Fase 4: bases de datos.** `postgres` y `mysql` probados en CI contra
servidores reales; pool de conexiones; medición contra `tokio-postgres`/`sqlx`
y libpqxx.

**Fase 5: regex.** Suite de `regex` de Rust; rebar; DFA perezoso y
prefiltros.

**Después:** Unicode (pruebas oficiales), fechas, compresión (Silesia y
compresor zstd real), imágenes (PngSuite), CLI, colecciones y async (estas
dos dependen sobre todo del lenguaje).

## 6. Lo que hay que pedirle al chat principal (issues)

Se abren como issues en `cforge` cuando apruebes el plan; ninguno se programa
desde aquí.

1. **Intrínsecos del procesador:** SIMD de enteros, AES-NI, PCLMULQDQ,
   SHA-NI y las extensiones de cripto de ARMv8. Sin esto no hay forma de
   competir en velocidad con OpenSSL, simdjson ni `regex`.
2. **Herramientas para tiempo constante:** una barrera que el optimizador no
   pueda atravesar (como `black_box`), selección sin saltos garantizada y
   borrado de memoria que el optimizador no elimine.
3. **Sacar la cripto del runtime:** hoy las primitivas viven en
   `runtime/cripto.cfv`. Para que `cripto` sea un paquete con su propio
   ritmo, el runtime debería quedarse solo con lo que él mismo usa.
4. **API estable de sockets y E/S en el runtime,** para que `red` y `web`
   puedan ser paquetes.
5. **Paquetes oficiales incluidos:** que cada versión de C-Forge traiga
   fijada una versión de `cforge-paquetes`, y espacios de trabajo (varios
   paquetes en un repo) en `cforge.toml`.
6. **Exportar con dos nombres** desde un mismo módulo, para eliminar los 217
   archivos de alias.
7. **Tipo de bytes** con vistas sin copia, comprobado por el compilador
   (hoy la cripto trabaja sobre `texto`).
8. **Tareas ligeras y reactor de E/S** para async (ya está en la hoja de
   ruta como concurrencia; aquí solo se deja dicho que HTTP y bases de datos
   dependen de eso).

## Fuentes de referencia

- OpenSSL 3.5 y los post-cuánticos: https://openssl-library.org/post/2025-04-08-openssl-35-final-release
- RustCrypto `ml-kem` y `ml-dsa`: https://docs.rs/ml-kem · https://docs.rs/ml-dsa
- Wycheproof: https://github.com/C2SP/wycheproof
- dudect: https://github.com/oreparaz/dudect
- rebar: https://github.com/BurntSushi/rebar
- JSONTestSuite: https://github.com/nst/JSONTestSuite
