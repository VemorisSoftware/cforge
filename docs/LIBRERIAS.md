# Librerías de C-Forge: inventario

[Español](LIBRERIAS.md) · [English](LIBRERIAS.en.md)

Inventario de los **486 archivos** de `stdlib/` en `main` (6.28.0, 20 dic 2026): **269 módulos con implementación** y **217 alias en inglés** (archivos cortos que solo traducen nombres). En total 148.346 líneas (139.888 en los módulos con implementación).

Este documento es un **inventario**, no una medición de rendimiento. El plan de comparación, la propuesta de núcleo y paquetes y el método de medición están en [PLAN-LIBRERIAS.md](PLAN-LIBRERIAS.md).

## Resumen

| | Módulos |
|---|---:|
| Con implementación | 269 |
| Nivel A (≥ 30 aserciones y vectores oficiales) | 10 |
| Nivel B (≥ 10 aserciones) | 156 |
| Nivel C (1 a 9 aserciones) | 80 |
| Nivel D (sin aserciones propias) | 23 |
| Con vectores oficiales (RFC, NIST, FIPS…) en sus pruebas | 56 |
| Que cargan una biblioteca del sistema (`extern`) | 34 |
| Propuestos para el núcleo | 18 |
| Propuestos para quedarse en el repo `cforge` (interop y herramientas del compilador) | 8 |
| Propuestos para `cforge-cripto` (repo aparte; **beta**, versiones 0.x, no apto para producción hasta auditar) | 13 |
| Propuestos para `cforge-paquetes` | 230 |

## Cómo se midió (y sus límites)

- **Aserciones:** se cuentan las llamadas `igual(`, `afirmar(`, `distinto(`, `lanza(` en los archivos de `tests/` que importan el módulo (`prueba_*.cfv` y `tests/cfv/`). Es un conteo automático: dice cuánto se prueba, no qué tan bien. Una aserción con un vector oficial vale más que diez con valores inventados. Si un archivo de prueba importa varios módulos, sus aserciones cuentan para todos: por eso `json` sale tan alto.
- **Vectores oficiales:** la prueba menciona RFC, NIST, FIPS, Wycheproof o una especificación. No comprueba que se usen todos los vectores del estándar.
- **Doc:** líneas de comentario en el propio módulo (✅ ≥ 15, 🟡 5–14, ❌ < 5). Ningún módulo tiene todavía página propia de documentación con ejemplos probados.
- **Equivalentes:** la librería más usada o más fuerte de cada lenguaje para lo mismo, según el estado del ecosistema a diciembre de 2026. «—» = no hay una referencia clara.
- **Destino:** decidido el 20 dic 2026 (ver PLAN-LIBRERIAS.md §3); la mudanza termina antes de la 7.0.
- **Compresión:** el compresor zstd de `compacta` todavía no comprime de verdad: solo achica las rachas de un mismo byte (bloques RLE) y guarda el resto sin comprimir (bloques crudos). LZ4, Snappy y gzip sí comprimen.
- Nada en esta tabla es una medición de velocidad, memoria ni seguridad. **Ningún módulo de criptografía está auditado** y ninguno se debe usar en producción hasta que lo esté.


## Marcador contra Rust

Una fila cuenta como **ganada** solo con evidencia:
- vectores oficiales o suites de pruebas conocidas;
- medición contra la librería de Rust equivalente, compilada con `--release`,
  en Linux, macOS y Windows;
- su fila aquí.

Hoy solo hay mediciones en Linux, en una máquina compartida en la nube con
2 núcleos. Ninguna fila puede marcarse como ganada hasta medir en las tres
plataformas. Esta tabla se actualiza en cada PR que cambie un número.

«×» es cuántas veces más lento es C-Forge que Rust (1,0× = igual; menos de
1,0× = C-Forge gana).

🟢 gana · 🟡 empata o está cerca · 🔴 pierde · ⚪ sin medir · ⏳ espera una
función del lenguaje.

### Criptografía (`cforge-cripto`; beta, no apta para producción hasta la auditoría)

> **Estado: beta.** Esta librería está en desarrollo, no tiene auditoría externa y no es apta para producción. La API puede cambiar. Versiones 0.x mientras dure la beta. El estado es solo de `cforge-cripto`; C-Forge no cambia de estado.

| Fila | Rust | Hoy (medido) | Meta | Qué nos hace mejores | Estado |
|---|---|---|---|---|---|
| Tiempo constante medido | RustCrypto + `subtle` | Prueba nula del arnés de `cforge-cripto`: \|t\| máx. 2,90 en 9 corridas (6.28.3). Con ese arnés, HMAC dio 1,10 y secp256k1 1,48 (6.28.2). Falta repetir todo con el arnés corregido del chat principal | \|t\| < 4,5 en todas las primitivas, con su prueba nula en cada máquina | Medido en el CI, además del tipo | 🟡 |
| Tiempo constante por tipo | `subtle`, a disciplina de quien escribe | No existe | Tipo `Secreto`: ramas, índices y comparaciones que dependen del valor no compilan | Lo comprueba el compilador | ⏳ #236 |
| Borrado de secretos | `zeroize`, hay que derivarlo | Manual: `borrar_texto(t)` borra un texto propio en su lugar, y el runtime borra sus temporales al liberarlos (`cr_liberar`). Las copias que deja el recolector no se borran, y `cforge-cripto` todavía no llama a `borrar_texto` | Borrado automático al soltar el valor | No hay que acordarse | 🔴 ⏳ 6.30 / #236 |
| API contra el mal uso | ring, RustCrypto | CBC sin autenticar en la API normal; nonces reutilizables | Nonce que se consume al usarse; claves con tipo según su uso; CBC solo en el módulo heredado | Los errores típicos no compilan | 🔴 cambia la API pública: lo decide Javier |
| SHA-256, 16 KiB | `sha2` | 125× (6.28.1) | ≤ 1,0× | — | 🔴 ⏳ #235, #246 |
| ChaCha20-Poly1305, 16 KiB | `chacha20poly1305` | 143× (6.28.1) | ≤ 1,0× | — | 🔴 ⏳ #235, #246 |
| ML-KEM: vectores | `ml-kem` | 34 624 de 34 624 (ACVP, Wycheproof, CCTV, API) | Todos | Comprobaciones de clave obligatorias; rechazo implícito sin error | 🟡 |
| ML-KEM-768: velocidad | `ml-kem` 0.2.3 | 116–172× | < 1,0× | — | 🔴 ⏳ #246, SIMD (6.35) |
| ML-DSA: vectores | `ml-dsa` | 1 753 de 1 753 con `sha2/` (PR #8 de `cforge-cripto`); 1 719 sin él | 1 753 de 1 753 | Clave secreta mal formada rechazada al firmar | 🟡 |
| ML-DSA: velocidad | `ml-dsa` 0.1.3 | 111–314× | < 1,0× | — | 🔴 ⏳ #246, SIMD (6.35) |
| Wycheproof clásico | RustCrypto | 7 097 vectores: 6 448 pasan, 291 aceptables, 358 sin soporte, 0 fallas (6.28.3) | 0 sin soporte, en las 6 plataformas | — | 🟡 |
| Fuzzing diferencial | — | No existe | Contra RustCrypto y OpenSSL, en el Fuzz Lab | — | ⚪ |
| TLS 1.3 (`blindaje`) | rustls | Sin medir | TLS 1.3 completo, interoperable con servidores reales | — | ⚪ |
| Auditoría externa | RustCrypto (en parte) y rustls, auditados | Ninguna | Alcance y modelo de amenazas listos para pedir presupuestos | — | 🔴 |

### Serialización

| Fila | Rust | Hoy (medido) | Meta | Qué nos hace mejores | Estado |
|---|---|---|---|---|---|
| JSON: leer archivos estándar | `serde_json` | twitter 2,6×, citm 5,4×, canada 212× (6.28.1, `MEDICIONES-LIBRERIAS.md`) | ≤ 0,8× en leer y escribir | Incluido, sin crate aparte | 🔴 |
| JSON: código dinámico (mapas en el lenguaje) | `serde_json` | 408 ms contra 375–451 ms (6.25, `BRECHAS.md`) | ≤ 0,8× | — | 🟡 |
| JSON: correctitud | `serde_json` | JSONTestSuite: 277 de 283 (acepta `-01`, `012` y controles sin escapar) | 283 de 283 | — | 🟡 |
| derive para JSON, CSV, TOML, MessagePack y CBOR | `serde` | No existe | Una sola definición; errores con campo y línea | Incluido | ⏳ 6.34 |
| Esquema y lectura en streaming | `jsonschema`, `serde_json::StreamDeserializer` | Sin medir | Los dos | — | ⚪ |

### Red

| Fila | Rust | Hoy (medido) | Meta | Qué nos hace mejores | Estado |
|---|---|---|---|---|---|
| Cliente HTTP | `reqwest` | Límites seguros desde la 6.28.3 (cabeceras 64 KiB, cuerpo 256 MiB); solo HTTP/1.1; velocidad sin medir | HTTP/1.1 y HTTP/2, reintentos, redirecciones seguras | Seguro por defecto, incluido | ⚪ |
| Servidor web | `hyper`/`axum` | Un hilo; una conexión lenta lo ocupa hasta ~30 s (6.28.3) | Peticiones por segundo y p99 iguales o mejores que axum | Más simple | 🔴 ⏳ 6.34 (async) |
| HTTP/2 (h2spec) | `hyper` | No hay servidor HTTP/2 | Pasa h2spec | — | 🔴 |
| WebSocket (Autobahn) | `tungstenite` | Sin medir | Pasa Autobahn | — | ⚪ |

### Bases de datos

| Fila | Rust | Hoy (medido) | Meta | Qué nos hace mejores | Estado |
|---|---|---|---|---|---|
| Consultas comprobadas al compilar | `sqlx` | No existe | `comptime` contra un archivo de esquema | Sin conectarse a la base al compilar | 🔴 |
| Pool, transacciones y migraciones | `sqlx` | Sin medir | Incluidos | — | ⚪ |
| Protocolos MySQL y Redis | `mysql_async`, `redis` | 2 avisos corregidos en la 6.28.3; sin fuzzing continuo | Fuzzing en el CI y pruebas contra servidores reales | — | 🟡 |

### Regex, fechas, compresión, Unicode y multimedia

| Fila | Rust | Hoy (medido) | Meta | Qué nos hace mejores | Estado |
|---|---|---|---|---|---|
| Regex: velocidad (5 patrones de rebar) | `regex` | 186× a 6 276× (6.28.1) | ≤ 1,0× en rebar completo | Regex compiladas con `comptime` | 🔴 |
| Regex: correctitud | `regex` | 179 de 484 casos aplicables de su suite | Todos, más RE2 | Error al compilar ante sintaxis mala | 🔴 |
| Regex: `\b`, banderas, lookarounds | `regex`, `fancy-regex` | Faltan (error claro desde la 6.28.3) | Motor lineal más un motor aparte con retroceso | — | 🔴 |
| Zonas horarias | `jiff`, `chrono-tz` | `agenda` lee TZif del sistema (17 aserciones); `fecha` sin zonas | Base IANA incluida; formatos en español e inglés | Incluido, con idiomas | 🟡 |
| gzip: comprimir / descomprimir | `flate2` | 1,2–1,7× / 246–621× (6.28.1) | ≤ 1,0× | — | 🟡 / 🔴 |
| Unicode: normalización | `unicode-normalization` | 16 482 de 20 171 (NormalizationTest 18.0) | Todas | — | 🔴 |
| Unicode: grafemas | `unicode-segmentation` | 641 de 853 (GraphemeBreakTest 18.0) | Todas | — | 🔴 |
| Imagen, audio y física | `image`, `rodio`, `rapier` | Sin medir (PngSuite no accesible desde la máquina de medición) | Archivos oficiales y fuzzing de cada decodificador | — | ⚪ |
| Cobertura por módulo | `cargo llvm-cov` | Sin medir | Meta mínima publicada por módulo | — | ⚪ |

**Hoy: 0 filas ganadas.** Lo más cercano a ganar:
- los vectores de ML-KEM (todos pasan);
- JSON en código dinámico;
- gzip al comprimir.

## Criptografía

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `apreton` / `noise_protocol` | Protocolo Noise | 267 | 14 | — | ✅ | — | B | snow | noise-c | `cforge-cripto/apreton` |
| `blindaje` / `rustls` | TLS 1.3 propio (cliente y servidor) | 1940 | 17 | — | ✅ | libc | B | rustls | OpenSSL, BoringSSL | `cforge-cripto/blindaje` |
| `cadena` / `evm` | Ethereum/EVM: Keccak, RLP, transacciones | 671 | 21 | — | ✅ | — | B | alloy, ethers | — | `cforge-cripto/cadena` |
| `certifica` / `acme` | Certificados ACME (RFC 8555) | 552 | 9 | sí | ✅ | — | C | instant-acme | — | `cforge-cripto/certifica` |
| `clave` / `password` | Hash de contraseñas (bcrypt, scrypt, PBKDF2) | 587 | 14 | sí | ✅ | — | B | password-hash, bcrypt, scrypt | libsodium | `cforge-cripto/clave` |
| `crypto` | API de cripto segura por defecto | 194 | 67 | sí | ✅ | — | A | RustCrypto, ring | libsodium, OpenSSL | `cforge-cripto/crypto` |
| `curva` / `secp256k1` | secp256k1 (ECDSA y Schnorr) | 604 | 16 | sí | ✅ | — | B | k256, secp256k1 | libsecp256k1 | `cforge-cripto/curva` |
| `federa` / `oidc` | OAuth 2.0 y OpenID Connect | 475 | 21 | — | ✅ | — | B | oauth2, openidconnect | — | `cforge-cripto/federa` |
| `paseo` / `paseto` | Tokens PASETO v4.public | 167 | 11 | sí | ✅ | — | B | pasetors, rusty_paseto | libpaseto | `cforge-cripto/paseo` |
| `secretos` / `secrets` | Secretos cifrados en el repositorio | 149 | 13 | — | ✅ | — | B | age | — | `cforge-cripto/secretos` |
| `segundo_factor` / `totp` | TOTP y HOTP | 143 | 17 | sí | ✅ | — | B | totp-rs | — | `cforge-cripto/segundo_factor` |
| `semilla` / `hdwallet` | BIP-39 y BIP-32 | 533 | 20 | — | ✅ | — | B | bip39, bitcoin | libwally | `cforge-cripto/semilla` |
| `sobre` / `envelope` | Cifrar archivos con clave pública | 206 | 12 | sí | ✅ | — | B | age | libsodium (sealed boxes) | `cforge-cripto/sobre` |
| `tls` | Activar HTTPS (OpenSSL del sistema) | 25 | 0 | — | ✅ | libc | D | native-tls | OpenSSL | **núcleo** |

## Avisos de seguridad publicados

Avisos de GitHub ya públicos que afectan módulos de este inventario. Los demás
siguen en borrador hasta que tengan CVE. Basta con usar una versión corregida.

| Aviso | Módulo | Gravedad | Corregido en |
|---|---|---|---|
| [GHSA-fw8p-vc7h-mg6f](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-fw8p-vc7h-mg6f) | `mysql` | Media | 6.28.3 y 6.27.3 |
| [GHSA-rp8v-gm6q-4pgx](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-rp8v-gm6q-4pgx) | `web` | Media | 6.28.3 y 6.27.3 |
| [GHSA-7gp7-v38x-gpqm](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-7gp7-v38x-gpqm) | `red` | Baja | 6.28.3 y 6.27.3 |
| [GHSA-6m79-jxwf-hfvp](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-6m79-jxwf-hfvp) | `blindaje` (RSA-PSS) | Baja | 6.28.3 y 6.27.3 |
| [GHSA-7c4f-cw6f-84xx](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-7c4f-cw6f-84xx) | `blindaje` (ECDSA, DER) | Baja | 6.28.2 y 6.27.2 |
| [GHSA-3wwg-qg7x-p7v7](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-3wwg-qg7x-p7v7) | `crypto` (HMAC-SHA256) | Baja | 6.28.2 y 6.27.2 |

## JSON y serialización

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `ajustes` / `config` | Configuración TOML 1.0 y YAML 1.2 | 1556 | 17 | — | ✅ | — | B | toml, serde_yaml | toml++, yaml-cpp | `datos/ajustes` |
| `calco` / `mapper` | Mapeo entre estructuras | 152 | 12 | — | ✅ | — | B | — | — | `datos/calco` |
| `csv` | CSV RFC 4180 | 136 | 33 | — | ✅ | — | B | csv | rapidcsv, fast-cpp-csv-parser | `datos/csv` |
| `esquema` / `schema` | Validación con esquemas | 143 | 37 | — | ✅ | — | B | jsonschema, garde | valijson | `datos/esquema` |
| `formatos` / `dataformat` | JSON, XML, CSV y YAML en una API | 1022 | 30 | sí | ✅ | — | A | serde + formatos | — | `datos/formatos` |
| `infra` / `hcl` | Lenguaje de configuración estilo HCL | 292 | 11 | — | ✅ | — | B | hcl-rs | — | `datos/infra` |
| `json` | JSON: leer y escribir | 42 | 387 | sí | 🟡 | — | A | serde_json | nlohmann/json, simdjson, RapidJSON | **núcleo** |
| `llamada` / `protobuf` | Protocol Buffers y gRPC | 780 | 13 | — | ✅ | — | B | prost, tonic | protobuf, gRPC C++ | `datos/llamada` |
| `mensaje_bancario` / `iso8583` | Mensajes ISO 8583 | 213 | 12 | — | ✅ | — | B | iso8583_rs | — | `datos/mensaje_bancario` |
| `molde` / `serde` | Serialización con esquema (estilo Serde) | 538 | 47 | — | ✅ | — | B | serde | Boost.Serialization, cereal, Glaze | `datos/molde` |
| `paquete_bin` / `msgpack` | MessagePack | 211 | 31 | sí | ✅ | — | A | rmp-serde | msgpack-c | `datos/paquete_bin` |
| `rayo_json` / `simdjson` | JSON rápido bajo demanda | 659 | 8 | — | ✅ | — | C | simd-json, sonic-rs | simdjson | `datos/rayo_json` |
| `regla` / `validator` | Validación encadenada | 168 | 11 | — | ✅ | — | B | validator, garde | — | `datos/regla` |
| `sin_copia` / `flatbuffers` | Serialización sin copia (FlatBuffers) | 786 | 20 | — | ✅ | — | B | flatbuffers, rkyv | FlatBuffers, Cap'n Proto | `datos/sin_copia` |
| `xml` | XML seguro | 252 | 46 | sí | ✅ | — | A | quick-xml, roxmltree | pugixml, libxml2 | `datos/xml` |

## HTTP y web servidor

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `api_rapida` / `fastapi` | APIs HTTP con validación y OpenAPI | 401 | 12 | — | ✅ | — | B | poem-openapi, utoipa | — | `red/api_rapida` |
| `cartero` / `httpclient` | Cliente HTTP con interceptores | 401 | 17 | — | ✅ | — | B | reqwest-middleware | cpr | `red/cartero` |
| `casco` / `helmet` | Cabeceras HTTP de seguridad | 86 | 19 | — | ✅ | — | B | tower-http | — | `red/casco` |
| `contrato` / `openapi` | OpenAPI 3.1 desde las rutas | 180 | 19 | — | ✅ | — | B | utoipa | — | `red/contrato` |
| `extremo` / `trpc` | APIs con tipos compartidos (tRPC) | 419 | 15 | — | ✅ | — | B | rspc | — | `red/extremo` |
| `freno` / `ratelimit` | Límite de peticiones | 79 | 15 | — | ✅ | — | B | governor | — | `red/freno` |
| `grafo_api` / `graphql` | Servidor GraphQL | 981 | 8 | sí | ✅ | — | C | async-graphql | cppgraphqlgen | `red/grafo_api` |
| `proxy` / `reverseproxy` | Proxy inverso y balanceo | 327 | 17 | — | ✅ | — | B | pingora | Envoy, nginx (C) | `red/proxy` |
| `red` | Cliente HTTP/HTTPS y UDP | 395 | 0 | sí | ✅ | — | D | reqwest, hyper | Boost.Beast, cpr, libcurl | `red/red` |
| `resiste` / `resilience` | Reintentos y cortacircuitos | 61 | 11 | — | ✅ | — | B | backoff, tower | — | `red/resiste` |
| `subida` / `multipart` | Formularios multipart | 207 | 21 | sí | ✅ | — | B | multer | — | `red/subida` |
| `transporte` / `libcurl` | Transferencias por URL (HTTP, FTP…) | 578 | 3 | — | ✅ | — | C | curl, reqwest | libcurl | `red/transporte` |
| `web` | Servidor HTTP | 128 | 13 | — | ✅ | — | B | axum, hyper | Boost.Beast, Drogon, Crow | `red/web` |

## Bases de datos

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `analitica` / `duckdb` | SQL analítico embebido estilo DuckDB | 2646 | 6 | — | ✅ | — | C | polars-sql, datafusion | DuckDB | `bd/analitica` |
| `archivo_kv` / `kvstore` | Clave-valor en disco con árbol LSM | 676 | 17 | — | ✅ | libc | B | sled, fjall | RocksDB, LevelDB | `bd/archivo_kv` |
| `cofre` / `embeddb` | BD embebida ACID en un archivo | 783 | 16 | — | ✅ | libc | B | redb | LMDB | `bd/cofre` |
| `columnas` / `columnar` | Parquet y Arrow | 1138 | 14 | — | ✅ | — | B | arrow-rs, parquet | Apache Arrow C++ | `bd/columnas` |
| `consulta_archivos` / `sqlfiles` | SQL sobre CSV y JSON | 795 | 16 | — | ✅ | — | B | datafusion | DuckDB | `bd/consulta_archivos` |
| `db` | CRUD seguro sobre SQLite | 152 | 14 | — | ✅ | — | B | rusqlite | SQLiteCpp | `bd/db` |
| `ligero` / `dapper` | Micro-ORM | 352 | 18 | — | ✅ | — | B | sqlx | sqlpp11 | `bd/ligero` |
| `mapeador` / `dbmapper` | ORM con migraciones | 617 | 25 | — | ✅ | — | B | diesel, sea-orm | ODB | `bd/mapeador` |
| `memoria_rapida` / `redisx` | Cliente Redis con clústeres | 879 | 22 | — | ✅ | — | B | redis-rs, fred | redis-plus-plus | `bd/memoria_rapida` |
| `modelo_db` / `orm` | Esquemas de BD en código | 540 | 14 | — | ✅ | — | B | sea-query | sqlpp11 | `bd/modelo_db` |
| `mysql` | Cliente nativo MySQL/MariaDB | 281 | 0 | — | ✅ | — | D | mysql_async, sqlx | MySQL Connector/C++, Boost.MySQL | `bd/mysql` |
| `postgres` | Cliente nativo PostgreSQL | 243 | 0 | — | ✅ | — | D | tokio-postgres, sqlx | libpqxx | `bd/postgres` |
| `redis` | Cliente Redis (RESP) | 256 | 0 | sí | ✅ | — | D | redis-rs | hiredis, redis-plus-plus | `bd/redis` |
| `sqlite` | SQLite (biblioteca del sistema) | 391 | 18 | — | ✅ | libsqlite3 | B | rusqlite | SQLiteCpp | `bd/sqlite` |

## Texto

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `base64` | Base64 y resúmenes simples | 44 | 226 | sí | 🟡 | — | A | base64 | cppcodec | **núcleo** |
| `buscador` / `fulltext` | Búsqueda de texto completo con analizadores | 476 | 18 | — | ✅ | — | B | tantivy | Xapian | `texto/buscador` |
| `fichas` / `tokenizers` | Tokenización BPE y WordPiece | 762 | 15 | sí | ✅ | — | B | tokenizers | sentencepiece | `texto/fichas` |
| `grafia` / `shaping` | Moldeado OpenType | 1102 | 9 | — | ✅ | — | C | rustybuzz | HarfBuzz | `texto/grafia` |
| `gramatica` / `parser` | Combinadores de analizadores | 234 | 9 | — | ✅ | — | C | nom, winnow | Boost.Spirit, PEGTL | `texto/gramatica` |
| `hibrida` / `hybrid` | Búsqueda híbrida texto + vectores | 132 | 10 | — | ✅ | — | B | tantivy + hnsw | — | `texto/hibrida` |
| `idiomas` / `i18n` | Internacionalización | 133 | 23 | — | ✅ | — | B | fluent, rust-i18n | ICU, Boost.Locale | `texto/idiomas` |
| `indice` / `search` | Índice invertido de texto | 227 | 18 | — | ✅ | — | B | tantivy | Xapian | `texto/indice` |
| `marcado` / `markdown` | Markdown a HTML seguro | 244 | 16 | — | ✅ | — | B | pulldown-cmark, comrak | cmark, md4c | `texto/marcado` |
| `nlp` | Procesamiento de lenguaje natural | 332 | 37 | — | ✅ | — | B | rust-bert | MITIE | `texto/nlp` |
| `numero` | Formateo numérico | 353 | 36 | — | ✅ | — | B | num-format | std::format, fmt | **núcleo** |
| `telefono` / `phone` | Números de teléfono | 111 | 13 | — | ✅ | — | B | phonenumber | libphonenumber | `texto/telefono` |
| `unicode` / `unicode_en` | Normalización, grafemas, colación | 536 | 24 | — | ✅ | — | B | icu4x, unicode-normalization | ICU | **núcleo** |
| `vecindad` / `vectors` | Búsqueda vectorial k-NN | 149 | 16 | — | ✅ | — | B | hnsw_rs, usearch | FAISS, hnswlib | `texto/vecindad` |

## Colecciones

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `algoritmos` | Algoritmos y estructuras de datos | 380 | 3 | — | ✅ | — | C | std::collections, itertools | <algorithm> | **núcleo** |
| `caja` / `cache` | Cachés y colecciones avanzadas | 590 | 23 | — | ✅ | — | B | moka, lru | Boost.MultiIndex | `datos/caja` |
| `colecciones` | Cola, pila, conjunto y montículo | 191 | 6 | — | 🟡 | — | C | std::collections | STL | **núcleo** |
| `grafos` / `graph` | Grafos y algoritmos | 940 | 24 | — | ✅ | — | B | petgraph | Boost.Graph | `datos/grafos` |
| `lista` | Operaciones sobre listas | 185 | 7 | — | ✅ | — | C | Vec, itertools | <vector>, ranges | **núcleo** |
| `mapa` | Utilidades de mapa | 116 | 4 | — | ✅ | — | C | HashMap | std::unordered_map | **núcleo** |

## Fechas

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `agenda` / `schedule` | Zonas horarias (TZif) y cron con cambio de hora | 406 | 17 | — | ✅ | — | B | chrono-tz, jiff | std::chrono (C++20), Howard Hinnant date | **núcleo** |
| `fecha` | Fecha y hora básicas | 59 | 6 | sí | 🟡 | — | C | chrono, time, jiff | std::chrono | **núcleo** |
| `reloj` / `cron` | Expresiones cron | 205 | 25 | — | ✅ | — | B | cron, croner | croncpp | `datos/reloj` |

## Compresión

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `archivador` / `archive` | ZIP y TAR seguros | 263 | 33 | sí | ✅ | — | A | zip, tar | libarchive, libzip | `datos/archivador` |
| `compacta` / `compress` | LZ4, Snappy y gzip; zstd todavía no comprime de verdad (solo RLE y bloques crudos) | 1246 | 20 | — | ✅ | — | B | zstd, lz4_flex, snap, flate2 | zstd, lz4, zlib | `datos/compacta` |

## Imágenes

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `codigo_qr` / `qrcode` | Códigos QR 1–40 | 758 | 20 | — | ✅ | — | B | qrcode | Nayuki QR-Code-generator | `imagenes/codigo_qr` |
| `escaner` / `leptonica` | Documentos escaneados (Leptonica) | 314 | 4 | — | ✅ | — | C | — | Leptonica | `imagenes/escaner` |
| `formato_web` / `libwebp` | WebP sin pérdida | 708 | 2 | — | ✅ | — | C | image-webp | libwebp | `imagenes/formato_web` |
| `imagen` | PNG, JPEG, BMP, GIF, QOI | 95 | 23 | — | ✅ | — | B | image | stb_image, libpng, libjpeg-turbo | `imagenes/imagen` |
| `lector` / `tesseract` | OCR estilo Tesseract | 541 | 5 | — | ✅ | — | C | ocrs | Tesseract | `imagenes/lector` |
| `revelado` / `vips` | Procesamiento de imágenes estilo libvips | 863 | 2 | — | ✅ | — | C | image, fast_image_resize | libvips, OpenCV | `imagenes/revelado` |
| `vision` / `opencv` | Visión por computador | 719 | 4 | — | ✅ | — | C | imageproc | OpenCV | `imagenes/vision` |

## Regex

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `regex` | Expresiones regulares (Pike VM) | 39 | 30 | — | 🟡 | — | B | regex | RE2, PCRE2, CTRE, Hyperscan | **núcleo** |

## CLI y terminal

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `orden` / `cli` | Argumentos de línea de comandos | 129 | 18 | — | ✅ | — | B | clap | CLI11, cxxopts, Boost.Program_options | `terminal/orden` |
| `pregunta` / `prompt` | Preguntas interactivas en la terminal | 188 | 18 | — | ✅ | — | B | inquire, dialoguer | — | `terminal/pregunta` |
| `progreso` / `progress` | Barras de progreso | 64 | 5 | — | 🟡 | — | C | indicatif | indicators | `terminal/progreso` |
| `terminal` / `tui` | Interfaces de terminal estilo Ratatui | 747 | 20 | — | ✅ | libc | B | ratatui | FTXUI, ncurses | `terminal/terminal` |
| `tinta` / `ink` | Colores ANSI | 99 | 11 | — | ✅ | — | B | owo-colors, colored | fmt/color, termcolor | `terminal/tinta` |
| `vitrina` / `rich` | Tablas y paneles en la terminal | 168 | 10 | — | ✅ | — | B | comfy-table, tabled | tabulate | `terminal/vitrina` |

## Async y concurrencia

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `anillo` / `iouring` | E/S asíncrona con io_uring (Linux) | 423 | 6 | — | ✅ | libc | C | io-uring, tokio-uring | liburing, Asio | `async/anillo` |
| `cola` / `queue` | Cola de trabajos en segundo plano | 168 | 17 | — | ✅ | — | B | apalis | — | `async/cola` |
| `concurrencia` | Canales y concurrencia | 135 | 16 | — | ✅ | — | B | crossbeam | std::thread, Boost.Fiber | **núcleo** |
| `enjambre` / `parallel` | Paralelismo de datos | 355 | 20 | — | ✅ | — | B | rayon | TBB, std::execution | `async/enjambre` |
| `latido` / `eventloop` | Bucle de eventos estilo libuv | 428 | 11 | — | ✅ | libc | B | mio | libuv, Asio | `async/latido` |
| `marea` / `asyncrt` | Concurrencia estilo Tokio (sobre hilos) | 356 | 21 | — | ✅ | — | B | tokio | Asio, Boost.Asio, cppcoro | `async/marea` |
| `proceso` / `workflow` | Flujos de trabajo durables | 290 | 14 | sí | ✅ | — | B | temporal-sdk-core | — | `async/proceso` |
| `torrente` / `pipeline` | Red de alto tráfico estilo Netty | 371 | 12 | — | ✅ | — | B | tokio + tower | Seastar, Asio | `async/torrente` |

## Base

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `aleatorio` | Números aleatorios | 60 | 13 | — | 🟡 | — | B | rand | <random> | **núcleo** |
| `dinero` / `money` | Decimal exacto para dinero | 199 | 24 | — | ✅ | — | B | rust_decimal | Boost.Multiprecision | `datos/dinero` |
| `errores` | Manejo de errores | 151 | 7 | — | ✅ | — | C | anyhow, thiserror | std::expected | **núcleo** |
| `ident` / `ids` | UUID v4/v7, ULID y NanoID | 127 | 19 | sí | ✅ | — | B | uuid, ulid | stduuid, Boost.UUID | `datos/ident` |
| `interruptor` / `flags` | Banderas de funcionalidad | 122 | 13 | — | ✅ | — | B | — | — | `datos/interruptor` |
| `io` | Utilidades de entrada/salida | 95 | 12 | sí | ✅ | — | B | std::io | <fstream>, <filesystem> | **núcleo** |
| `matematica` | Utilidades matemáticas | 171 | 6 | — | ✅ | — | C | std (f64), num | <cmath> | **núcleo** |
| `rastreo` / `glob` | Recorrer carpetas y comodines | 215 | 12 | — | ✅ | — | B | walkdir, glob | <filesystem> | **núcleo** |

## Redes y protocolos

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `bandeja` / `mailbox` | Leer correo (MIME, IMAP, POP3) | 617 | 13 | sí | ✅ | — | B | mail-parser, async-imap | vmime, mimetic | `red/bandeja` |
| `consenso` / `raft` | Consenso Raft | 322 | 10 | — | ✅ | — | B | raft-rs, openraft | NuRaft | `red/consenso` |
| `consola_remota` / `libssh2` | Cliente SSH 2, SFTP y túneles | 696 | 5 | — | ✅ | — | C | russh, ssh2 | libssh2, libssh | `red/consola_remota` |
| `correo` / `mailer` | Enviar correo (SMTP, DKIM) | 737 | 16 | sí | ✅ | — | B | lettre | mailio | `red/correo` |
| `descubre` / `discovery` | Descubrimiento con etcd y Consul | 318 | 24 | — | ✅ | — | B | etcd-client | etcd-cpp-apiv3 | `red/descubre` |
| `directo` / `webrtc` | WebRTC propio | 1526 | 3 | — | ✅ | — | C | webrtc-rs | libwebrtc | `red/directo` |
| `malla` / `libp2p` | Redes P2P estilo libp2p | 782 | 6 | — | ✅ | libc | C | rust-libp2p | cpp-libp2p | `red/malla` |
| `objetos` / `s3` | Almacenamiento S3 | 237 | 12 | — | ✅ | — | B | aws-sdk-s3, object_store | AWS SDK C++, minio-cpp | `red/objetos` |
| `puertos` / `portmap` | UPnP y NAT-PMP | 286 | 18 | sí | ✅ | — | B | igd-next | miniupnpc | `red/puertos` |
| `senal` / `signalr` | Cliente SignalR | 416 | 17 | — | ✅ | — | B | signalrs | SignalR-Client-Cpp | `red/senal` |
| `tunel` / `wireguard` | Protocolo WireGuard | 562 | 1 | sí | ✅ | — | C | boringtun | wireguard-go (Go) | `red/tunel` |
| `vecinos` / `zeroconf` | mDNS/DNS-SD | 506 | 16 | — | ✅ | — | B | mdns-sd | Avahi, mjansson/mdns | `red/vecinos` |
| `veloz` / `quinn` | QUIC v1 y HTTP/3 propios | 1263 | 5 | sí | ✅ | — | C | quinn, quiche | MsQuic, ngtcp2 | `red/veloz` |

## Mensajería

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `buzon` / `zeromq` | Mensajería compatible con ZeroMQ | 460 | 13 | — | ✅ | libc | B | zeromq | cppzmq, libzmq | `red/buzon` |
| `colas` / `amqp` | Cliente AMQP 0-9-1 (RabbitMQ) | 701 | 23 | — | ✅ | — | B | lapin | AMQP-CPP | `red/colas` |
| `correo_rapido` / `nats` | Cliente NATS | 418 | 16 | — | ✅ | — | B | async-nats | nats.c | `red/correo_rapido` |
| `flujo` / `kafka` | Protocolo de Kafka | 767 | 4 | — | ✅ | — | C | rdkafka (librdkafka) | librdkafka | `red/flujo` |
| `sensor` / `mqtt` | MQTT 3.1.1/5 | 534 | 12 | — | ✅ | — | B | rumqttc | Paho MQTT C++ | `red/sensor` |

## Observabilidad

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `alerta` / `errors` | Reporte de errores en producción | 189 | 16 | — | ✅ | — | B | sentry | sentry-native | `observabilidad/alerta` |
| `bitacora` / `logger` | Logs por niveles en texto o JSON | 73 | 9 | — | ✅ | — | C | log, env_logger | spdlog | `observabilidad/bitacora` |
| `metricas` / `metrics` | Métricas Prometheus | 170 | 6 | — | ✅ | — | C | prometheus, metrics | prometheus-cpp | `observabilidad/metricas` |
| `recolector` / `logpipe` | Tubería de logs estilo Vector | 920 | 16 | sí | ✅ | libc | B | vector | fluent-bit (C) | `observabilidad/recolector` |
| `registro` / `logging` | Fachada de logging | 294 | 17 | — | ✅ | — | B | log, tracing | spdlog | `observabilidad/registro` |
| `traza` / `tracing` | Trazas distribuidas | 184 | 12 | — | ✅ | — | B | tracing, opentelemetry | opentelemetry-cpp | `observabilidad/traza` |

## Seguridad (no cripto)

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `antivirus` / `clamav` | Escáner de firmas estilo ClamAV | 490 | 2 | — | ✅ | — | C | — | libclamav | `seguridad/antivirus` |
| `auditoria` | Registro de auditoría | 172 | 16 | — | ✅ | — | B | — | — | `seguridad/auditoria` |
| `auth` | Autenticación y autorización | 267 | 39 | sí | ✅ | — | A | axum-login | — | `seguridad/auth` |
| `centinela` / `suricata` | Detección de intrusos estilo Suricata | 726 | 14 | — | ✅ | — | B | — | Suricata, Snort | `seguridad/centinela` |
| `cobro` / `payments` | Cobros seguros (firmas de webhooks, idempotencia) | 160 | 19 | — | ✅ | — | B | async-stripe | — | `seguridad/cobro` |
| `huella` / `yara` | Reglas estilo YARA | 1385 | 5 | — | ✅ | — | C | yara-x | libyara | `seguridad/huella` |
| `permisos` / `rbac` | Control de acceso (RBAC) | 117 | 11 | — | ✅ | — | B | casbin-rs | casbin-cpp | `seguridad/permisos` |
| `sonda` / `libpcap` | Captura y análisis de paquetes | 1192 | 5 | sí | ✅ | libc | C | pcap, etherparse | libpcap, libtins | `seguridad/sonda` |

## Web y navegador

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `atributo` / `hypermedia` | Interactividad por atributos HTML (htmx) | 389 | 13 | — | ✅ | — | B | — | — | `web/atributo` |
| `cosecha` / `scrape` | Leer HTML y selectores CSS | 501 | 28 | — | ✅ | — | B | scraper, html5ever | Gumbo, lexbor | `web/cosecha` |
| `css` | Minificar y analizar CSS | 259 | 23 | — | ✅ | — | B | lightningcss | — | `web/css` |
| `empaca` / `bundler` | Empaquetador de JavaScript | 775 | 14 | — | ✅ | — | B | rolldown, swc | — | `web/empaca` |
| `estilos` / `tailwind` | Utilidades estilo Tailwind | 896 | 22 | — | ✅ | — | B | encre-css | — | `web/estilos` |
| `navegador` | APIs del navegador (wasm) | 142 | 0 | — | ✅ | navegador | D | web-sys | Emscripten | repo `cforge` |
| `piloto` / `browser` | Automatizar Chrome por CDP | 469 | 13 | — | ✅ | libc | B | chromiumoxide, headless_chrome | — | `web/piloto` |
| `plantilla` / `template` | Plantillas HTML con escape | 143 | 16 | — | ✅ | — | B | askama, minijinja | inja, Mustache | `web/plantilla` |
| `recolecta` / `crawler` | Navegar sitios sin navegador | 617 | 16 | sí | ✅ | — | B | reqwest + scraper | — | `web/recolecta` |

## GUI

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `cristal` / `tauri` | Apps de escritorio con interfaz web | 403 | 12 | — | ✅ | libc | B | tauri | webview, Electron (C++) | `gui/cristal` |
| `escritorio` / `avalonia` | Apps de escritorio con XAML | 729 | 12 | — | ✅ | — | B | slint | Qt (QML) | `gui/escritorio` |
| `flex` / `flexbox` | Motor de diseño Flexbox | 272 | 13 | — | ✅ | — | B | taffy | Yoga | `gui/flex` |
| `mini_gui` / `nuklear` | GUI mínima estilo Nuklear | 195 | 3 | — | ✅ | — | C | egui | Nuklear | `gui/mini_gui` |
| `nativa` / `iced` | GUI reactiva estilo Iced | 1210 | 4 | — | ✅ | — | C | iced | Qt | `gui/nativa` |
| `panel` / `imgui` | GUI de modo inmediato | 1139 | 11 | — | ✅ | — | B | egui | Dear ImGui | `gui/panel` |

## Gráficos y 3D

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `animacion` / `lottie` | Reproductor de animaciones Lottie | 414 | 12 | — | ✅ | — | B | velato | rlottie | `graficos/animacion` |
| `carga3d` / `gltf` | Modelos glTF 2.0 | 654 | 19 | — | ✅ | — | B | gltf | tinygltf | `graficos/carga3d` |
| `fuente` | Fuentes TrueType | 555 | 0 | — | ✅ | — | D | ttf-parser, fontdue | FreeType, stb_truetype | `graficos/fuente` |
| `gl` | Motor 3D OpenGL | 318 | 0 | sí | ✅ | — | D | glow, glium | OpenGL + GLFW | `graficos/gl` |
| `gpu` / `wgpu` | API de GPU estilo wgpu (backend software) | 770 | 3 | sí | ✅ | — | C | wgpu | Dawn, bgfx | `graficos/gpu` |
| `grafica` / `chart` | Gráficos SVG | 300 | 13 | — | ✅ | — | B | plotters | matplot++ | `graficos/grafica` |
| `graficos` | Gráficos 2D/3D por software | 473 | 0 | sí | ✅ | — | D | tiny-skia | — | `graficos/graficos` |
| `importa3d` / `meshio` | Importar/exportar modelos 3D | 720 | 13 | — | ✅ | — | B | tobj, gltf | Assimp | `graficos/importa3d` |
| `manipulador` / `gizmo3d` | Gizmos 3D de editor | 642 | 3 | sí | ✅ | — | C | transform-gizmo | ImGuizmo | `graficos/manipulador` |
| `modelo` | Mallas 3D y OBJ | 273 | 16 | sí | ✅ | — | B | tobj | tinyobjloader | `graficos/modelo` |
| `optimalla` / `meshopt` | Optimizar mallas y LOD | 655 | 16 | — | ✅ | — | B | meshopt | meshoptimizer | `graficos/optimalla` |
| `pizarra` / `canvasobjects` | Lienzo de objetos interactivos | 619 | 19 | — | ✅ | — | B | — | — | `graficos/pizarra` |
| `ruido` / `noise` | Ruido procedural | 246 | 15 | sí | ✅ | — | B | noise | FastNoiseLite | `graficos/ruido` |
| `sdl` | Bindings de SDL2 | 176 | 14 | — | ✅ | — | B | sdl2 | SDL2 | `graficos/sdl` |
| `sombreador` / `shader` | Traductor de shaders WGSL | 3014 | 3 | — | ✅ | — | C | naga | Tint, SPIRV-Cross | `graficos/sombreador` |
| `textura` / `texcompress` | Compresión de texturas GPU | 762 | 12 | — | ✅ | — | B | basis-universal | Basis Universal | `graficos/textura` |
| `trazo` / `vello` | Gráficos vectoriales estilo Vello | 1086 | 6 | — | ✅ | — | C | vello | Skia, Blend2D | `graficos/trazo` |
| `vector` / `vectorgfx` | Gráficos vectoriales estilo Cairo | 1127 | 25 | sí | ✅ | — | B | tiny-skia, resvg | Cairo, Skia | `graficos/vector` |

## Juegos

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `assets` | Gestión de assets para juegos | 244 | 21 | — | ✅ | — | B | bevy_asset | — | `juegos/assets` |
| `colision` | Colisiones para juegos | 302 | 0 | sí | 🟡 | — | D | parry | Box2D | `juegos/colision` |
| `determinista` / `fixedphysics` | Física 2D en punto fijo | 659 | 8 | sí | ✅ | — | C | fixed + rapier (enhanced-determinism) | — | `juegos/determinista` |
| `dialogo` / `dialogue` | Narrativa interactiva | 222 | 13 | — | ✅ | — | B | yarnspinner | ink (C#) | `juegos/dialogo` |
| `elenco` / `ecs` | Entidad-Componente-Sistema | 145 | 16 | — | ✅ | — | B | bevy_ecs, hecs | EnTT, flecs | `juegos/elenco` |
| `entidades` / `entities` | ECS de alto rendimiento | 364 | 13 | — | ✅ | — | B | hecs | EnTT | `juegos/entidades` |
| `esqueleto` / `skeleton2d` | Animación 2D por huesos (Spine) | 1223 | 6 | — | ✅ | — | C | rusty_spine | spine-cpp | `juegos/esqueleto` |
| `fisica2d` | Física 2D de cuerpos rígidos | 846 | 4 | sí | ✅ | — | C | rapier2d | Box2D | `juegos/fisica2d` |
| `fisica3d` | Física 3D básica | 620 | 4 | sí | ✅ | — | C | rapier3d | Bullet | `juegos/fisica3d` |
| `input` | Entrada para juegos | 265 | 0 | sí | ✅ | — | D | gilrs, winit | SDL, GLFW | `juegos/input` |
| `juego` | Motor de juego 2D | 476 | 0 | — | ✅ | SDL2 | D | macroquad, bevy | raylib, SFML | `juegos/juego` |
| `mosaico` / `tilemap` | Mapas de tiles | 213 | 15 | — | ✅ | — | B | tiled | tmxlite | `juegos/mosaico` |
| `multitud` / `crowd` | Simulación de multitudes | 260 | 7 | — | ✅ | — | C | — | RVO2 | `juegos/multitud` |
| `navegacion` / `navmesh` | Búsqueda de caminos (A*, navmesh) | 616 | 13 | — | ✅ | — | B | pathfinding | Recast/Detour | `juegos/navegacion` |
| `nodos` / `scenetree` | Árbol de escena con señales | 480 | 20 | — | ✅ | — | B | bevy_hierarchy | Godot (C++) | `juegos/nodos` |
| `particulas` | Sistema de partículas | 289 | 0 | sí | ✅ | — | D | bevy_hanabi | — | `juegos/particulas` |
| `solido` / `jolt` | Física 3D estilo Jolt | 1224 | 16 | — | ✅ | — | B | rapier3d | Jolt Physics | `juegos/solido` |

## Audio

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `audio` | Audio para juegos | 417 | 37 | — | ✅ | SDL2 | B | rodio, kira | miniaudio, SDL_mixer | `audio/audio` |
| `espacial` / `audio3d` | Audio 3D estilo OpenAL | 377 | 10 | — | ✅ | — | B | kira | OpenAL Soft | `audio/espacial` |
| `estudio` / `portaudio` | E/S de audio en tiempo real | 486 | 9 | — | ✅ | — | C | cpal | PortAudio, RtAudio | `audio/estudio` |
| `mezcla` / `mixer` | FLAC y mezcla de pistas | 1104 | 39 | — | ✅ | — | B | claxon, symphonia | libFLAC | `audio/mezcla` |
| `mezcla_mp3` / `mp3` | Decodificador MP3 | 1210 | 0 | — | ✅ | — | D | symphonia, minimp3 | minimp3, mpg123 | `audio/mezcla_mp3` |
| `mezcla_vorbis` / `vorbis` | Decodificador Ogg Vorbis | 1193 | 0 | — | ✅ | — | D | lewton, symphonia | libvorbis, stb_vorbis | `audio/mezcla_vorbis` |
| `tuberia` / `gstreamer` | Tuberías multimedia | 522 | 8 | — | ✅ | — | C | gstreamer-rs | GStreamer | `audio/tuberia` |
| `voz_activa` / `vad` | Detección de voz (VAD) | 755 | 7 | — | ✅ | — | C | webrtc-vad | WebRTC VAD | `audio/voz_activa` |

## Ciencia, ML y números

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `algebra` / `linalg` | Álgebra lineal densa estilo Eigen | 885 | 6 | — | ✅ | — | C | nalgebra | Eigen | `ciencia/algebra` |
| `aprende` / `ml` | Aprendizaje automático clásico | 421 | 20 | — | ✅ | — | B | linfa, smartcore | mlpack | `ciencia/aprende` |
| `astro` / `astronomy` | Astronomía práctica | 150 | 9 | — | ✅ | — | C | astro | libnova | `ciencia/astro` |
| `blas` / `openblas` | BLAS y LAPACK | 738 | 9 | — | ✅ | — | C | ndarray-linalg, faer | OpenBLAS, Eigen | `ciencia/blas` |
| `cerebro` / `onnxruntime` | Inferencia ONNX | 1128 | 4 | — | ✅ | — | C | ort, tract | ONNX Runtime | `ciencia/cerebro` |
| `ciencia` / `science` | Optimización e interpolación | 354 | 2 | — | ✅ | — | C | argmin | NLopt, Boost.Math | `ciencia/ciencia` |
| `cientifica` / `gsl` | Funciones especiales y EDO | 901 | 6 | sí | ✅ | — | C | statrs, ode_solvers | GSL, Boost.Math | `ciencia/cientifica` |
| `cuaternion` / `quaternion` | Rotaciones 3D | 446 | 1 | sí | ✅ | — | C | glam, nalgebra | GLM, Eigen | `ciencia/cuaternion` |
| `derivados` / `quant` | Finanzas cuantitativas (opciones) | 226 | 4 | — | ✅ | — | C | RustQuant | QuantLib | `ciencia/derivados` |
| `estadistica` / `stats` | Pruebas y distribuciones estadísticas | 287 | 8 | — | ✅ | — | C | statrs | Boost.Math | `ciencia/estadistica` |
| `fourier` / `fft` | FFT de cualquier largo | 216 | 4 | sí | ✅ | — | C | rustfft | FFTW, pocketfft | `ciencia/fourier` |
| `genoma` / `bio` | Bioinformática (FASTA/FASTQ) | 309 | 19 | — | ✅ | — | B | rust-bio | SeqAn | `ciencia/genoma` |
| `gradiente` / `autograd` | Autodiferenciación y redes pequeñas | 281 | 8 | — | ✅ | — | C | burn, candle | LibTorch | `ciencia/gradiente` |
| `indicadores` / `ta` | Análisis técnico (SMA, RSI…) | 264 | 11 | — | ✅ | — | B | ta | TA-Lib | `ciencia/indicadores` |
| `matriz` / `ndarray` | Arreglos de N dimensiones | 344 | 27 | — | ✅ | — | B | ndarray | xtensor, mdspan | `ciencia/matriz` |
| `molecula` / `rdkit` | Química con SMILES | 1009 | 4 | — | ✅ | — | C | purr | RDKit | `ciencia/molecula` |
| `numerica` / `numeric` | Estadística y análisis numérico | 291 | 15 | sí | ✅ | — | B | statrs | Boost.Math | `ciencia/numerica` |
| `oido` / `whispercpp` | Voz a texto estilo Whisper | 669 | 7 | sí | ✅ | — | C | whisper-rs, candle | whisper.cpp | `ciencia/oido` |
| `oraculo` / `llamacpp` | Modelos LLaMA en GGUF | 488 | 3 | — | ✅ | — | C | candle, llama-cpp-rs | llama.cpp | `ciencia/oraculo` |
| `planilla` / `pivot` | Análisis tabular (pivotes) | 410 | 21 | — | ✅ | — | B | polars | — | `ciencia/planilla` |
| `robotica` / `mujoco` | Dinámica de cuerpos rígidos | 565 | 7 | — | ✅ | — | C | rapier | MuJoCo | `ciencia/robotica` |
| `simbolo` / `symbolic` | Matemática simbólica | 503 | 16 | — | ✅ | — | B | symbolica | SymEngine, GiNaC | `ciencia/simbolo` |
| `tabla` / `dataframe` | DataFrames | 357 | 45 | — | ✅ | — | B | polars | DataFrame (hosseinmoein) | `ciencia/tabla` |
| `vela` / `trees` | Árboles de decisión y bosques | 368 | 13 | — | ✅ | — | B | linfa-trees, smartcore | XGBoost, LightGBM | `ciencia/vela` |

## Geoespacial

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `geometria` / `geo` | Distancias y geografía | 283 | 11 | — | ✅ | — | B | geo | Boost.Geometry | `geo/geometria` |
| `malla_geo` / `geometry2d` | Geometría computacional (triangulación) | 412 | 18 | — | ✅ | — | B | spade, geo | CGAL | `geo/malla_geo` |
| `panal` / `hexgrid` | Índice hexagonal H3 | 367 | 23 | — | ✅ | — | B | h3o | h3 (C) | `geo/panal` |
| `proyeccion` / `proj` | Proyecciones cartográficas | 565 | 8 | — | ✅ | — | C | proj4rs | PROJ | `geo/proyeccion` |
| `territorio` / `gdal` | Datos geoespaciales vectoriales | 941 | 4 | — | ✅ | — | C | geozero, gdal | GDAL/OGR | `geo/territorio` |

## Documentos

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `composicion` / `typeset` | Composición tipográfica de PDF | 541 | 8 | — | ✅ | — | C | typst | — | `documentos/composicion` |
| `conversor` / `docconvert` | Conversión entre formatos de documento | 1529 | 25 | — | ✅ | — | B | — | pandoc (Haskell) | `documentos/conversor` |
| `documento` / `pdf` | Crear PDF | 856 | 17 | — | ✅ | — | B | printpdf, lopdf | PoDoFo, libharu | `documentos/documento` |
| `hoja` / `xlsx` | Crear planillas .xlsx | 152 | 10 | — | ✅ | — | B | rust_xlsxwriter | libxlsxwriter, OpenXLSX | `documentos/hoja` |
| `lee_excel` / `read_xlsx` | Leer .xlsx | 191 | 10 | — | ✅ | — | B | calamine | OpenXLSX | `documentos/lee_excel` |

## Sistema y hardware

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `bus` / `dbus` | D-Bus (Linux) | 891 | 21 | sí | ✅ | libc | B | zbus | sdbus-c++ | `sistema/bus` |
| `contenedor` / `docker` | Control de Docker/Podman | 678 | 18 | sí | ✅ | libc | B | bollard | — | `sistema/contenedor` |
| `mando` / `hidapi` | Dispositivos USB HID | 442 | 2 | — | ✅ | libc | C | hidapi | hidapi | `sistema/mando` |
| `nucleo` / `ebpf` | Máquina virtual eBPF | 1208 | 5 | — | ✅ | — | C | rbpf, aya | ubpf, libbpf | `sistema/nucleo` |
| `orquesta` / `kubernetes` | Cliente de Kubernetes | 313 | 24 | sí | ✅ | — | B | kube-rs | kubernetes-client/c | `sistema/orquesta` |
| `pines` / `gpio` | GPIO, I2C, SPI y PWM | 972 | 8 | — | ✅ | libc | C | rppal, linux-embedded-hal | libgpiod, WiringPi | `sistema/pines` |
| `serie` / `serialport` | Puertos serie | 520 | 34 | sí | ✅ | libc | A | serialport | Boost.Asio serial_port | `sistema/serie` |
| `sistema` / `sysinfo` | Información del sistema | 504 | 36 | sí | ✅ | libc | A | sysinfo | — | `sistema/sistema` |
| `teclado` / `input_sim` | Simular teclado y ratón | 545 | 2 | — | ✅ | ApplicationServices, libX11-xcb.so.1, li | C | enigo | — | `sistema/teclado` |
| `usb` / `libusb` | USB de bajo nivel | 367 | 3 | sí | ✅ | libc | C | rusb, nusb | libusb | `sistema/usb` |
| `ventanas_api` / `windows` | APIs nativas de Windows | 872 | 19 | sí | ✅ | advapi32, kernel32, ntdll, ole32, shell3 | B | windows | Win32 SDK | `sistema/ventanas_api` |
| `vigia` / `notify` | Vigilar archivos | 301 | 9 | — | ✅ | libc | C | notify | efsw | `sistema/vigia` |

## Interoperabilidad

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `apple` | Puente Objective-C (macOS/iOS) | 110 | 0 | — | ✅ | Foundation, libobjc.A.dylib | D | objc2 | Objective-C++ | repo `cforge` |
| `bindgen` | De cabecera C a módulo C-Forge | 679 | 0 | — | ✅ | C, npm:paquete | D | bindgen | SWIG | repo `cforge` |
| `dotnet` | C#/.NET desde C-Forge | 31 | 0 | — | ✅ | libc | D | netcorehost | nethost | repo `cforge` |
| `huesped` / `wasm` | Ejecutar WebAssembly embebido | 1597 | 9 | — | ✅ | — | C | wasmtime | wasm3, WAMR | `herramientas/huesped` |
| `java` | Java (JVM embebida) | 21 | 0 | — | ✅ | libc | D | jni | JNI | repo `cforge` |
| `lua` | Lua embebido (API C de Lua) | 306 | 0 | — | ✅ | libc | D | mlua | sol2 | `herramientas/lua` |
| `puente` | Usar librerías de C++ y Rust | 1793 | 0 | — | ✅ | C | D | cxx, autocxx | — | repo `cforge` |
| `wasi` | WASI para el intérprete wasm | 199 | 0 | — | ✅ | — | D | wasmtime-wasi | WAMR | `herramientas/wasi` |

## Herramientas de desarrollo

| Módulo | Para qué | Líneas | Aserciones | Oficial | Doc | Usa del sistema | Nivel | Rust | C++ | Destino |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `analiza` / `code_analysis` | Compilador como servicio para código C-Forge | 1207 | 8 | — | ✅ | — | C | rust-analyzer (ra_ap) | libclang | repo `cforge` |
| `cronometro` / `bench` | Micro-benchmarks con estadística | 93 | 9 | — | ✅ | — | C | criterion | Google Benchmark | `herramientas/cronometro` |
| `depura` / `dap` | Cliente del Debug Adapter Protocol | 396 | 14 | — | ✅ | — | B | dap | — | `herramientas/depura` |
| `desarma` / `capstone` | Ensamblador y desensamblador x86-64/ARM64 | 2185 | 9 | — | ✅ | — | C | iced-x86, yaxpeax | Capstone, Keystone | `herramientas/desarma` |
| `diagnostico` / `diagnostics` | Mensajes de error con contexto | 165 | 8 | — | ✅ | — | C | ariadne, miette | — | `herramientas/diagnostico` |
| `emulador` / `unicorn` | Emulador de CPU x86-64/ARM64 | 1228 | 7 | — | ✅ | — | C | unicorn-engine | Unicorn | `herramientas/emulador` |
| `ensayo` / `vitest` | Pruebas con mocks y snapshots | 491 | 16 | — | ✅ | — | B | insta, mockall | GoogleTest | `herramientas/ensayo` |
| `entorno` / `testcontainers` | Servicios reales en pruebas | 286 | 12 | — | ✅ | — | B | testcontainers | — | `herramientas/entorno` |
| `ficticio` / `faker` | Datos falsos reproducibles | 173 | 17 | — | ✅ | — | B | fake | — | `herramientas/ficticio` |
| `historia` / `libgit2` | Repositorios Git nativos | 767 | 4 | — | ✅ | — | C | gix (gitoxide) | libgit2 | `herramientas/historia` |
| `intermedio` / `ssa_ir` | IR en SSA y optimizaciones | 1204 | 4 | — | ✅ | — | C | cranelift | LLVM | `herramientas/intermedio` |
| `jit` / `jit_asm` | Código máquina en ejecución | 798 | 3 | — | ✅ | libc | C | dynasmrt, cranelift-jit | AsmJit, Xbyak | `herramientas/jit` |
| `revisar` | Linter de C-Forge | 473 | 0 | — | ✅ | — | D | clippy | clang-tidy | repo `cforge` |
| `sintaxis` / `treesitter` | Árboles de sintaxis estilo tree-sitter | 1715 | 1 | — | ✅ | — | C | tree-sitter | tree-sitter (C) | `herramientas/sintaxis` |

## Alias en inglés

Cada alias reexporta un módulo con nombres en inglés. La propuesta es que en los paquetes cada módulo exporte sus dos idiomas desde un solo archivo, y que estos archivos desaparezcan (ver PLAN-LIBRERIAS.md §3).

| Módulo | Alias |
|---|---|
| `agenda` | `schedule` |
| `ajustes` | `config` |
| `alerta` | `errors` |
| `algebra` | `linalg` |
| `analitica` | `duckdb` |
| `analiza` | `code_analysis` |
| `anillo` | `iouring` |
| `animacion` | `lottie` |
| `antivirus` | `clamav` |
| `api_rapida` | `fastapi` |
| `aprende` | `ml` |
| `apreton` | `noise_protocol` |
| `archivador` | `archive` |
| `archivo_kv` | `kvstore` |
| `astro` | `astronomy` |
| `atributo` | `hypermedia` |
| `bandeja` | `mailbox` |
| `bitacora` | `logger` |
| `blas` | `openblas` |
| `blindaje` | `rustls` |
| `bus` | `dbus` |
| `buscador` | `fulltext` |
| `buzon` | `zeromq` |
| `cadena` | `evm` |
| `caja` | `cache` |
| `calco` | `mapper` |
| `carga3d` | `gltf` |
| `cartero` | `httpclient` |
| `casco` | `helmet` |
| `centinela` | `suricata` |
| `cerebro` | `onnxruntime` |
| `certifica` | `acme` |
| `ciencia` | `science` |
| `cientifica` | `gsl` |
| `clave` | `password` |
| `cobro` | `payments` |
| `codigo_qr` | `qrcode` |
| `cofre` | `embeddb` |
| `cola` | `queue` |
| `colas` | `amqp` |
| `columnas` | `columnar` |
| `compacta` | `compress` |
| `composicion` | `typeset` |
| `consenso` | `raft` |
| `consola_remota` | `libssh2` |
| `consulta_archivos` | `sqlfiles` |
| `contenedor` | `docker` |
| `contrato` | `openapi` |
| `conversor` | `docconvert` |
| `correo` | `mailer` |
| `correo_rapido` | `nats` |
| `cosecha` | `scrape` |
| `cristal` | `tauri` |
| `cronometro` | `bench` |
| `cuaternion` | `quaternion` |
| `curva` | `secp256k1` |
| `depura` | `dap` |
| `derivados` | `quant` |
| `desarma` | `capstone` |
| `descubre` | `discovery` |
| `determinista` | `fixedphysics` |
| `diagnostico` | `diagnostics` |
| `dialogo` | `dialogue` |
| `dinero` | `money` |
| `directo` | `webrtc` |
| `documento` | `pdf` |
| `elenco` | `ecs` |
| `empaca` | `bundler` |
| `emulador` | `unicorn` |
| `enjambre` | `parallel` |
| `ensayo` | `vitest` |
| `entidades` | `entities` |
| `entorno` | `testcontainers` |
| `escaner` | `leptonica` |
| `escritorio` | `avalonia` |
| `espacial` | `audio3d` |
| `esqueleto` | `skeleton2d` |
| `esquema` | `schema` |
| `estadistica` | `stats` |
| `estilos` | `tailwind` |
| `estudio` | `portaudio` |
| `extremo` | `trpc` |
| `federa` | `oidc` |
| `fichas` | `tokenizers` |
| `ficticio` | `faker` |
| `flex` | `flexbox` |
| `flujo` | `kafka` |
| `formato_web` | `libwebp` |
| `formatos` | `dataformat` |
| `fourier` | `fft` |
| `freno` | `ratelimit` |
| `genoma` | `bio` |
| `geometria` | `geo` |
| `gpu` | `wgpu` |
| `gradiente` | `autograd` |
| `grafia` | `shaping` |
| `grafica` | `chart` |
| `grafo_api` | `graphql` |
| `grafos` | `graph` |
| `gramatica` | `parser` |
| `hibrida` | `hybrid` |
| `historia` | `libgit2` |
| `hoja` | `xlsx` |
| `huella` | `yara` |
| `huesped` | `wasm` |
| `ident` | `ids` |
| `idiomas` | `i18n` |
| `importa3d` | `meshio` |
| `indicadores` | `ta` |
| `indice` | `search` |
| `infra` | `hcl` |
| `intermedio` | `ssa_ir` |
| `interruptor` | `flags` |
| `jit` | `jit_asm` |
| `latido` | `eventloop` |
| `lector` | `tesseract` |
| `lee_excel` | `read_xlsx` |
| `ligero` | `dapper` |
| `llamada` | `protobuf` |
| `malla` | `libp2p` |
| `malla_geo` | `geometry2d` |
| `mando` | `hidapi` |
| `manipulador` | `gizmo3d` |
| `mapeador` | `dbmapper` |
| `marcado` | `markdown` |
| `marea` | `asyncrt` |
| `matriz` | `ndarray` |
| `memoria_rapida` | `redisx` |
| `mensaje_bancario` | `iso8583` |
| `metricas` | `metrics` |
| `mezcla` | `mixer` |
| `mezcla_mp3` | `mp3` |
| `mezcla_vorbis` | `vorbis` |
| `mini_gui` | `nuklear` |
| `modelo_db` | `orm` |
| `molde` | `serde` |
| `molecula` | `rdkit` |
| `mosaico` | `tilemap` |
| `multitud` | `crowd` |
| `nativa` | `iced` |
| `navegacion` | `navmesh` |
| `nodos` | `scenetree` |
| `nucleo` | `ebpf` |
| `numerica` | `numeric` |
| `objetos` | `s3` |
| `oido` | `whispercpp` |
| `optimalla` | `meshopt` |
| `oraculo` | `llamacpp` |
| `orden` | `cli` |
| `orquesta` | `kubernetes` |
| `panal` | `hexgrid` |
| `panel` | `imgui` |
| `paquete_bin` | `msgpack` |
| `paseo` | `paseto` |
| `permisos` | `rbac` |
| `piloto` | `browser` |
| `pines` | `gpio` |
| `pizarra` | `canvasobjects` |
| `planilla` | `pivot` |
| `plantilla` | `template` |
| `pregunta` | `prompt` |
| `proceso` | `workflow` |
| `progreso` | `progress` |
| `proxy` | `reverseproxy` |
| `proyeccion` | `proj` |
| `puertos` | `portmap` |
| `rastreo` | `glob` |
| `rayo_json` | `simdjson` |
| `recolecta` | `crawler` |
| `recolector` | `logpipe` |
| `registro` | `logging` |
| `regla` | `validator` |
| `reloj` | `cron` |
| `resiste` | `resilience` |
| `revelado` | `vips` |
| `robotica` | `mujoco` |
| `ruido` | `noise` |
| `secretos` | `secrets` |
| `segundo_factor` | `totp` |
| `semilla` | `hdwallet` |
| `senal` | `signalr` |
| `sensor` | `mqtt` |
| `serie` | `serialport` |
| `simbolo` | `symbolic` |
| `sin_copia` | `flatbuffers` |
| `sintaxis` | `treesitter` |
| `sistema` | `sysinfo` |
| `sobre` | `envelope` |
| `solido` | `jolt` |
| `sombreador` | `shader` |
| `sonda` | `libpcap` |
| `subida` | `multipart` |
| `tabla` | `dataframe` |
| `teclado` | `input_sim` |
| `telefono` | `phone` |
| `terminal` | `tui` |
| `territorio` | `gdal` |
| `textura` | `texcompress` |
| `tinta` | `ink` |
| `torrente` | `pipeline` |
| `transporte` | `libcurl` |
| `traza` | `tracing` |
| `trazo` | `vello` |
| `tuberia` | `gstreamer` |
| `tunel` | `wireguard` |
| `unicode` | `unicode_en` |
| `usb` | `libusb` |
| `vecindad` | `vectors` |
| `vecinos` | `zeroconf` |
| `vector` | `vectorgfx` |
| `vela` | `trees` |
| `veloz` | `quinn` |
| `ventanas_api` | `windows` |
| `vigia` | `notify` |
| `vision` | `opencv` |
| `vitrina` | `rich` |
| `voz_activa` | `vad` |
