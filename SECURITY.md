# Seguridad de C-Forge

Sitio oficial: **[c-forge.org](https://c-forge.org)** · English: [SECURITY.en.md](SECURITY.en.md)

## Versiones con soporte

Hoy recibe correcciones de seguridad **la serie `6.29`, y solo para fallas
graves**. La 6.29.2 cierra la serie: no tiene más versiones previstas. Ese
soporte dura hasta **6 meses después de que salga la 6.30** (política en
`docs/COMPATIBILIDAD.md`).

**Esto cambia lo que estaba prometido** (28 de diciembre de 2026):

- Antes eran 12 meses de arreglos de seguridad. Ahora son 6 meses, y solo
  para fallas graves.
- **La serie `6.28` ya no recibe arreglos.** Terminó con la 6.28.4. Antes
  esta página decía que la versión menor anterior tenía soporte. Actualiza a
  la 6.29.2 con el instalador (`install.sh` o `install.ps1`), que instala
  encima.
- La 6.27 y las anteriores tampoco reciben arreglos.

Desde la 6.30 recibe arreglos solo la versión menor actual. La anterior
recibe arreglos de fallas graves de seguridad durante 6 meses solo cuando
pasar a la nueva obliga a cambiar código, como de la 6.29 a la 6.30.

C-Forge no tiene certificación regulatoria para entornos críticos. No
ejecutes programas `.cfv` de origen desconocido: un programa puede leer
archivos, abrir conexiones y lanzar procesos como cualquier otro.

## Informar una vulnerabilidad

No publiques los detalles en un issue. Escribe a `seguridad@c-forge.org` o a
`hola@vemorisgroup.com` con la versión (`cforge --version`), la plataforma,
un programa mínimo que lo reproduzca y qué permite hacer. Te confirmamos que
llegó, coordinamos la corrección contigo y publicamos un aviso
([Security Advisories](https://github.com/VemorisSoftware/cforge/security/advisories))
cuando existe una versión corregida. Los detalles de una vulnerabilidad van
solo en el aviso: ni en los commits, ni en los pull requests, ni en el
changelog.

Avisos publicados: [GHSA-wf4h-qp58-78g4](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-wf4h-qp58-78g4)
(hilos; corregido en la 6.24.2).

## Comprobar lo que descargas

Cada versión publica `SHA256SUMS`, que el instalador comprueba siempre, y
desde la 6.25.0 además:

- **Firma de procedencia** de cada archivo (Sigstore, con la identidad del
  workflow de release de este repositorio; no hay llaves privadas que
  alguien pueda perder):

  ```sh
  gh attestation verify cforge-6.25.0-linux-x64.tar.gz --repo VemorisSoftware/cforge
  ```

- **SBOM** (`cforge-X.Y.Z.spdx.json`, SPDX 2.3), firmado igual: lista cada
  archivo publicado con su SHA-256 y lo que C-Forge trae de terceros.
  C-Forge no enlaza bibliotecas; el código adaptado de otros proyectos está
  en [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Los binarios son reproducibles: la semilla (`bootstrap/semilla`) compila el
compilador y el resultado es idéntico byte por byte (`make semilla-check`).

## Qué se comprueba antes de publicar

Una versión sale solo si pasa todo esto (`docs/fuzz/README.md`):

- `make release-check` completo y la CI en Linux, macOS y Windows, en x86-64
  y ARM64.
- Fuzz Lab durante 30 minutos con 0 fallas: programas generados, entradas
  dañadas a la biblioteca estándar y programas con varios hilos sobre los
  mismos datos, con límites de memoria, procesos y tiempo.
- El recolector en modo de estrés sobre toda la suite, en las tres
  plataformas.
- Instalación encima de la versión anterior con el instalador oficial.

Estos controles no reemplazan una auditoría independiente, que C-Forge
todavía no tiene.

## Criptografía

La criptografía es código propio en C-Forge, sin bibliotecas externas. Lo
que usa secretos está escrito para que su tiempo no dependa de ellos: sin
tablas indexadas por datos secretos y sin ramas sobre ellos.

| Primitiva | Tiempo constante | Desde |
|---|---|---|
| AES-GCM y AES por bloque | sí; con las instrucciones del procesador (AES-NI) cuando existen y por software si no | 6.28.1 (instrucciones: 6.29.1 y 6.28.4) |
| SHA-256, HMAC-SHA256, HKDF-SHA256, PBKDF2-SHA256 y pasar a hexadecimal | sí | 6.28.2 (en AMD EPYC 7763 y 9V74: 6.29.1 y 6.28.4) |
| SHA-512, SHA-384 y sus HMAC, HKDF-SHA512 | **sí, con excepciones** (ver abajo) | 4.x |
| ChaCha20-Poly1305 (también `crypto_cifrar`) | **sí, con excepciones** (ver abajo) | 4.x |
| GHASH, X25519, Ed25519 | sí | 4.x |
| P-256, P-384 y secp256k1: k·P, ECDH, firma ECDSA y Schnorr | sí; ECDSA con número de un solo uso determinista (RFC 6979) | 6.28.2 |
| RSA con clave privada (`rsa_potencia_segura`, DKIM) | **sí, con excepciones** (ver abajo); con cegado y comprobación del resultado | 6.28.2 |
| base64 y claves en PEM | sí | 6.29.1 y 6.28.4 |
| Comparación de códigos y firmas (`comparar_seguro`) | sí | 4.x |
| AES-CBC sin autenticar (`aes_cifrar`, `aes_descifrar_heredado`) | no se promete: solo para leer datos viejos | — |

**Excepciones conocidas** (medidas; detalle en [GHSA-5w74-25g3-cx4g](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-5w74-25g3-cx4g)):

- **AMD EPYC 7763 y EPYC 9V74:** el tiempo de SHA-512 depende del dato.
  Al comparar dos datos fijos distintos, con la 6.29.1, mostró diferencia
  en 11 de 18 mediciones en EPYC 7763 (otras 3 no fueron concluyentes) y
  en 24 de 24 en EPYC 9V74; HMAC-SHA-512, en 3 de 18 y en 7 de 24 (otras
  5 no concluyentes); ChaCha20-Poly1305, en 0 de 18 y en 3 de 24 (otra 1
  no concluyente). Alcanza a lo que las usa por dentro: SHA-384, HKDF-SHA512,
  `crypto_cifrar` y los conjuntos de TLS con ChaCha20-Poly1305 o SHA-384.
  En esos dos modelos, SHA-256 y el paso a hexadecimal se midieron también
  con dos datos fijos y salieron limpios, y también AES, AES-256-GCM,
  HMAC-SHA256, HKDF-SHA256 y PBKDF2-SHA256 (0 con diferencia de 24 y de
  18). Ed25519 salió limpio con el modelo de dato fijo contra datos al
  azar; con dos datos fijos no se midió. SHA-512 de OpenSSL, con el mismo
  modelo y en las mismas máquinas, no mostró diferencia: viene del código
  de C-Forge. La causa no se conoce. **Esta diferencia sigue en la 6.29.2;
  su corrección está prevista para la 6.30.**
- **ARM64 Neoverse-N2:** la potencia modular de RSA sin cegado mostró una
  diferencia según cómo quedó armado el ejecutable. No se observó en la
  versión publicada ni en Neoverse-V3. La causa no se conoce. No cambia en
  la 6.29.2; se vuelve a medir con la 6.30.
- En Intel Xeon y AMD EPYC 9V45 no se observó ninguna de las dos.

Avisos relacionados: [GHSA-3r95-6jjg-66w2](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-3r95-6jjg-66w2)
(AES-CBC sin autenticar), [GHSA-5w74-25g3-cx4g](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-5w74-25g3-cx4g)
(tiempo en AMD y ARM64) y [GHSA-24h7-28hv-892r](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-24h7-28hv-892r)
(base64).

- **Cómo se comprueba:** vectores oficiales (NIST, RFC), 5 740 vectores de
  Wycheproof en el gate (`tests/wycheproof`) y una medición estadística del
  tiempo al estilo dudect (`make dudect`), que corre en la CI en cinco
  plataformas. La medición no es una demostración.
- **Límites:** verificar firmas no es de tiempo constante (solo usa datos
  públicos); bcrypt y Argon2 acceden a memoria según la contraseña, por
  diseño de esos algoritmos; el inverso del factor de cegado de RSA no es
  de tiempo constante (el factor es al azar y de un solo uso); el largo de
  un texto y el de una clave no se ocultan.
- **Obsoleta:** `aes_cifrar` (AES-CBC sin autenticar) da un aviso al
  compilar y se quita en la 7.0. Usa `aes_cifrar_autenticado`,
  `aes_gcm_cifrar` o `crypto_cifrar`.
- **Retiradas en la 6.29.1:** `aes_descifrar` y `crypto_descifrar_heredado`
  ya no compilan. Para leer datos viejos está `aes_descifrar_heredado`;
  `cforge migrar --retiradas` hace el cambio (regla en
  `docs/COMPATIBILIDAD.md`).
- No hay todavía una auditoría independiente de la criptografía.

Guía: `docs/guias/criptografia.md`.

## Modelo de seguridad del lenguaje

- **Memoria:** índices comprobados, sin punteros sueltos fuera de
  `inseguro { }`, recolector de memoria.
- **Hilos (6.25):** sin carreras de datos, comprobado al compilar cuando se
  puede y al ejecutar siempre: a otro hilo solo cruza un dato congelado,
  copiado o dentro de `protegido`. Fuera de la garantía: lo que haga una
  función de C (`extern`).
- **Enteros:** los enteros sin tipo no se desbordan; los de tamaño fijo dan
  error si el valor no cabe.

## Endurecimiento contra entradas hostiles (4.5)

Revisado con una auditoría ofensiva; cada punto tiene una prueba en
`tests/seguridad/` (suite en C-Forge en el gate de las tres plataformas y
`ataques.py` con ataques reales en el CI de Linux):

| Área | Defensa |
|---|---|
| `cforge add` | usuario, repo y `@ref` se validan (sin `..`, `/` sobrante ni `-` inicial); el `principal` de un paquete no puede salir de su carpeta |
| Memoria | `mem_reservar` rechaza tamaños negativos o mayores que 1 TiB |
| Imágenes | máx. 65 535 por lado y 268 megapíxeles; el IDAT de PNG solo puede producir el tamaño esperado; JPEG valida la banda espectral (`Ss`, `Se`, `Ah`, `Al`) y rechaza SOF repetidos |
| zlib / gzip | límite de expansión (256 MiB por defecto, configurable) contra bombas de compresión |
| Secretos | `borrar_texto` y los búferes temporales de la criptografía se borran byte a byte con barrera de memoria (`mfence` / `dmb ish`); los literales no se tocan |
| Ejecutables | se rechazan programas de más de 1 GiB (campos de 32 bits en ELF, PE, Mach-O y la firma); LEB128 sin signo rechaza negativos |
| Servidor HTTP | cabeceras ≤ 8 KiB (431), cuerpo ≤ 16 MiB (413), timeout por lectura y plazo total para las cabeceras (408, anti Slowloris), `Content-Length` + `Transfer-Encoding`, `Content-Length` repetido o no numérico (400), `Transfer-Encoding` sin soporte (501); configurable con `servidor_http_limites` |
| WebSocket | tramas ≤ 1 MiB y mensajes ≤ 16 MiB antes de reservar (1009), bits RSV, opcodes, tramas de control y continuaciones según RFC 6455 (1002); `ws_limites` |
| TLS | TLS 1.2 como mínimo; en 1.2 solo suites ECDHE con AES-GCM o ChaCha20-Poly1305 (OpenSSL); Schannel con `SCH_CREDENTIALS`: TLS 1.3 o 1.2 con cifrados fuertes, SSL 2/3 y TLS 1.0/1.1 desactivados (respaldo a TLS 1.2 en Windows anteriores a 1809) |
| Fuentes TrueType | tablas dentro del archivo, índices de glifo y contornos validados |
| Parser | anidamiento máximo de 1000 niveles (antes, un archivo con 200 000 paréntesis tumbaba el compilador) |
| Runtime | `byte_en` fuera de rango lanza un error capturable en vez de abortar |

