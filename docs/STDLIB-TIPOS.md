# Tipos de retorno de la biblioteca estándar

*English below.*

Estos son los tipos de retorno que declaran las funciones de la stdlib. **Son parte de su API:** el compilador
los comprueba al ejecutar (devolver otra cosa es un error de tipos) y el revisor de préstamos cuenta con
ellos para saber que el resultado se copia (un número, un texto o un booleano) en vez de prestarse o moverse.

- Un tipo con `?` puede ser `nulo`.
- Cambiar o quitar uno es un cambio de API: va en el `CHANGELOG` y hay que regenerar este archivo
  (`python3 herramientas/propiedad/observar_tipos.py --api`). `make propiedad-check` falla si no coinciden.
- Los tipos se propusieron observando qué devuelve cada función en las pruebas y se confirmaron con el
  compilador y el revisor (`herramientas/propiedad/observar_tipos.py`). Las funciones que ninguna prueba
  ejercita no tienen tipo: están en `tests/propiedad/stdlib_sin_observar.txt`.

*These are the return types declared by stdlib functions. **They are part of its API:** the compiler checks
them at run time (returning anything else is a type error) and the borrow checker relies on them to know the
result is copied (a number, a string or a boolean) instead of borrowed or moved. A type ending in `?` may be
`nulo`. Changing or removing one is an API change: it goes in the `CHANGELOG` and this file must be
regenerated; `make propiedad-check` fails if they differ. Types were proposed by observing what each function
returns under the tests and confirmed by the compiler and the checker. Functions no test exercises have no
type: see `tests/propiedad/stdlib_sin_observar.txt`.*

## `acme`

| Función | Devuelve |
|---|---|
| `acme_es256_sign(clave, mensaje)` | `texto` |
| `acme_key_pem(clave)` | `texto` |
| `acme_csr_pem(clave, dominios)` | `texto` |
| `acme_thumbprint(clave)` | `texto` |
| `acme_es256_verify(public_key, message, signature)` | `booleano` |

## `agenda`

| Función | Devuelve |
|---|---|
| `agenda_formato(zona, ms)` | `texto` |
| `agenda_desde_local(zona, anio, mes, dia, hora = nulo, minuto = nulo, segundo = nulo, opcion = nulo)` | `numero` |
| `agenda_siguiente(a, ms)` | `numero` |
| `agenda_en(zona, ms)` | `texto` |

## `ajustes`

| Función | Devuelve |
|---|---|
| `ajustes_a_toml(m)` | `texto` |
| `ajustes_a_yaml(v)` | `texto` |

## `aleatorio`

| Función | Devuelve |
|---|---|
| `aleatorio_uniforme(min: numero, max: numero)` | `numero` |
| `aleatorio()` | `numero` |
| `aleatorio_entero(min: numero, max: numero)` | `numero` |
| `aleatorio_de(lista_val: lista)` | `cualquiera` |
| `mezclar(&mut lst: lista)` | `lista` |
| `muestra(lst: lista, k: numero)` | `lista` |
| `aleatorio_bool(p: numero)` | `booleano` |

## `alerta`

| Función | Devuelve |
|---|---|
| `alerta_huella(mensaje)` | `texto` |

## `algebra`

| Función | Devuelve |
|---|---|
| `algebra_filas(a)` | `numero` |
| `algebra_columnas(a)` | `numero` |
| `algebra_traza(a)` | `numero` |
| `algebra_norma(&mut a, tipo_ = nulo)` | `numero` |
| `algebra_determinante(a)` | `numero` |
| `algebra_rango(&mut a)` | `numero` |
| `algebra_casi_igual(a, b, tol = nulo)` | `booleano` |

## `algoritmos`

| Función | Devuelve |
|---|---|
| `busqueda_binaria(lista, objetivo, comparar = nulo)` | `numero` |

## `amqp`

| Función | Devuelve |
|---|---|
| `amqp_method(nombre, args = nulo)` | `texto` |
| `amqp_header(tam_cuerpo, props = nulo)` | `texto` |

## `analitica`

| Función | Devuelve |
|---|---|
| `analitica_ejecutar(&mut db, sql)` | `numero` |
| `analitica_csv(resultado)` | `texto` |

## `analiza`

| Función | Devuelve |
|---|---|
| `analiza_renombrar(fuente, linea, col, nuevo, opciones = nulo)` | `texto` |

## `anillo`

| Función | Devuelve |
|---|---|
| `anillo_socket()` | `numero` |
| `anillo_disponible()` | `booleano` |
| `anillo_enviar(&mut r)` | `numero` |
| `anillo_en_vuelo(r)` | `numero` |
| `anillo_escribir_archivo(ruta, datos)` | `numero` |

## `animacion`

| Función | Devuelve |
|---|---|
| `animacion_cuadro(a, f, formato, opciones = nulo)` | `texto` |

## `antivirus`

| Función | Devuelve |
|---|---|
| `antivirus_cargar(&mut base, texto, formato)` | `numero` |
| `antivirus_cargar_archivo(&mut base, ruta)` | `numero` |
| `antivirus_firma_md5(datos, nombre)` | `texto` |
| `antivirus_firma_sha256(datos, nombre)` | `texto` |

## `api_rapida`

| Función | Devuelve |
|---|---|
| `api_docs_html(app)` | `texto` |

## `apple`

| Función | Devuelve |
|---|---|
| `objc_clase(nombre: texto)` | `puntero` |
| `objc_sel(nombre: texto)` | `puntero` |
| `objc_enviar_doble(objeto, selector: texto)` | `numero` |
| `ns_texto(s: texto)` | `puntero` |
| `texto_de_ns(objeto)` | `texto` |

## `aprende`

| Función | Devuelve |
|---|---|
| `aprende_exactitud(real, pred)` | `numero` |

## `apreton`

| Función | Devuelve |
|---|---|
| `apreton_escribir(&mut e, carga = nulo)` | `texto` |
| `apreton_listo(e)` | `booleano` |
| `apreton_cifrar(&mut t, datos)` | `texto` |
| `apreton_descifrar(&mut t, datos)` | `texto` |

## `archivador`

| Función | Devuelve |
|---|---|
| `archivador_ruta_segura(ruta)` | `booleano` |
| `archivador_zip(entradas, comprimir = nulo)` | `texto` |
| `archivador_zip_archivo(zip, nombre)` | `texto?` |
| `archivador_tar(entradas)` | `texto` |

## `archive`

| Función | Devuelve |
|---|---|
| `archive_zip(entradas, comprimir = nulo)` | `texto` |

## `archivo_kv`

| Función | Devuelve |
|---|---|
| `kv_obtener(&mut db, clave, instantanea = nulo)` | `texto?` |
| `kv_contar(db, opciones = nulo)` | `numero` |

## `assets`

| Función | Devuelve |
|---|---|
| `assets_progreso()` | `numero` |
| `assets_listos()` | `booleano` |
| `fuente_registrar(nombre, ruta, tamanos = nulo)` | `texto` |
| `assets_pack_exportar_json(pack)` | `texto` |
| `asset_cargar_lazy(id, prioridad = nulo)` | `numero` |

## `astro`

| Función | Devuelve |
|---|---|
| `astro_juliano(ms)` | `numero` |
| `astro_desde_juliano(jd)` | `numero` |
| `astro_estacion(lat, ms)` | `texto` |
| `astro_sideral(ms, lon = nulo)` | `numero` |

## `astronomy`

| Función | Devuelve |
|---|---|
| `astronomy_season(lat, ms)` | `texto` |

## `asyncrt`

| Función | Devuelve |
|---|---|
| `rt_join(h, ms = nulo)` | `numero` |
| `rt_recv(c, ms = nulo)` | `texto` |

## `atributo`

| Función | Devuelve |
|---|---|
| `atributo_js()` | `texto` |
| `atributo_script()` | `texto` |
| `atributo_es_peticion(sol)` | `booleano` |
| `atributo_escapar(t)` | `texto` |
| `atributo_attrs(mapa)` | `texto` |
| `atributo_elemento(etiqueta, attrs = nulo, contenido = nulo, html_attrs = nulo)` | `texto` |
| `atributo_oob(id, html, modo = nulo, etiqueta = nulo)` | `texto` |
| `atributo_http(r)` | `texto` |

## `audio`

| Función | Devuelve |
|---|---|
| `sonido_cuadros(sonido)` | `numero` |

## `audio3d`

| Función | Devuelve |
|---|---|
| `audio3d_attenuation(modelo, distancia, ref, maxd, rolloff)` | `numero` |

## `auditoria`

| Función | Devuelve |
|---|---|
| `audit_log(accion, usuario_id, recurso, datos = nulo, resultado = nulo)` | `texto` |
| `audit_acceso_datos(usuario_id, tabla, operacion, filtros = nulo, registros_afectados = nulo)` | `texto` |
| `audit_cambio_config(usuario_id, parametro, valor_anterior, valor_nuevo)` | `texto` |
| `audit_autenticacion(usuario_id, exitoso, ip = nulo, metodo = nulo)` | `texto` |
| `audit_transaccion(usuario_id, tipo, monto, moneda, desde, hacia, referencia = nulo)` | `texto` |
| `audit_exportacion_datos(usuario_id, tipo_datos, formato, cantidad_registros)` | `texto` |
| `audit_exportar_csv()` | `texto` |

## `auth`

| Función | Devuelve |
|---|---|
| `jwt_crear(&mut payload, secreto, expiracion_seg = nulo)` | `texto` |
| `base64_url(s)` | `texto` |
| `base64_url_decode(s)` | `texto` |
| `sesion_crear(usuario_id, datos = nulo)` | `texto` |
| `sesion_limpiar(max_inactividad_seg)` | `numero` |
| `rbac_tiene_permiso(usuario_id, permiso)` | `booleano` |
| `password_hash(password)` | `texto` |
| `password_verificar(password, hash_guardado)` | `booleano` |
| `oauth2_auth_url(config = nulo)` | `texto` |
| `generar_token(longitud_bytes)` | `texto` |
| `sanitizar_input(s)` | `texto` |

## `autograd`

| Función | Devuelve |
|---|---|
| `autograd_data(n)` | `numero` |

## `bandeja`

| Función | Devuelve |
|---|---|
| `bandeja_qp(t, en_cabecera)` | `texto` |
| `bandeja_palabras(t)` | `texto` |
| `bandeja_fecha(v)` | `numero?` |
| `bandeja_armar(m)` | `texto` |
| `bandeja_imap_cadena(t)` | `texto` |
| `bandeja_pop3_multilinea(t)` | `texto` |

## `base64`

| Función | Devuelve |
|---|---|
| `base64_codificar(txt: texto)` | `texto` |
| `base64_decodificar(txt: texto)` | `texto` |
| `sha256(txt: texto)` | `texto` |
| `md5(txt: texto)` | `texto` |
| `hash_simple(txt: texto)` | `numero` |
| `url_codificar(txt: texto)` | `texto` |
| `url_decodificar(txt: texto)` | `texto` |
| `codigo_char(c: texto)` | `numero` |

## `bench`

| Función | Devuelve |
|---|---|
| `bench_report(r)` | `texto` |

## `bio`

| Función | Devuelve |
|---|---|
| `bio_translate(s, hasta_parada = nulo)` | `texto` |
| `bio_write_fasta_en(records, width = nulo)` | `texto` |

## `blas`

| Función | Devuelve |
|---|---|
| `blas_punto(x, y)` | `numero` |
| `blas_norma2(x)` | `numero` |
| `blas_asum(x)` | `numero` |
| `blas_iamax(x)` | `numero` |
| `blas_det(A)` | `numero` |
| `blas_rango(&mut A, tol = nulo)` | `numero` |
| `blas_condicion(&mut A)` | `numero` |

## `blindaje`

| Función | Devuelve |
|---|---|
| `blindaje_expandir_etiqueta(alg, secreto, etiqueta, contexto, largo)` | `texto` |
| `blindaje_nombre_valido(cert, nombre)` | `booleano` |
| `blindaje_verificar_cadena(cadena, raices, nombre = nulo, ahora = nulo)` | `texto?` |
| `blindaje_listo(c)` | `booleano` |
| `blindaje_exportar(c, etiqueta, contexto, largo)` | `texto` |
| `blindaje_clave_pem(clave)` | `texto` |

## `browser`

| Función | Devuelve |
|---|---|
| `page_title(&mut p)` | `texto` |
| `page_inner_text(&mut p, selector)` | `texto` |

## `bus`

| Función | Devuelve |
|---|---|
| `bus_firma(f)` | `texto` |
| `bus_inferir(v)` | `texto` |
| `bus_codificar(firma, valores = nulo)` | `texto` |
| `bus_mensaje(&mut m)` | `texto` |
| `bus_largo_mensaje(cabeza)` | `numero` |
| `bus_regla(m)` | `texto` |
| `bus_atender_pendientes(&mut c)` | `numero` |
| `bus_introspeccion(c, ruta)` | `texto` |

## `buscador`

| Función | Devuelve |
|---|---|
| `buscador_quitar(&mut b, id)` | `booleano` |
| `buscador_cantidad(b)` | `numero` |
| `buscador_distancia(a, b, tope = nulo)` | `numero` |
| `buscador_fragmento(b, texto, terminos)` | `texto` |

## `buzon`

| Función | Devuelve |
|---|---|
| `buzon_saludo(servidor)` | `texto` |
| `buzon_comando(nombre, props = nulo)` | `texto` |
| `buzon_mensaje(partes)` | `texto` |

## `cache`

| Función | Devuelve |
|---|---|
| `cache_get_if_present(&mut c, clave)` | `numero` |

## `cadena`

| Función | Devuelve |
|---|---|
| `cadena_keccak(datos)` | `texto` |
| `cadena_entero_bytes(v)` | `texto` |
| `cadena_bytes_entero(b)` | `texto` |
| `cadena_wei(cantidad, unidad = nulo)` | `texto` |
| `cadena_formatear(wei, unidad = nulo)` | `texto` |
| `cadena_checksum(dir)` | `texto` |
| `cadena_direccion_valida(dir)` | `booleano` |
| `cadena_direccion(clave)` | `texto` |
| `cadena_rlp(v)` | `texto` |
| `cadena_abi(tipos, valores)` | `texto` |
| `cadena_selector(firma)` | `texto` |
| `cadena_abi_llamada(firma, valores)` | `texto` |
| `cadena_topico(firma)` | `texto` |
| `cadena_hash_mensaje(mensaje)` | `texto` |
| `cadena_firmar_mensaje(priv, mensaje)` | `texto` |
| `cadena_recuperar(mensaje, firma_hex, es_hash = nulo)` | `texto` |
| `cadena_direccion_contrato(de, nonce)` | `texto` |

## `caja`

| Función | Devuelve |
|---|---|
| `caja_cantidad(c)` | `numero` |
| `caja_peso(c)` | `numero` |
| `caja_mm_quitar(&mut mm, k, v)` | `booleano` |
| `caja_mm_cantidad(mm)` | `numero` |
| `caja_mc_total(mc)` | `numero` |
| `caja_tb_obtener(t, fila, col)` | `numero` |
| `caja_rg_contiene(rs, v)` | `booleano` |
| `caja_bloom_tal_vez(b, x)` | `booleano` |
| `caja_permitir(&mut l, n = nulo)` | `booleano` |
| `caja_espera_ms(&mut l, n = nulo)` | `numero` |

## `capstone`

| Función | Devuelve |
|---|---|
| `ks_asm_arm64(texto, direccion)` | `texto` |
| `ks_asm(texto, arquitectura, direccion)` | `texto` |

## `cartero`

| Función | Devuelve |
|---|---|
| `cartero_parametros(p, estilo = nulo)` | `texto` |
| `cartero_unir_url(base, ruta = nulo)` | `texto` |
| `cartero_interceptor_peticion(&mut inst, ok, error)` | `numero` |
| `cartero_interceptor_respuesta(&mut inst, ok, error)` | `numero` |
| `cartero_es_cancelacion(e)` | `booleano` |
| `cartero_mensaje(e)` | `texto` |

## `casco`

| Función | Devuelve |
|---|---|
| `casco_csp(&mut directivas)` | `texto` |
| `casco_nonce()` | `texto` |
| `casco_texto(h)` | `texto` |

## `centinela`

| Función | Devuelve |
|---|---|
| `centinela_pcap_escribir(paquetes, enlace = nulo)` | `texto` |
| `centinela_fast(a)` | `texto` |

## `certifica`

| Función | Devuelve |
|---|---|
| `certifica_firmar(clave, mensaje)` | `texto` |
| `certifica_verificar(publica, mensaje, firma)` | `booleano` |
| `certifica_clave_pem(clave)` | `texto` |
| `certifica_publica_pem(clave)` | `texto` |
| `certifica_csr(clave, dominios)` | `texto` |
| `certifica_csr_pem(clave, dominios)` | `texto` |
| `certifica_jwk(clave)` | `texto` |
| `certifica_huella(clave)` | `texto` |
| `certifica_bajar(&mut c, pedido)` | `texto` |

## `chart`

| Función | Devuelve |
|---|---|
| `chart_line(etiquetas, series, &mut opciones = nulo)` | `texto` |

## `ciencia`

| Función | Devuelve |
|---|---|
| `ciencia_minimo_1d(f, a, b, tol = nulo)` | `numero` |
| `ciencia_interpolar(xs, ys, x)` | `numero` |
| `ciencia_evaluar_spline(s, x)` | `numero` |

## `cientifica`

| Función | Devuelve |
|---|---|
| `cientifica_infinito()` | `numero` |
| `cientifica_gamma(x)` | `numero` |
| `cientifica_lgamma(x)` | `numero` |
| `cientifica_beta(a, b)` | `numero` |
| `cientifica_digamma(x)` | `numero` |
| `cientifica_zeta(s)` | `numero` |
| `cientifica_erf(x)` | `numero` |
| `cientifica_erfc(x)` | `numero` |
| `cientifica_gamma_inc(a, x)` | `numero` |
| `cientifica_gamma_inc_sup(a, x)` | `numero` |
| `cientifica_beta_inc(a, b, x)` | `numero` |
| `cientifica_bessel_j0(x)` | `numero` |
| `cientifica_bessel_j1(x)` | `numero` |
| `cientifica_bessel_jn(n, x)` | `numero` |
| `cientifica_bessel_y0(x)` | `numero` |
| `cientifica_bessel_y1(x)` | `numero` |
| `cientifica_bessel_yn(n, x)` | `numero` |
| `cientifica_eliptica_k(m)` | `numero` |
| `cientifica_eliptica_e(m)` | `numero` |
| `cientifica_derivada(f, x, h = nulo)` | `numero` |
| `cientifica_raiz(f, a, b, tolerancia = nulo)` | `numero` |
| `cientifica_spline_valor(s, x, derivada = nulo)` | `numero` |

## `clamav`

| Función | Devuelve |
|---|---|
| `clam_signature_count(base)` | `numero` |
| `clam_load(&mut base, texto, formato)` | `numero` |
| `clam_md5_signature(datos, nombre)` | `texto` |

## `clave`

| Función | Devuelve |
|---|---|
| `clave_bcrypt_crudo(contrasena, sal, costo)` | `texto` |
| `clave_bcrypt(contrasena, costo = nulo, sal = nulo)` | `texto` |
| `clave_scrypt(contrasena, sal, n = nulo, r = nulo, p = nulo, largo = nulo)` | `texto` |
| `clave_hash(contrasena, opciones = nulo)` | `texto` |
| `clave_verificar(contrasena, h)` | `booleano` |
| `clave_rehacer(h, opciones = nulo)` | `booleano` |

## `cobro`

| Función | Devuelve |
|---|---|
| `cobro_clave()` | `texto` |
| `cobro_firmar_webhook(secreto, cuerpo, ms = nulo)` | `texto` |
| `cobro_formato(monto, moneda = nulo)` | `texto` |

## `code_analysis`

| Función | Devuelve |
|---|---|
| `analysis_rename(fuente, linea, col, nuevo, opciones = nulo)` | `texto` |

## `codigo_qr`

| Función | Devuelve |
|---|---|
| `qr_svg(q, opciones = nulo)` | `texto` |
| `qr_texto(q, margen = nulo)` | `texto` |
| `qr_wifi(red, clave = nulo, seguridad = nulo, oculta = nulo)` | `texto` |
| `barras_digito_control(digitos)` | `numero` |
| `barras_svg(c, opciones = nulo)` | `texto` |

## `cofre`

| Función | Devuelve |
|---|---|
| `cofre_obtener(&mut tx, tabla, clave)` | `texto?` |
| `cofre_borrar(&mut tx, tabla, clave)` | `booleano` |
| `cofre_borrar_tabla(&mut tx, tabla)` | `booleano` |

## `cola`

| Función | Devuelve |
|---|---|
| `cola_procesar(&mut c, manejadores, limite = nulo)` | `numero` |
| `cola_reintentar_fallidos(&mut c)` | `numero` |

## `colas`

| Función | Devuelve |
|---|---|
| `colas_tabla(m)` | `texto` |
| `colas_metodo(nombre, args = nulo)` | `texto` |
| `colas_trama(tipo_t, canal, contenido)` | `texto` |
| `colas_cabecera(tam_cuerpo, props = nulo)` | `texto` |
| `colas_publicar(&mut ch, intercambio, clave, cuerpo, props = nulo, obligatorio = nulo)` | `numero` |
| `colas_esperar_confirmaciones(&mut ch)` | `booleano` |
| `colas_consumir(&mut ch, cola, opciones = nulo)` | `texto` |

## `colecciones`

| Función | Devuelve |
|---|---|
| `cola_nueva()` | `cualquiera` |
| `cola_encolar(&mut q: cualquiera, valor: cualquiera)` | `nulo` |
| `cola_desencolar(&mut q: cualquiera)` | `cualquiera` |
| `cola_frente(q: cualquiera)` | `cualquiera` |
| `cola_vacia(q: cualquiera)` | `booleano` |
| `cola_tam(q: cualquiera)` | `numero` |
| `pila_nueva()` | `cualquiera` |
| `pila_push(&mut p: cualquiera, valor: cualquiera)` | `nulo` |
| `pila_pop(&mut p: cualquiera)` | `cualquiera` |
| `pila_tope(p: cualquiera)` | `cualquiera` |
| `pila_vacia(p: cualquiera)` | `booleano` |
| `pila_tam(p: cualquiera)` | `numero` |
| `conjunto_nuevo()` | `cualquiera` |
| `conjunto_agregar(&mut s: cualquiera, valor: cualquiera)` | `nulo` |
| `conjunto_contiene(s: cualquiera, valor: cualquiera)` | `booleano` |
| `conjunto_quitar(&mut s: cualquiera, valor: cualquiera)` | `nulo` |
| `conjunto_tam(s: cualquiera)` | `numero` |
| `conjunto_union(a: cualquiera, b: cualquiera)` | `cualquiera` |
| `conjunto_interseccion(a: cualquiera, b: cualquiera)` | `cualquiera` |
| `conjunto_diferencia(a: cualquiera, b: cualquiera)` | `cualquiera` |
| `conjunto_a_lista(s: cualquiera)` | `lista` |
| `lista_a_conjunto(l: lista)` | `cualquiera` |
| `heap_nuevo()` | `cualquiera` |
| `heap_insertar(&mut h: cualquiera, valor: cualquiera)` | `nulo` |
| `heap_extraer_min(&mut h: cualquiera)` | `cualquiera` |
| `heap_min(h: cualquiera)` | `cualquiera` |
| `heap_tam(h: cualquiera)` | `numero` |
| `heap_vacio(h: cualquiera)` | `booleano` |

## `columnar`

| Función | Devuelve |
|---|---|
| `parquet_write(t, &mut opciones = nulo)` | `texto` |
| `arrow_stream(t)` | `texto` |

## `columnas`

| Función | Devuelve |
|---|---|
| `columnas_arrow_flujo(t)` | `texto` |
| `columnas_arrow_archivo(t)` | `texto` |

## `compacta`

| Función | Devuelve |
|---|---|
| `compacta_zstd_descomprimir(datos, opciones = nulo)` | `texto` |
| `compacta_zstd_comprimir(datos)` | `texto` |
| `compacta_crc32(datos, inicial = nulo)` | `numero` |
| `compacta_adler32(datos)` | `numero` |
| `compacta_xxh32(datos, semilla = nulo)` | `numero` |
| `compacta_lz4_bloque(datos)` | `texto` |
| `compacta_lz4_bloque_descomprimir(datos, maximo_ = nulo)` | `texto` |
| `compacta_lz4_comprimir(datos)` | `texto` |
| `compacta_lz4_descomprimir(datos)` | `texto` |
| `compacta_snappy_comprimir(datos)` | `texto` |
| `compacta_snappy_descomprimir(datos)` | `texto` |
| `compacta_gzip(datos, nivel = nulo)` | `texto` |
| `compacta_gunzip(datos, maximo_ = nulo)` | `texto` |

## `composicion`

| Función | Devuelve |
|---|---|
| `composicion_pdf(&mut c)` | `texto` |

## `compress`

| Función | Devuelve |
|---|---|
| `zstd_decompress(datos, &mut opciones = nulo)` | `texto` |
| `zstd_compress(datos)` | `texto` |
| `crc32(datos, inicial = nulo)` | `numero` |
| `lz4_compress(datos)` | `texto` |
| `lz4_decompress(datos)` | `texto` |
| `snappy_compress(datos)` | `texto` |
| `snappy_decompress(datos)` | `texto` |
| `gzip(datos, nivel = nulo)` | `texto` |
| `gunzip(datos, maximo_ = nulo)` | `texto` |

## `concurrencia`

| Función | Devuelve |
|---|---|
| `canal_poner(ch: canal, valor: cualquiera)` | `nulo` |
| `canal_tomar(ch: canal)` | `cualquiera` |
| `canal_intentar_recibir(ch: canal)` | `cualquiera` |
| `canal_drenar(ch: canal)` | `lista` |
| `mutex_crear()` | `mutex` |
| `mutex_bloquear(m: mutex)` | `nulo` |
| `mutex_liberar(m: mutex)` | `nulo` |
| `con_mutex(m: mutex, fn: funcion)` | `cualquiera` |
| `dormir(ms: numero)` | `nulo` |
| `dormir_segundos(s: numero)` | `nulo` |
| `despues_de(ms: numero, fn: funcion)` | `cualquiera` |
| `medir_tiempo(fn: funcion)` | `mapa` |
| `reintentar(fn: funcion, max_intentos: numero, delay_ms: numero)` | `cualquiera` |
| `con_timeout(fn: funcion, timeout_ms: numero)` | `cualquiera` |
| `log_advertencia(msg: texto)` | `nulo` |

## `config`

| Función | Devuelve |
|---|---|
| `toml_stringify(m)` | `texto` |

## `consenso`

| Función | Devuelve |
|---|---|
| `consenso_proponer(&mut n, cmd)` | `numero` |
| `consenso_red_lider(r)` | `texto` |

## `consola_remota`

| Función | Devuelve |
|---|---|
| `consola_huella_de(blob)` | `texto` |
| `consola_derivar(k, h, letra, sid, n)` | `texto` |

## `consulta_archivos`

| Función | Devuelve |
|---|---|
| `consulta_texto(r, limite = nulo)` | `texto` |

## `contenedor`

| Función | Devuelve |
|---|---|
| `contenedor_error_texto(e)` | `texto` |
| `contenedor_multiplexar(tramas)` | `texto` |
| `contenedor_ping(c)` | `booleano` |
| `contenedor_hay_imagen(c, nombre)` | `booleano` |
| `contenedor_crear(c, &mut opciones = nulo)` | `texto` |
| `contenedor_esperar(c, id)` | `numero` |
| `contenedor_puerto(c, id, puerto)` | `numero` |

## `contrato`

| Función | Devuelve |
|---|---|
| `contrato_json(&mut c)` | `texto` |

## `conversor`

| Función | Devuelve |
|---|---|
| `conversor_escribir(doc, formato = nulo, opciones = nulo)` | `texto` |
| `conversor_convertir(texto, desde = nulo, hacia = nulo, opciones = nulo)` | `texto` |
| `conversor_texto_de(x)` | `texto` |

## `correo`

| Función | Devuelve |
|---|---|
| `correo_rsa_potencia(base, exp, modulo, e_publico = nulo)` | `texto` |
| `correo_dkim_registro(clave)` | `texto` |
| `correo_smtp_datos(datos)` | `texto` |

## `correo_rapido`

| Función | Devuelve |
|---|---|
| `correo_coincide(patron, asunto)` | `booleano` |
| `correo_cabeceras(m, estado = nulo)` | `texto` |
| `correo_pub(asunto, datos, responder = nulo, cabeceras = nulo)` | `texto` |
| `correo_suscribir(&mut nc, asunto, opciones = nulo)` | `texto` |

## `cosecha`

| Función | Devuelve |
|---|---|
| `cosecha_html(n)` | `texto` |

## `crawler`

| Función | Devuelve |
|---|---|
| `crawler_resolve(base, rel)` | `texto` |
| `crawler_cookie_header(s, url)` | `texto` |
| `crawler_allowed(robots, path_or_url)` | `booleano` |

## `cron`

| Función | Devuelve |
|---|---|
| `cron_next(c, ms)` | `numero` |
| `cron_format(c, ms)` | `texto` |

## `cronometro`

| Función | Devuelve |
|---|---|
| `cronometro_texto(r)` | `texto` |

## `crowd`

| Función | Devuelve |
|---|---|
| `crowd_arrived(m)` | `booleano` |

## `crypto`

| Función | Devuelve |
|---|---|
| `crypto_sha256(texto_v: texto)` | `texto` |
| `crypto_sha512(texto_v: texto)` | `texto` |
| `crypto_hash(texto_v: texto)` | `texto` |
| `crypto_hmac(clave: texto, mensaje: texto)` | `texto` |
| `crypto_rand(n: numero)` | `texto` |
| `crypto_token(n: numero)` | `texto` |
| `crypto_clave()` | `texto` |
| `crypto_clave_de(clave: texto)` | `texto` |
| `crypto_parece_clave_cruda(t: texto)` | `booleano` |
| `crypto_cerrar(texto_plano: texto, clave: texto)` | `texto` |
| `crypto_abrir(caja: texto, clave: texto)` | `texto` |
| `crypto_cifrar(clave: texto, texto_plano: texto)` | `texto` |
| `crypto_descifrar(clave: texto, cifrado: texto)` | `texto` |
| `crypto_descifrar_heredado(clave: texto, cifrado: texto)` | `texto` |
| `base64_sin_relleno(t: texto)` | `texto` |
| `base64_con_relleno(t: texto)` | `texto` |
| `crypto_hash_contrasena(contrasena: texto, memoria_kib = 19456, iteraciones = 2)` | `texto` |
| `crypto_verificar_contrasena(contrasena: texto, hash_almacenado: texto)` | `booleano` |
| `crypto_par_firma()` | `mapa` |
| `crypto_firmar(secreta: texto, mensaje: texto)` | `texto` |
| `crypto_verificar_firma(publica: texto, mensaje: texto, firma: texto)` | `booleano` |
| `crypto_par_intercambio()` | `mapa` |
| `crypto_secreto_compartido(mi_secreta: texto, su_publica: texto)` | `texto` |
| `base64url(t: texto)` | `texto` |
| `base64url_decodificar(t: texto)` | `texto` |
| `crypto_jwt_crear(payload: mapa, clave_secreta: texto)` | `texto` |
| `crypto_jwt_verificar(token: texto, clave_secreta: texto)` | `cualquiera` |

## `css`

| Función | Devuelve |
|---|---|
| `css_minificar(texto)` | `texto` |
| `css_texto(reglas)` | `texto` |
| `css_valor(reglas, sel, propiedad)` | `texto` |
| `css_minify(texto)` | `texto` |

## `csv`

| Función | Devuelve |
|---|---|
| `csv_escribir(filas, separador = nulo)` | `texto` |
| `csv_escribir_seguro(filas, separador = nulo)` | `texto` |
| `csv_desde_registros(registros, columnas)` | `texto` |
| `csv_write(filas, separador = nulo)` | `texto` |
| `csv_write_safe(filas, separador = nulo)` | `texto` |

## `cuaternion`

| Función | Devuelve |
|---|---|
| `cuaternion_punto(a, b)` | `numero` |
| `cuaternion_largo(a)` | `numero` |
| `cuaternion_angulo(a, b, unidad)` | `numero` |
| `cuaternion_casi_igual(a, b, tol = nulo)` | `booleano` |

## `curva`

| Función | Devuelve |
|---|---|
| `curva_privada_valida(b)` | `booleano` |
| `curva_publica(priv, comprimida = nulo)` | `texto` |
| `curva_convertir(pub, comprimida)` | `texto` |
| `curva_sumar_privadas(a, b)` | `texto` |
| `curva_sumar_publica(pub, t, comprimida = nulo)` | `texto` |
| `curva_compartido(priv, pub)` | `texto` |
| `curva_firmar(priv, resumen)` | `texto` |
| `curva_firmar_recuperable(priv, resumen)` | `texto` |
| `curva_verificar(pub, resumen, firma)` | `booleano` |
| `curva_recuperar(resumen, firma, comprimida = nulo)` | `texto` |
| `curva_a_der(firma)` | `texto` |
| `curva_hash_etiquetado(etiqueta, datos)` | `texto` |
| `curva_publica_x(priv)` | `texto` |
| `curva_schnorr_firmar(priv, mensaje, aux = nulo)` | `texto` |
| `curva_schnorr_verificar(pubx, mensaje, firma)` | `booleano` |

## `dap`

| Función | Devuelve |
|---|---|
| `dap_send(&mut c, comando, argumentos = nulo)` | `numero` |

## `dapper`

| Función | Devuelve |
|---|---|
| `dapper_scalar(db, sql, parametros = nulo)` | `numero` |
| `dapper_insert(db, tabla, objeto)` | `numero` |

## `dataformat`

| Función | Devuelve |
|---|---|
| `data_convert(texto, de, a, &mut opciones = nulo)` | `texto` |

## `db`

| Función | Devuelve |
|---|---|
| `db_conectar(ruta: texto)` | `numero` |
| `db_desconectar(db: numero)` | `nulo` |
| `db_migrar(db: numero, sql: texto)` | `numero` |
| `db_migrar_lista(db: numero, migraciones: lista)` | `nulo` |
| `db_insertar(db: numero, tabla: texto, datos: mapa)` | `numero` |
| `db_todos(db: numero, tabla: texto)` | `lista` |
| `db_por_id(db: numero, tabla: texto, id: numero)` | `mapa` |
| `db_donde(db: numero, tabla: texto, campo: texto, valor: cualquiera)` | `lista` |
| `db_actualizar(db: numero, tabla: texto, id: numero, datos: mapa)` | `numero` |
| `db_eliminar(db: numero, tabla: texto, id: numero)` | `numero` |
| `db_contar(db: numero, tabla: texto)` | `numero` |
| `db_paginar(db: numero, tabla: texto, pagina: numero, por_pagina: numero)` | `lista` |
| `db_en_transaccion(db: numero, fn: funcion)` | `cualquiera` |
| `agregar_al_final(lista_v: lista, elemento: cualquiera)` | `lista` |

## `dbmapper`

| Función | Devuelve |
|---|---|
| `mapper_count(q)` | `numero` |
| `mapper_aggregate(q, funcion_ag, campo)` | `numero` |

## `dbus`

| Función | Devuelve |
|---|---|
| `dbus_marshal(firma, valores = nulo)` | `texto` |
| `dbus_process_pending(&mut c)` | `numero` |

## `depura`

| Función | Devuelve |
|---|---|
| `depura_codificar(m)` | `texto` |
| `depura_enviar(&mut c, comando, argumentos = nulo)` | `numero` |
| `depura_error_texto(e)` | `texto` |
| `depura_salida(c, categoria = nulo)` | `texto` |

## `derivados`

| Función | Devuelve |
|---|---|
| `derivados_normal_pdf(x)` | `numero` |
| `derivados_normal_cdf(x)` | `numero` |
| `derivados_vol_implicita(tipo_o, precio, S, K, T, r, q = nulo)` | `numero` |
| `derivados_binomial(tipo_o, S, K, T, r, sigma, pasos = nulo, americana = nulo)` | `numero` |
| `derivados_van(tasa, flujos)` | `numero` |
| `derivados_tir(flujos)` | `numero` |
| `derivados_bono_precio(cupon, rendimiento, anios, frecuencia = nulo, nominal = nulo)` | `numero` |
| `derivados_bono_rendimiento(precio, cupon, anios, frecuencia = nulo, nominal = nulo)` | `numero` |
| `derivados_cuota(monto, tasa_anual, meses)` | `numero` |
| `derivados_valor_futuro(inicial, tasa, periodos, aporte = nulo)` | `numero` |

## `desarma`

| Función | Devuelve |
|---|---|
| `ensambla_x86(texto, direccion)` | `texto` |
| `ensambla_arm64(texto, direccion)` | `texto` |
| `ensambla(texto, arquitectura, direccion)` | `texto` |
| `desarma_listado(codigo, arquitectura, direccion = nulo)` | `texto` |

## `descubre`

| Función | Devuelve |
|---|---|
| `descubre_fin_prefijo(p)` | `texto` |
| `descubre_etcd_poner(&mut cli, clave, valor, opciones = nulo)` | `numero` |
| `descubre_etcd_obtener(&mut cli, clave)` | `texto?` |
| `descubre_etcd_borrar(&mut cli, clave, prefijo = nulo)` | `numero` |
| `descubre_etcd_arriendo(&mut cli, ttl)` | `texto` |
| `descubre_etcd_renovar(&mut cli, id)` | `numero` |
| `descubre_etcd_crear(&mut cli, clave, valor, arriendo = nulo)` | `booleano` |
| `descubre_etcd_elegir(&mut cli, eleccion, candidato, ttl = nulo)` | `texto` |
| `descubre_consul_registrar(&mut cli, s)` | `texto` |
| `descubre_consul_obtener(&mut cli, clave)` | `texto?` |
| `descubre_consul_poner(&mut cli, clave, valor, cas = nulo)` | `booleano` |
| `descubre_url(inst, esquema = nulo)` | `texto` |

## `determinista`

| Función | Devuelve |
|---|---|
| `det_fijo(v)` | `numero` |
| `det_real(f)` | `numero` |
| `det_raiz(f)` | `numero` |
| `det_seno(a)` | `numero` |
| `det_coseno(a)` | `numero` |
| `det_circulo(&mut m, o)` | `numero` |
| `det_caja(&mut m, o)` | `numero` |
| `det_angulo(m, id)` | `numero` |
| `det_suma(m)` | `numero` |

## `diagnostico`

| Función | Devuelve |
|---|---|
| `diagnostico_posicion(fuente, linea, columna)` | `numero` |

## `diagnostics`

| Función | Devuelve |
|---|---|
| `diagnostic_render(d, color = nulo)` | `texto` |

## `dinero`

| Función | Devuelve |
|---|---|
| `dinero_comparar(a, b)` | `numero` |
| `dinero_igual(a, b)` | `booleano` |
| `dinero_texto(a)` | `texto` |
| `dinero_formato(a, decimales = nulo, miles = nulo, coma = nulo)` | `texto` |

## `directo`

| Función | Devuelve |
|---|---|
| `directo_stun_armar(tipo_m, txid, atributos, clave = nulo)` | `texto` |
| `directo_es_stun(p)` | `booleano` |
| `directo_huella(der)` | `texto` |
| `directo_dtls_listo(d)` | `booleano` |
| `directo_dtls_exportar(d, etiqueta, largo)` | `texto` |
| `directo_oferta(&mut p)` | `texto` |
| `directo_respuesta(&mut p, oferta)` | `texto` |
| `directo_conectado(p)` | `booleano` |
| `directo_canal(&mut p, etiqueta, opciones = nulo)` | `numero` |
| `directo_vincular(&mut p, puerto)` | `numero` |
| `directo_atender(pares, ms, condicion = nulo)` | `booleano` |
| `directo_rtp_armar(c)` | `texto` |
| `directo_srtp_proteger(&mut ctx, rtp)` | `texto` |
| `directo_srtp_desproteger(&mut ctx, srtp)` | `texto` |

## `discovery`

| Función | Devuelve |
|---|---|
| `etcd_prefix_end(p)` | `texto` |

## `docconvert`

| Función | Devuelve |
|---|---|
| `docconvert(texto, desde = nulo, hacia = nulo, &mut opciones = nulo)` | `texto` |

## `docker`

| Función | Devuelve |
|---|---|
| `docker_create(c, &mut opciones = nulo)` | `texto` |
| `docker_wait(c, id)` | `numero` |
| `docker_port(c, id, puerto)` | `numero` |

## `documento`

| Función | Devuelve |
|---|---|
| `documento_fuente(nombre, negrita = nulo, cursiva = nulo)` | `texto` |
| `documento_winansi(t)` | `texto` |
| `documento_ancho(texto, fuente = nulo, tamano = nulo)` | `numero` |
| `documento_pagina(&mut d, tamano = nulo)` | `numero` |
| `documento_paginas(d)` | `numero` |
| `documento_texto(&mut d, x, y, texto, opciones = nulo)` | `numero` |
| `documento_bytes(&mut d)` | `texto` |

## `duckdb`

| Función | Devuelve |
|---|---|
| `duckdb_execute(&mut db, sql)` | `numero` |
| `duckdb_fetchone(&mut db, sql, params = nulo)` | `numero` |
| `duckdb_to_csv(resultado)` | `texto` |

## `ebpf`

| Función | Devuelve |
|---|---|
| `ebpf_assemble(texto)` | `texto` |
| `ebpf_disassemble(prog)` | `texto` |
| `ebpf_map_update(&mut m, clave, valor)` | `numero` |

## `ecs`

| Función | Devuelve |
|---|---|
| `ecs_spawn(&mut m, componentes = nulo)` | `numero` |
| `ecs_get(m, e, nombre)` | `numero` |

## `elenco`

| Función | Devuelve |
|---|---|
| `elenco_crear(&mut m, componentes = nulo)` | `numero` |
| `elenco_vive(m, e)` | `booleano` |
| `elenco_tiene(m, e, nombre)` | `booleano` |
| `elenco_cantidad(m)` | `numero` |

## `embeddb`

| Función | Devuelve |
|---|---|
| `embeddb_get(&mut tx, tabla, clave)` | `texto` |
| `embeddb_count(&mut tx, tabla)` | `numero` |

## `empaca`

| Función | Devuelve |
|---|---|
| `empaca_resolver(desde, esp, opciones = nulo)` | `texto?` |
| `empaca_compactar(codigo)` | `texto` |

## `emulador`

| Función | Devuelve |
|---|---|
| `emulador_leer(e, dir, n)` | `texto` |
| `emulador_reg(e, nombre)` | `numero` |
| `emulador_reg_hex(e, nombre)` | `texto` |
| `emulador_banderas(e)` | `texto` |

## `enjambre`

| Función | Devuelve |
|---|---|
| `enjambre_hilos()` | `numero` |
| `enjambre_suma(lista)` | `numero` |
| `enjambre_contar(lista, pred, opciones = nulo)` | `numero` |
| `enjambre_buscar_indice(lista, pred, opciones = nulo)` | `numero` |
| `enjambre_alguno(lista, pred, opciones = nulo)` | `booleano` |
| `enjambre_todos(lista, pred, opciones = nulo)` | `booleano` |

## `ensayo`

| Función | Devuelve |
|---|---|
| `ensayo_diferencia(esperado, recibido)` | `texto` |
| `ensayo_lanza(f, patron = nulo)` | `texto` |
| `ensayo_diferencia_texto(a, b)` | `texto` |

## `entidades`

| Función | Devuelve |
|---|---|
| `entidades_viva(m, e)` | `booleano` |
| `entidades_crear(&mut m, componentes = nulo)` | `numero` |
| `entidades_destruir(&mut m, e)` | `booleano` |
| `entidades_quitar(&mut m, e, nombre)` | `booleano` |
| `entidades_tiene(m, e, nombre)` | `booleano` |
| `entidades_cantidad(m)` | `numero` |
| `entidades_cuantas(m, nombre)` | `numero` |
| `entidades_cada(m, con, f, sin = nulo)` | `numero` |
| `entidades_sistema(&mut m, nombre, con, f, opciones = nulo)` | `numero` |
| `entidades_guardar(m)` | `texto` |

## `entities`

| Función | Devuelve |
|---|---|
| `entities_create(&mut m, componentes = nulo)` | `numero` |

## `entorno`

| Función | Devuelve |
|---|---|
| `entorno_sesion()` | `texto` |
| `entorno_host(e)` | `texto` |
| `entorno_direccion(&mut e, puerto)` | `texto` |
| `entorno_logs(e)` | `texto` |
| `entorno_limpiar(sesion)` | `numero` |

## `envelope`

| Función | Devuelve |
|---|---|
| `envelope_encrypt(datos, destinatarios)` | `texto` |
| `envelope_decrypt(sobre, secreta)` | `texto` |

## `errores`

| Función | Devuelve |
|---|---|
| `validar_rango(n: numero, min_v: numero, max_v: numero, nombre: texto)` | `nulo` |
| `validar_no_vacia(lst: lista, nombre: texto)` | `nulo` |
| `validar_texto_no_vacio(s: texto, nombre: texto)` | `nulo` |
| `validar_positivo(n: numero, nombre: texto)` | `nulo` |
| `validar_no_negativo(n: numero, nombre: texto)` | `nulo` |
| `validar_indice(lst: lista, idx: numero, nombre: texto)` | `nulo` |
| `ok(valor: cualquiera)` | `cualquiera` |
| `err(mensaje: texto)` | `cualquiera` |
| `es_ok(resultado: cualquiera)` | `booleano` |
| `es_err(resultado: cualquiera)` | `booleano` |
| `desenvolver(resultado: cualquiera)` | `cualquiera` |
| `desenvolver_o(resultado: cualquiera, por_defecto: cualquiera)` | `cualquiera` |
| `mensaje_error(resultado: cualquiera)` | `texto` |
| `algunos(valor: cualquiera)` | `cualquiera` |
| `ninguno()` | `cualquiera` |
| `es_presente(opt: cualquiera)` | `booleano` |
| `obtener(opt: cualquiera)` | `cualquiera` |
| `obtener_o(opt: cualquiera, por_defecto: cualquiera)` | `cualquiera` |
| `lanzar_si_no(cond: booleano, mensaje: texto)` | `nulo` |
| `lanzar_si_err(resultado: cualquiera)` | `cualquiera` |

## `espacial`

| Función | Devuelve |
|---|---|
| `espacial_estado(f)` | `texto` |
| `espacial_atenuacion(modelo, distancia, ref, maxd, rolloff)` | `numero` |
| `espacial_cono(angulo, interno, externo, ganancia_externa)` | `numero` |
| `espacial_doppler(ctx, f)` | `numero` |
| `espacial_pcm(ctx, cuadros)` | `texto` |

## `esqueleto`

| Función | Devuelve |
|---|---|
| `esqueleto_duracion(e, nombre)` | `numero` |
| `esqueleto_tocar(e, x, y)` | `texto?` |

## `esquema`

| Función | Devuelve |
|---|---|
| `esquema_analizar(e, valor)` | `texto` |

## `estadistica`

| Función | Devuelve |
|---|---|
| `estadistica_ln_gamma(x)` | `numero` |
| `estadistica_beta_inc(x, a, b)` | `numero` |
| `estadistica_gamma_inc(a, x)` | `numero` |
| `estadistica_normal_cdf(x, media = nulo, desv = nulo)` | `numero` |
| `estadistica_normal_inv(p, media = nulo, desv = nulo)` | `numero` |
| `estadistica_t_cdf(t, gl)` | `numero` |
| `estadistica_t_inv(p, gl)` | `numero` |
| `estadistica_chi2_cdf(x, gl)` | `numero` |
| `estadistica_f_cdf(x, d1, d2)` | `numero` |

## `estilos`

| Función | Devuelve |
|---|---|
| `estilos_tema(nombre)` | `texto` |
| `estilos_css(entrada, opciones = nulo)` | `texto` |
| `estilos_unir(partes)` | `texto` |

## `estudio`

| Función | Devuelve |
|---|---|
| `estudio_activo(f)` | `booleano` |
| `estudio_detenido(f)` | `booleano` |
| `estudio_tiempo(f)` | `numero` |
| `estudio_procesar(&mut f, segundos)` | `numero` |
| `estudio_disponible_lectura(f)` | `numero` |

## `eventloop`

| Función | Devuelve |
|---|---|
| `loop_run(&mut b, modo = nulo)` | `booleano` |

## `evm`

| Función | Devuelve |
|---|---|
| `keccak256(datos)` | `texto` |
| `evm_to_wei(cantidad, unidad = nulo)` | `texto` |
| `evm_address(clave)` | `texto` |

## `extremo`

| Función | Devuelve |
|---|---|
| `extremo_llamar(enrutador, ruta, entrada, ctx = nulo)` | `texto` |
| `extremo_mensaje(e)` | `texto` |
| `extremo_tipos_ts(enrutador, nombre = nulo)` | `texto` |

## `faker`

| Función | Devuelve |
|---|---|
| `faker_email(&mut f)` | `texto` |
| `faker_rut_check_digit(numero)` | `texto` |

## `fecha`

| Función | Devuelve |
|---|---|
| `fecha_ahora_ms()` | `numero` |
| `fecha_ahora()` | `cualquiera` |
| `fecha_formato(fecha: cualquiera, patron: texto)` | `texto` |
| `fecha_diff_ms(t1: numero, t2: numero)` | `numero` |
| `fecha_diff_s(t1: numero, t2: numero)` | `numero` |
| `fecha_diff_dias(t1: numero, t2: numero)` | `numero` |
| `fecha_nombre_mes(mes: numero)` | `texto` |
| `fecha_nombre_dia(dia_semana: numero)` | `texto` |
| `es_bisiesto(anio: numero)` | `booleano` |

## `federa`

| Función | Devuelve |
|---|---|
| `federa_b64url(t)` | `texto` |
| `federa_b64url_decodificar(s)` | `texto` |
| `federa_aleatorio(bytes = nulo)` | `texto` |
| `federa_codificar(s)` | `texto` |
| `federa_url_autorizacion(c)` | `texto` |
| `federa_cuerpo_canje(c, codigo, verificador)` | `texto` |
| `federa_por_vencer(tokens, ahora_ms = nulo, margen_s = nulo)` | `booleano` |
| `federa_rsa_verificar(n_bytes, e_bytes, mensaje, firma, alg = nulo)` | `booleano` |

## `fft`

| Función | Devuelve |
|---|---|
| `fft_dominant(xs, tasa)` | `numero` |

## `fichas`

| Función | Devuelve |
|---|---|
| `fichas_tamano_vocabulario(t)` | `numero` |
| `fichas_decodificar(t, ids, saltar_especiales = nulo)` | `texto` |
| `fichas_guardar(t)` | `texto` |

## `ficticio`

| Función | Devuelve |
|---|---|
| `ficticio_entero(&mut f, min, max)` | `numero` |
| `ficticio_nombre(&mut f)` | `texto` |
| `ficticio_apellido(&mut f)` | `texto` |
| `ficticio_nombre_completo(&mut f)` | `texto` |
| `ficticio_ciudad(&mut f)` | `texto` |
| `ficticio_correo(&mut f)` | `texto` |
| `ficticio_telefono(&mut f)` | `texto` |
| `ficticio_dv(numero)` | `texto` |
| `ficticio_rut(&mut f)` | `texto` |
| `ficticio_oracion(&mut f, palabras = nulo)` | `texto` |
| `ficticio_uuid(&mut f)` | `texto` |

## `fixedphysics`

| Función | Devuelve |
|---|---|
| `fp_add_circle(&mut m, &mut o)` | `numero` |
| `fp_add_box(&mut m, &mut o)` | `numero` |

## `flags`

| Función | Devuelve |
|---|---|
| `flags_enabled(f, nombre, contexto = nulo)` | `booleano` |

## `flatbuffers`

| Función | Devuelve |
|---|---|
| `flatbuffers_encode(&mut esquema, valor, tipo_raiz = nulo)` | `texto` |

## `flujo`

| Función | Devuelve |
|---|---|
| `flujo_crc32c(d)` | `numero` |
| `flujo_murmur2(d)` | `numero` |
| `flujo_particion_clave(clave, n)` | `numero` |
| `flujo_lote(registros, base_offset)` | `texto` |
| `flujo_broker_crear_tema(&mut b, tema, particiones)` | `booleano` |
| `flujo_broker_atender(&mut b, peticion)` | `texto` |
| `flujo_enviar(&mut p, tema, valor, clave, particion)` | `numero` |
| `flujo_enviar_con(&mut p, tema, registro)` | `numero` |

## `formato_web`

| Función | Devuelve |
|---|---|
| `webp_codificar(img)` | `texto` |

## `formatos`

| Función | Devuelve |
|---|---|
| `formatos_iguales(a, b)` | `booleano` |
| `formatos_escribir(v, formato, opciones = nulo)` | `texto` |
| `formatos_convertir(texto, de, a, opciones = nulo)` | `texto` |

## `fourier`

| Función | Devuelve |
|---|---|
| `fourier_dominante(xs, tasa)` | `numero` |

## `freno`

| Función | Devuelve |
|---|---|
| `freno_permitir(&mut f, clave, costo = nulo)` | `booleano` |
| `freno_restante(&mut f, clave)` | `numero` |
| `freno_espera_ms(&mut f, clave)` | `numero` |

## `fuente`

| Función | Devuelve |
|---|---|
| `fuente_ascii_cercano(c)` | `numero` |
| `lienzo_texto(l, &mut f, texto, x, y, tam, color)` | `numero` |

## `fulltext`

| Función | Devuelve |
|---|---|
| `levenshtein(a, b, tope = nulo)` | `numero` |

## `gdal`

| Función | Devuelve |
|---|---|
| `gdal_area(g)` | `numero` |
| `gdal_contains(g, p)` | `booleano` |
| `gdal_to_wkt(g)` | `texto` |
| `gdal_to_wkb(g, big_endian = nulo)` | `texto` |
| `gdal_to_geojson(capa)` | `texto` |

## `genoma`

| Función | Devuelve |
|---|---|
| `genoma_escribir_fasta(registros, ancho = nulo)` | `texto` |
| `genoma_complemento_reverso(s)` | `texto` |
| `genoma_gc(s)` | `numero` |
| `genoma_traducir(s, hasta_parada = nulo)` | `texto` |
| `genoma_peso_proteina(p)` | `numero` |

## `geo`

| Función | Devuelve |
|---|---|
| `geo_distance(a, b)` | `numero` |

## `geometria`

| Función | Devuelve |
|---|---|
| `geometria_distancia(a, b)` | `numero` |
| `geometria_rumbo(a, b)` | `numero` |
| `geometria_dentro(p, poligono)` | `booleano` |
| `geometria_area(poligono)` | `numero` |
| `geometria_area_geo(poligono)` | `numero` |
| `geometria_largo(linea, geo = nulo)` | `numero` |
| `geometria_distancia_linea(p, linea)` | `numero` |

## `gizmo3d`

| Función | Devuelve |
|---|---|
| `gizmo_is_using(g)` | `booleano` |

## `gl`

| Función | Devuelve |
|---|---|
| `gl_ventana(titulo: texto, ancho: numero, alto: numero)` | `mapa` |
| `gl_iniciar(ventana: mapa)` | `mapa` |
| `gl_limpiar(r: numero, g: numero, b: numero)` | `nulo` |
| `gl_mostrar(ventana: mapa)` | `nulo` |
| `gl_cerrar(gl: mapa)` | `nulo` |
| `gl_programa_basico()` | `numero` |
| `gl_programa_textura()` | `numero` |
| `gl_malla_triangulo()` | `mapa` |
| `gl_malla_cubo(r: numero, g: numero, b: numero)` | `mapa` |
| `mat4_identidad()` | `lista` |
| `mat4_perspectiva(fov_grados: numero, aspecto: numero, cerca: numero, lejos: numero)` | `lista` |
| `mat4_trasladar(m: lista, x: numero, y: numero, z: numero)` | `lista` |
| `mat4_rotar_y(m: lista, angulo_rad: numero)` | `lista` |
| `gl_dibujar_malla(prog: numero, malla: mapa, mvp: lista)` | `nulo` |
| `gl_dibujar_malla_simple(prog: numero, malla: mapa)` | `nulo` |
| `gl_programa_iluminado()` | `numero` |

## `glob`

| Función | Devuelve |
|---|---|
| `glob_match(patron, ruta)` | `booleano` |
| `is_dir(ruta)` | `booleano` |

## `gltf`

| Función | Devuelve |
|---|---|
| `gltf_export_glb(mallas, &mut opciones = nulo)` | `texto` |

## `gpio`

| Función | Devuelve |
|---|---|
| `gpio_read(pedido)` | `numero` |
| `gpio_sim_level(chip, linea)` | `numero` |
| `i2c_read_register(&mut bus, dir, registro, n)` | `texto` |

## `grafia`

| Función | Devuelve |
|---|---|
| `grafia_avance(f, g)` | `numero` |
| `grafia_clase_glifo(&mut f, g)` | `numero` |
| `grafia_ancho(&mut f, texto, opciones = nulo)` | `numero` |

## `grafica`

| Función | Devuelve |
|---|---|
| `grafica_lineas(etiquetas, series, opciones = nulo)` | `texto` |
| `grafica_barras(etiquetas, series, opciones = nulo)` | `texto` |
| `grafica_dispersion(series, opciones = nulo)` | `texto` |
| `grafica_torta(etiquetas, valores, opciones = nulo)` | `texto` |
| `grafica_mini(valores, ancho = nulo, alto = nulo, color = nulo)` | `texto` |

## `graficos`

| Función | Devuelve |
|---|---|
| `v3_punto(a, b)` | `numero` |
| `v3_largo(a)` | `numero` |

## `grafo_api`

| Función | Devuelve |
|---|---|
| `grafo_json(g, resolvedores, consulta, variables, operacion, contexto)` | `texto` |

## `grafos`

| Función | Devuelve |
|---|---|
| `grafos_nodo(&mut g, id, datos = nulo)` | `texto` |
| `grafos_arista(&mut g, a, b, peso = nulo, datos = nulo)` | `numero` |
| `grafos_grado(g, id)` | `numero` |
| `grafos_tiene_ciclo(g)` | `booleano` |
| `grafos_dot(g, nombre = nulo)` | `texto` |

## `graph`

| Función | Devuelve |
|---|---|
| `graph_add_edge(&mut g, a, b, peso = nulo, datos = nulo)` | `numero` |

## `graphql`

| Función | Devuelve |
|---|---|
| `graphql_json(g, resolvedores, consulta, variables, operacion, contexto)` | `texto` |

## `gsl`

| Función | Devuelve |
|---|---|
| `gsl_inf()` | `numero` |
| `gsl_gamma(x)` | `numero` |
| `gsl_erfc(x)` | `numero` |
| `gsl_bessel_J0(x)` | `numero` |
| `gsl_integration_qag(f, a, b, &mut opciones = nulo)` | `numero` |
| `gsl_root_brent(f, a, b, tolerancia = nulo)` | `numero` |

## `hdwallet`

| Función | Devuelve |
|---|---|
| `bip39_from_entropy(entropia, idioma = nulo)` | `texto` |
| `ripemd160(datos)` | `texto` |
| `hd_serialize(nodo, publica = nulo, red = nulo)` | `texto` |

## `hexgrid`

| Función | Devuelve |
|---|---|
| `hex_cell(lat, lon, res)` | `texto` |
| `hex_distance(a, b)` | `numero` |

## `historia`

| Función | Devuelve |
|---|---|
| `historia_archivo(&mut r, rev, ruta)` | `texto?` |
| `historia_guardar_objeto(r, tipo_o, datos)` | `texto` |
| `historia_confirmar(&mut r, &mut archivos, mensaje, opciones = nulo)` | `texto` |
| `historia_crear_rama(&mut r, nombre, rev = nulo)` | `texto` |
| `historia_etiquetar(&mut r, nombre, rev = nulo, mensaje = nulo, opciones = nulo)` | `texto` |
| `historia_hash(datos)` | `texto` |

## `hoja`

| Función | Devuelve |
|---|---|
| `hoja_columna(i)` | `texto` |
| `hoja_xlsx(libro)` | `texto` |

## `huella`

| Función | Devuelve |
|---|---|
| `huella_validar(texto)` | `texto?` |

## `huesped`

| Función | Devuelve |
|---|---|
| `huesped_i64_texto(p, con_signo = nulo)` | `texto` |
| `huesped_leer(inst, dir, n)` | `texto` |
| `huesped_texto_c(inst, dir)` | `texto` |
| `huesped_global(inst, nombre)` | `numero` |

## `hypermedia`

| Función | Devuelve |
|---|---|
| `hx_is_request(sol)` | `booleano` |
| `hx_attrs(mapa)` | `texto` |
| `hx_http(r)` | `texto` |

## `i18n`

| Función | Devuelve |
|---|---|
| `i18n_t(i, clave, vars = nulo)` | `texto` |
| `i18n_number(i, n, decimales = nulo)` | `texto` |

## `ident`

| Función | Devuelve |
|---|---|
| `ident_uuid4()` | `texto` |
| `ident_uuid7()` | `texto` |
| `ident_es_uuid(t)` | `booleano` |
| `ident_version_uuid(t)` | `numero` |
| `ident_uuid7_ms(t)` | `numero` |
| `ident_ulid()` | `texto` |
| `ident_ulid_ms(u)` | `numero` |
| `ident_nanoid(largo = nulo)` | `texto` |

## `idiomas`

| Función | Devuelve |
|---|---|
| `idiomas_existe(i, clave)` | `booleano` |
| `idiomas_numero(i, n, decimales = nulo)` | `texto` |

## `ids`

| Función | Devuelve |
|---|---|
| `id_uuid4()` | `texto` |
| `id_uuid7()` | `texto` |
| `id_is_uuid(t)` | `booleano` |
| `id_uuid_version(t)` | `numero` |
| `id_ulid()` | `texto` |
| `id_nanoid(largo)` | `texto` |

## `imagen`

| Función | Devuelve |
|---|---|
| `imagen_codificar_png(img, nivel = 6)` | `texto` |

## `imgui`

| Función | Devuelve |
|---|---|
| `imgui_wants_keyboard(ctx)` | `booleano` |
| `imgui_begin(&mut ctx, titulo, &mut opciones = nulo)` | `booleano` |
| `imgui_button(&mut ctx, etiqueta, &mut opciones = nulo)` | `booleano` |
| `imgui_slider(&mut ctx, etiqueta, valor, minimo_, maximo_, &mut opciones = nulo)` | `numero` |
| `imgui_input_text(&mut ctx, etiqueta, texto, &mut opciones = nulo)` | `texto` |

## `importa3d`

| Función | Devuelve |
|---|---|
| `importa3d_formato(datos, nombre = nulo)` | `texto` |
| `importa3d_exportar(m, formato, opciones = nulo)` | `texto` |

## `indicadores`

| Función | Devuelve |
|---|---|
| `indicadores_caida_maxima(xs)` | `numero` |

## `indice`

| Función | Devuelve |
|---|---|
| `indice_quitar(&mut i, id)` | `booleano` |
| `indice_tamano(i)` | `numero` |

## `infra`

| Función | Devuelve |
|---|---|
| `infra_texto(datos)` | `texto` |

## `ink`

| Función | Devuelve |
|---|---|
| `ink_bold(t)` | `texto` |
| `ink_red(t)` | `texto` |
| `ink_green(t)` | `texto` |
| `ink_hex(color, t)` | `texto` |
| `ink_strip(t)` | `texto` |
| `ink_length(t)` | `numero` |

## `input_sim`

| Función | Devuelve |
|---|---|
| `input_key_name(n)` | `texto` |

## `intermedio`

| Función | Devuelve |
|---|---|
| `intermedio_texto(m)` | `texto` |
| `intermedio_ejecutar(&mut m, nombre, &mut args)` | `numero` |
| `intermedio_mem2reg(&mut f)` | `numero` |
| `intermedio_plegar(f)` | `numero` |
| `intermedio_muerto(f)` | `numero` |
| `intermedio_simplificar(&mut f)` | `numero` |
| `intermedio_cse(&mut f)` | `numero` |
| `intermedio_licm(&mut f)` | `numero` |
| `intermedio_tamano(m)` | `numero` |

## `interruptor`

| Función | Devuelve |
|---|---|
| `interruptor_cubeta(nombre, id)` | `numero` |
| `interruptor_activo(f, nombre, contexto = nulo)` | `booleano` |

## `io`

| Función | Devuelve |
|---|---|
| `io_mostrar_sep(vals: lista, sep: texto)` | `nulo` |
| `io_separador(ancho: numero, car: texto)` | `nulo` |
| `io_tabla(filas: lista)` | `nulo` |
| `io_barra_progreso(actual: numero, total: numero, ancho: numero)` | `texto` |
| `io_leer_lineas(ruta: texto)` | `lista` |
| `io_escribir_lineas(ruta: texto, lineas: lista)` | `nulo` |
| `io_agregar_a_archivo(ruta: texto, texto_nuevo: texto)` | `nulo` |
| `io_leer_csv(ruta: texto)` | `lista` |
| `io_escribir_csv(ruta: texto, filas: lista)` | `nulo` |
| `io_leer_json_simple(ruta: texto)` | `cualquiera` |

## `iouring`

| Función | Devuelve |
|---|---|
| `uring_available()` | `booleano` |
| `uring_read_file(ruta, bloque = nulo)` | `texto` |
| `uring_write_file(ruta, datos)` | `numero` |

## `iso8583`

| Función | Devuelve |
|---|---|
| `iso8583_pack(mti, campos)` | `texto` |
| `iso8583_response_text(codigo)` | `texto` |

## `jit`

| Función | Devuelve |
|---|---|
| `jit_param(f, i)` | `numero` |
| `jit_constante(&mut f, n)` | `numero` |
| `jit_real(&mut f, x)` | `numero` |
| `jit_op(&mut f, op, a, b)` | `numero` |
| `jit_unaria(&mut f, op, a)` | `numero` |
| `jit_comparar(&mut f, cond, a, b)` | `numero` |
| `jit_seleccionar(&mut f, c, a, b)` | `numero` |
| `jit_a_real(&mut f, a)` | `numero` |
| `jit_a_entero(&mut f, a)` | `numero` |
| `jit_variable(&mut f, tipo_v = nulo)` | `numero` |
| `jit_leer(&mut f, var)` | `numero` |
| `jit_bloque(&mut f)` | `numero` |
| `jit_codigo(f, arquitectura = nulo)` | `texto` |
| `jit_llamar(h, args)` | `numero` |

## `jit_asm`

| Función | Devuelve |
|---|---|
| `jit_arg(f, i)` | `numero` |
| `jit_iconst(&mut f, n)` | `numero` |
| `jit_machine_code(f, arquitectura = nulo)` | `texto` |
| `jit_call(h, args)` | `numero` |
| `jit_op_en(&mut f, op, a, b)` | `numero` |

## `jolt`

| Función | Devuelve |
|---|---|
| `jolt_body(&mut m, &mut opciones = nulo)` | `numero` |

## `json`

| Función | Devuelve |
|---|---|
| `json_serializar(val: cualquiera)` | `texto` |
| `json_parsear(txt: texto)` | `cualquiera` |
| `json_bonito(val: cualquiera)` | `texto` |
| `json_valido(txt: texto)` | `booleano` |
| `json_get(obj: cualquiera, ruta: lista)` | `cualquiera` |

## `juego`

| Función | Devuelve |
|---|---|
| `motor_crear(titulo: texto, ancho: numero, alto: numero, fps: numero)` | `mapa` |
| `motor_frame(&mut juego: mapa)` | `booleano` |
| `motor_limpiar(juego: mapa, r: numero, g: numero, b: numero)` | `nulo` |
| `motor_presentar(juego: mapa)` | `nulo` |
| `motor_cerrar(juego: mapa)` | `nulo` |
| `motor_tecla(juego: mapa, scancode: numero)` | `booleano` |
| `motor_tecla_recien(juego: mapa, scancode: numero)` | `booleano` |
| `motor_fps_real(juego: mapa)` | `numero` |
| `camara_seguir(&mut juego: mapa, ex: numero, ey: numero, eancho: numero, ealto: numero)` | `nulo` |
| `camara_mundo_a_pantalla(juego: mapa, x: numero, y: numero)` | `mapa` |
| `entidad_nueva(x: numero, y: numero, ancho: numero, alto: numero)` | `mapa` |
| `entidad_dibujar(ren: numero, e: mapa, r: numero, g: numero, b: numero)` | `nulo` |
| `entidad_dibujar_cam(ren: numero, e: mapa, cam_x: numero, cam_y: numero)` | `nulo` |
| `entidad_colision(a: mapa, b: mapa)` | `booleano` |
| `fisica_aplicar(&mut e: mapa, delta: numero)` | `nulo` |
| `fisica_resolver_suelo(&mut e: mapa, suelo_y: numero)` | `nulo` |
| `fisica_resolver_colision(&mut e: mapa, plat: mapa)` | `booleano` |
| `fisica_borde_pantalla(&mut e: mapa, ancho: numero, alto: numero)` | `nulo` |
| `tilemap_dibujar(ren: numero, tiles: lista, tam: numero, cam_x: numero, cam_y: numero)` | `nulo` |
| `tilemap_tile_en(tiles: lista, tam: numero, x: numero, y: numero)` | `numero` |
| `tilemap_colision_entidad(&mut e: mapa, tiles: lista, tam: numero)` | `nulo` |
| `particulas_actualizar(ps: lista, delta: numero)` | `lista` |
| `particulas_dibujar(ren: numero, ps: lista, cam_x: numero, cam_y: numero)` | `nulo` |
| `hud_barra_vida(ren: numero, e: mapa, x: numero, y: numero, ancho: numero, alto: numero)` | `nulo` |
| `hud_panel(ren: numero, x: numero, y: numero, ancho: numero, alto: numero)` | `nulo` |
| `escena_cambiar(&mut juego: mapa, nombre: texto)` | `nulo` |
| `escena_actual(juego: mapa)` | `texto` |

## `kafka`

| Función | Devuelve |
|---|---|
| `kafka_send_record(&mut p, tema, reg)` | `numero` |
| `kafka_partition_for_key(clave, n)` | `numero` |

## `kubernetes`

| Función | Devuelve |
|---|---|
| `k8s_plural(kind)` | `texto` |
| `k8s_path(api_version, kind, ns = nulo, nombre = nulo, sub = nulo)` | `texto` |

## `kvstore`

| Función | Devuelve |
|---|---|
| `kvstore_get(&mut db, clave, instantanea = nulo)` | `texto` |

## `latido`

| Función | Devuelve |
|---|---|
| `latido_correr(&mut b, modo = nulo)` | `booleano` |
| `latido_puerto(srv)` | `numero` |

## `lector`

| Función | Devuelve |
|---|---|
| `lector_texto(img, modelo = nulo)` | `texto` |
| `lector_alfabeto(modelo)` | `texto` |

## `lee_excel`

| Función | Devuelve |
|---|---|
| `lee_excel_fecha_ms(serial)` | `numero` |

## `libgit2`

| Función | Devuelve |
|---|---|
| `git_revparse(&mut r, rev)` | `texto` |
| `git_current_branch(r)` | `texto` |
| `git_file_at(&mut r, rev, ruta)` | `texto` |
| `git_commit_create(&mut r, &mut archivos, mensaje, &mut opciones = nulo)` | `texto` |
| `git_hash_blob(datos)` | `texto` |

## `libp2p`

| Función | Devuelve |
|---|---|
| `libp2p_peer_id(n)` | `texto` |
| `multiaddr_to_bytes(texto)` | `texto` |
| `libp2p_take_output(&mut c)` | `texto` |
| `libp2p_open_stream(&mut c, protocolo)` | `numero` |
| `libp2p_is_ready(c)` | `booleano` |

## `libpcap`

| Función | Devuelve |
|---|---|
| `pcap_to_bytes(&mut paquetes, &mut opciones = nulo)` | `texto` |

## `libusb`

| Función | Devuelve |
|---|---|
| `libusb_decode_string_descriptor(d)` | `texto` |

## `libwebp`

| Función | Devuelve |
|---|---|
| `webp_encode_lossless(img)` | `texto` |

## `ligero`

| Función | Devuelve |
|---|---|
| `ligero_escalar(db, sql, parametros = nulo)` | `numero` |
| `ligero_ejecutar_lote(db, sql, lista_parametros)` | `numero` |
| `ligero_insertar(db, tabla, objeto)` | `numero` |
| `ligero_actualizar(db, tabla, objeto, clave = nulo)` | `booleano` |
| `ligero_borrar(db, tabla, id, clave = nulo)` | `booleano` |

## `lista`

| Función | Devuelve |
|---|---|
| `rango(inicio: numero, fin: numero? = nulo)` | `lista` |
| `rango_paso(inicio: numero, fin: numero, paso: numero)` | `lista` |
| `lst_suma(lst: lista)` | `numero` |
| `lst_producto(lst: lista)` | `numero` |
| `lst_min(lst: lista)` | `cualquiera` |
| `lst_max(lst: lista)` | `cualquiera` |
| `lst_promedio(lst: lista)` | `numero` |
| `lst_indice(lst: lista, val: cualquiera)` | `numero` |
| `lst_contar(lst: lista, val: cualquiera)` | `numero` |
| `lst_vacia(lst: lista)` | `booleano` |
| `lst_rebanar(lst: lista, inicio: numero, fin: numero)` | `lista` |
| `lst_tomar(lst: lista, n: numero)` | `lista` |
| `lst_saltar(lst: lista, n: numero)` | `lista` |
| `lst_concat(&mut a: lista, b: lista)` | `lista` |
| `lst_unico(lst: lista)` | `lista` |
| `lst_intercalar(lst: lista, sep: cualquiera)` | `lista` |
| `lst_zip(a: lista, b: lista)` | `lista` |
| `lst_enumerar(lst: lista)` | `lista` |
| `lst_a_mapa(&mut lst: lista)` | `cualquiera` |

## `llamada`

| Función | Devuelve |
|---|---|
| `llamada_codificar(e, mensaje, valor)` | `texto` |
| `llamada_marco(mensaje)` | `texto` |

## `logging`

| Función | Devuelve |
|---|---|
| `logging_info(&mut r, m, &mut c = nulo)` | `booleano` |
| `logging_warn(&mut r, m, &mut c = nulo)` | `booleano` |

## `mailbox`

| Función | Devuelve |
|---|---|
| `mail_build(m)` | `texto` |

## `mailer`

| Función | Devuelve |
|---|---|
| `dkim_sign(&mut mensaje, &mut opciones = nulo)` | `texto` |
| `smtp_data(datos)` | `texto` |

## `malla`

| Función | Devuelve |
|---|---|
| `malla_peer_id(n)` | `texto` |
| `malla_peer_id_bytes(texto)` | `texto` |
| `malla_multiaddr_bytes(texto)` | `texto` |
| `malla_multiaddr_texto(b)` | `texto` |
| `malla_abrir_flujo(&mut c, protocolo)` | `numero` |
| `malla_lista(c)` | `booleano` |

## `malla_geo`

| Función | Devuelve |
|---|---|
| `malla_orientacion(a, b, c)` | `numero` |
| `malla_area(poli)` | `numero` |
| `malla_es_convexo(poli)` | `booleano` |
| `malla_localizar(puntos, triangulos, p)` | `numero` |

## `mando`

| Función | Devuelve |
|---|---|
| `mando_nombre_pagina(pagina)` | `texto` |
| `mando_nombre_uso(uso)` | `texto` |
| `mando_codificar(desc, id, valores, tipo_r = nulo)` | `texto` |
| `mando_descriptor(m)` | `texto` |
| `mando_escribir(m, datos)` | `numero` |
| `mando_leer(m, tam, tiempo_max = nulo)` | `texto` |

## `manipulador`

| Función | Devuelve |
|---|---|
| `manipulador_activo(g)` | `booleano` |

## `mapa`

| Función | Devuelve |
|---|---|
| `mapa_get(m: cualquiera, clave: texto, por_defecto: cualquiera)` | `cualquiera` |
| `mapa_tiene(m: cualquiera, clave: texto)` | `booleano` |
| `mapa_tamano(m: cualquiera)` | `numero` |
| `mapa_vacio(m: cualquiera)` | `booleano` |
| `mapa_fusionar(&mut a: cualquiera, &mut b: cualquiera)` | `cualquiera` |
| `mapa_desde_pares(pares: lista)` | `cualquiera` |
| `mapa_valores(m: cualquiera)` | `lista` |
| `mapa_pares(m: cualquiera)` | `lista` |
| `mapa_invertir(m: cualquiera)` | `cualquiera` |
| `mapa_frecuencia(lst: lista)` | `cualquiera` |
| `mapa_agrupar_por_texto(lst: lista)` | `cualquiera` |

## `mapeador`

| Función | Devuelve |
|---|---|
| `mapeador_contar(q)` | `numero` |
| `mapeador_agregado(q, funcion_ag, campo)` | `numero` |
| `mapeador_actualizar_donde(q, datos)` | `numero` |

## `marcado`

| Función | Devuelve |
|---|---|
| `marcado_escapar(t)` | `texto` |
| `marcado_html(texto)` | `texto` |

## `marea`

| Función | Devuelve |
|---|---|
| `marea_termino(h)` | `booleano` |
| `marea_conjunto_lanzar(&mut cj, f)` | `numero` |
| `marea_difundir(d, v)` | `numero` |
| `marea_disponibles(s)` | `numero` |
| `marea_sumar(c, d)` | `numero` |
| `marea_valor(c)` | `numero` |
| `marea_cancelada(f)` | `booleano` |
| `marea_dormir(ms, ficha = nulo)` | `booleano` |

## `markdown`

| Función | Devuelve |
|---|---|
| `markdown_html(texto)` | `texto` |

## `matematica`

| Función | Devuelve |
|---|---|
| `mat_clamp(val: numero, min_v: numero, max_v: numero)` | `numero` |
| `mat_lerp(a: numero, b: numero, t: numero)` | `numero` |
| `mat_signo(n: numero)` | `numero` |
| `mat_redondear_d(n: numero, d: numero)` | `numero` |
| `mat_mcd(a: numero, b: numero)` | `numero` |
| `mat_mcm(a: numero, b: numero)` | `numero` |
| `mat_es_primo(n: numero)` | `booleano` |
| `mat_primos_hasta(n: numero)` | `lista` |
| `mat_factorial(n: numero)` | `numero` |
| `mat_comb(n: numero, k: numero)` | `numero` |
| `mat_fibonacci(n: numero)` | `numero` |
| `mat_fibonacci_lista(n: numero)` | `lista` |
| `mat_pow_int(base: numero, exp: numero)` | `numero` |
| `mat_suma_1_n(n: numero)` | `numero` |
| `mat_suma_cuadrados(n: numero)` | `numero` |

## `matriz`

| Función | Devuelve |
|---|---|
| `matriz_min(m, eje = nulo)` | `numero` |
| `matriz_argmax(m)` | `numero` |
| `matriz_casi_igual(a, b, tolerancia = nulo)` | `booleano` |

## `memoria_rapida`

| Función | Devuelve |
|---|---|
| `memoria_crc16(t)` | `numero` |
| `memoria_ranura(clave)` | `numero` |
| `memoria_resp(args)` | `texto` |
| `memoria_es_error(v)` | `booleano` |
| `memoria_nodo_de(cl, clave)` | `texto` |
| `memoria_mset(&mut c, m)` | `texto` |
| `memoria_borrar(&mut c, ks)` | `numero` |

## `mensaje_bancario`

| Función | Devuelve |
|---|---|
| `mensaje_bancario_enmascarar(pan)` | `texto` |
| `mensaje_bancario_respuesta_mti(mti)` | `texto` |
| `mensaje_bancario_luhn(pan)` | `booleano` |

## `meshio`

| Función | Devuelve |
|---|---|
| `meshio_export(m, formato, &mut opciones = nulo)` | `texto` |

## `meshopt`

| Función | Devuelve |
|---|---|
| `meshopt_half(v)` | `numero` |
| `meshopt_triangle_count(m)` | `numero` |

## `metricas`

| Función | Devuelve |
|---|---|
| `metricas_valor(&mut m, etiquetas = nulo)` | `numero` |

## `metrics`

| Función | Devuelve |
|---|---|
| `metrics_render(r)` | `texto` |

## `mezcla`

| Función | Devuelve |
|---|---|
| `mezcla_md5_muestras(canales, bits)` | `texto` |
| `mezcla_flac_codificar(sonido, opciones = nulo)` | `texto` |
| `mezcla_cuadros(f)` | `numero` |
| `mezcla_pico(f)` | `numero` |
| `mezcla_rms(f)` | `numero` |
| `mezcla_wav(f)` | `texto` |

## `mezcla_mp3`

| Función | Devuelve |
|---|---|
| `mp3_es(datos)` | `booleano` |

## `mezcla_vorbis`

| Función | Devuelve |
|---|---|
| `vorbis_es(datos)` | `booleano` |

## `mini_gui`

| Función | Devuelve |
|---|---|
| `mini_comenzar(&mut ctx, titulo, rect, banderas = nulo)` | `booleano` |
| `mini_boton(&mut ctx, etiqueta)` | `booleano` |
| `mini_casilla(&mut ctx, etiqueta, valor)` | `booleano` |
| `mini_opcion(&mut ctx, etiqueta, activo)` | `booleano` |
| `mini_deslizador(&mut ctx, minimo_, valor, maximo_, paso)` | `numero` |
| `mini_propiedad(&mut ctx, nombre, minimo_, valor, maximo_, paso, inc_por_pixel = nulo)` | `numero` |
| `mini_progreso(&mut ctx, actual, maximo_, modificable)` | `numero` |
| `mini_editar(&mut ctx, texto, maximo_ = nulo)` | `texto` |
| `mini_combo(&mut ctx, items, seleccionado)` | `numero` |

## `mixer`

| Función | Devuelve |
|---|---|
| `flac_encode(sonido, &mut opciones = nulo)` | `texto` |

## `molde`

| Función | Devuelve |
|---|---|
| `molde_renombrar(nombre, estilo = nulo)` | `texto` |
| `molde_a_json(m, v, con_sangria = nulo)` | `texto` |
| `molde_a_csv(m, lista)` | `texto` |
| `molde_a_query(m, v)` | `texto` |
| `molde_a_binario(m, v)` | `texto` |

## `molecula`

| Función | Devuelve |
|---|---|
| `molecula_peso(m)` | `numero` |
| `molecula_masa_exacta(m)` | `numero` |
| `molecula_atomos_pesados(m)` | `numero` |
| `molecula_hidrogenos(m)` | `numero` |
| `molecula_carga(m)` | `numero` |
| `molecula_anillos(m)` | `numero` |
| `molecula_anillos_aromaticos(m)` | `numero` |
| `molecula_aceptores(m)` | `numero` |
| `molecula_donadores(m)` | `numero` |
| `molecula_rotables(m)` | `numero` |
| `molecula_tpsa(m)` | `numero` |
| `molecula_contiene(m, patron)` | `booleano` |

## `money`

| Función | Devuelve |
|---|---|
| `money_compare(a, b)` | `numero` |
| `money_equals(a, b)` | `booleano` |
| `money_text(a)` | `texto` |
| `money_format(a, decimales = nulo, miles = nulo, coma = nulo)` | `texto` |

## `mosaico`

| Función | Devuelve |
|---|---|
| `mosaico_dentro(m, cx, cy)` | `booleano` |
| `mosaico_solido(m, capa, x, y)` | `booleano` |
| `mosaico_choca(m, capa, caja)` | `booleano` |

## `mp3`

| Función | Devuelve |
|---|---|
| `mp3_is_mp3(datos)` | `booleano` |

## `mqtt`

| Función | Devuelve |
|---|---|
| `mqtt_connack_packet(session_present, code = nulo, version = nulo)` | `texto` |
| `mqtt_matches(filter, topic)` | `booleano` |

## `msgpack`

| Función | Devuelve |
|---|---|
| `msgpack_encode(v)` | `texto` |

## `multitud`

| Función | Devuelve |
|---|---|
| `multitud_llegaron(m)` | `booleano` |
| `multitud_distancia_minima(m)` | `numero` |

## `nats`

| Función | Devuelve |
|---|---|
| `nats_match(patron, asunto)` | `booleano` |
| `nats_subscribe(&mut nc, asunto, &mut opciones = nulo)` | `texto` |

## `navegacion`

| Función | Devuelve |
|---|---|
| `navegacion_libre(m, x, fy)` | `booleano` |
| `navegacion_vision(m, a, b)` | `booleano` |
| `navegacion_largo(camino)` | `numero` |
| `navegacion_poligono_en(nm, punto)` | `numero` |

## `nlp`

| Función | Devuelve |
|---|---|
| `nlp_similitud_coseno(vec_a, vec_b)` | `numero` |
| `nlp_distancia_levenshtein(a_texto_entrada, b_texto_entrada)` | `numero` |
| `nlp_similitud_jaccard(tokens_a, tokens_b)` | `numero` |

## `nodos`

| Función | Devuelve |
|---|---|
| `nodos_es(n, tipo_c)` | `booleano` |
| `nodos_ruta(n)` | `texto` |
| `nodos_contar(n)` | `numero` |
| `nodos_imprimir(n)` | `texto` |

## `noise`

| Función | Devuelve |
|---|---|
| `noise_perlin(r, x, yv, z = nulo)` | `numero` |

## `noise_protocol`

| Función | Devuelve |
|---|---|
| `noise_write(&mut e, carga = nulo)` | `texto` |
| `noise_read(&mut e, mensaje)` | `texto` |
| `noise_encrypt(&mut t, datos)` | `texto` |
| `noise_decrypt(&mut t, datos)` | `texto` |

## `notify`

| Función | Devuelve |
|---|---|
| `notify_glob_match(patron, nombre)` | `booleano` |

## `nucleo`

| Función | Devuelve |
|---|---|
| `nucleo_ensamblar(texto)` | `texto` |
| `nucleo_desensamblar(prog)` | `texto` |
| `nucleo_mapa_poner(&mut m, clave, valor)` | `numero` |

## `nuklear`

| Función | Devuelve |
|---|---|
| `nk_button_label(&mut ctx, etiqueta)` | `booleano` |
| `nk_begin(&mut ctx, title, rect, flags = nulo)` | `booleano` |

## `numerica`

| Función | Devuelve |
|---|---|
| `numerica_suma(xs)` | `numero` |
| `numerica_media(xs)` | `numero` |
| `numerica_mediana(&mut xs)` | `numero` |
| `numerica_percentil(&mut xs, p)` | `numero` |
| `numerica_varianza(xs, poblacion = nulo)` | `numero` |
| `numerica_desviacion(xs, poblacion = nulo)` | `numero` |
| `numerica_covarianza(xs, ys)` | `numero` |
| `numerica_correlacion(xs, ys)` | `numero` |
| `numerica_integrar(f, a, b, n = nulo)` | `numero` |
| `numerica_raiz(f, a, b, tolerancia = nulo)` | `numero` |
| `numerica_derivada(f, x, h = nulo)` | `numero` |

## `numero`

| Función | Devuelve |
|---|---|
| `numero_decimales(n, decimales = nulo)` | `texto` |
| `numero_formato_miles(n, separador_miles = nulo, separador_decimal = nulo)` | `texto` |
| `numero_moneda(n, moneda = nulo)` | `texto` |
| `numero_porcentaje(n, decimales = nulo)` | `texto` |
| `numero_cientifico(n, decimales = nulo)` | `texto` |
| `log10_aprox(n)` | `numero` |
| `log_natural(n)` | `numero` |
| `log_base(n, base)` | `numero` |
| `seno(x)` | `numero` |
| `coseno(x)` | `numero` |
| `tangente(x)` | `numero` |
| `grados_a_rad(deg)` | `numero` |
| `rad_a_grados(rad)` | `numero` |
| `suma(lista)` | `numero` |
| `media(lista)` | `numero` |
| `mediana(&mut lista)` | `numero` |
| `moda(lista)` | `numero` |
| `varianza(lista)` | `numero` |
| `desviacion_estandar(lista)` | `numero` |
| `percentil(&mut lista, p)` | `numero` |
| `redondear_a(n, multiplo)` | `numero` |
| `limitar(n, min_val, max_val)` | `numero` |
| `mapear_rango(n, desde_min, desde_max, hasta_min, hasta_max)` | `numero` |
| `lerp(a, b, t)` | `numero` |
| `aleatorio_entero(min_val, max_val)` | `numero` |
| `numero_a_base(n, base)` | `texto` |
| `a_binario(n)` | `texto` |
| `a_octal(n)` | `texto` |
| `a_hex(n)` | `texto` |

## `objetos`

| Función | Devuelve |
|---|---|
| `objetos_codificar(s, ruta)` | `texto` |
| `objetos_url_firmada(&mut c, metodo, bucket = nulo, clave = nulo, segundos = nulo, ahora_ms = nulo, &mut consulta_extra = nulo)` | `texto` |
| `objetos_leer_error(texto)` | `texto` |

## `oidc`

| Función | Devuelve |
|---|---|
| `oidc_b64url(t)` | `texto` |
| `oidc_authorization_url(c)` | `texto` |
| `oidc_needs_refresh(tokens, now_ms = nulo, margin_s = nulo)` | `booleano` |

## `oido`

| Función | Devuelve |
|---|---|
| `oido_texto(m, tokens)` | `texto` |

## `openapi`

| Función | Devuelve |
|---|---|
| `openapi_json(&mut c)` | `texto` |

## `openblas`

| Función | Devuelve |
|---|---|
| `openblas_det(A)` | `numero` |

## `optimalla`

| Función | Devuelve |
|---|---|
| `optimalla_media(v)` | `numero` |
| `optimalla_snorm(v, bits)` | `numero` |
| `optimalla_unorm(v, bits)` | `numero` |
| `optimalla_triangulos(m)` | `numero` |

## `oraculo`

| Función | Devuelve |
|---|---|
| `oraculo_texto(m, tokens)` | `texto` |
| `oraculo_muestrear(logits, opciones, &mut estado)` | `numero` |
| `oraculo_completar(&mut m, prompt, opciones = nulo)` | `texto` |

## `orden`

| Función | Devuelve |
|---|---|
| `orden_ayuda(o)` | `texto` |

## `orquesta`

| Función | Devuelve |
|---|---|
| `orquesta_plural(kind)` | `texto` |
| `orquesta_ruta(api_version, kind, ns = nulo, nombre = nulo, sub = nulo)` | `texto` |
| `orquesta_borrar(k, api_version, kind, ns = nulo, nombre = nulo, opciones = nulo)` | `booleano` |
| `orquesta_logs(k, ns = nulo, pod = nulo, opciones = nulo)` | `texto` |

## `panal`

| Función | Devuelve |
|---|---|
| `panal_area_km2(res)` | `numero` |
| `panal_celda(lat, lon, res)` | `texto` |
| `panal_distancia(a, b)` | `numero` |
| `panal_padre(id, res = nulo)` | `texto` |
| `panal_geojson(ids, &mut propiedades = nulo)` | `texto` |
| `panal_plano_distancia(a, b)` | `numero` |

## `panel`

| Función | Devuelve |
|---|---|
| `panel_ventana(&mut ctx, titulo, opciones = nulo)` | `booleano` |
| `panel_ayuda(&mut ctx, texto)` | `booleano` |
| `panel_boton(&mut ctx, etiqueta, opciones = nulo)` | `booleano` |
| `panel_casilla(&mut ctx, etiqueta, valor)` | `booleano` |
| `panel_radio(&mut ctx, etiqueta, activo)` | `booleano` |
| `panel_deslizador(&mut ctx, etiqueta, valor, minimo_, maximo_, opciones = nulo)` | `numero` |
| `panel_arrastrar(&mut ctx, etiqueta, valor, opciones = nulo)` | `numero` |
| `panel_entrada_texto(&mut ctx, etiqueta, texto, opciones = nulo)` | `texto` |
| `panel_seleccionable(&mut ctx, etiqueta, seleccionado)` | `booleano` |
| `panel_combo(&mut ctx, etiqueta, indice, opciones_)` | `numero` |
| `panel_lista(&mut ctx, etiqueta, indice, items, alto_items = nulo)` | `numero` |
| `panel_arbol(&mut ctx, etiqueta, opciones = nulo)` | `booleano` |
| `panel_cabecera(&mut ctx, etiqueta, opciones = nulo)` | `booleano` |
| `panel_pestanas(&mut ctx, etiqueta, nombres, indice)` | `numero` |

## `paquete_bin`

| Función | Devuelve |
|---|---|
| `paquete_codificar(v)` | `texto` |

## `parallel`

| Función | Devuelve |
|---|---|
| `par_sum(lista)` | `numero` |

## `paseo`

| Función | Devuelve |
|---|---|
| `paseo_clave_texto(clave)` | `texto` |
| `paseo_clave_de_texto(t)` | `texto` |
| `paseo_firmar(secreta, &mut datos, &mut opciones = nulo)` | `texto` |

## `paseto`

| Función | Devuelve |
|---|---|
| `paseto_sign(secreta, &mut datos, &mut opciones = nulo)` | `texto` |

## `password`

| Función | Devuelve |
|---|---|
| `bcrypt_hash(contrasena, costo = nulo, sal = nulo)` | `texto` |
| `hash_password(contrasena, &mut opciones = nulo)` | `texto` |
| `password_verify(contrasena, h)` | `booleano` |
| `password_needs_rehash(h, &mut opciones = nulo)` | `booleano` |

## `payments`

| Función | Devuelve |
|---|---|
| `payments_status(p)` | `texto` |
| `payments_format(monto, moneda = nulo)` | `texto` |

## `pdf`

| Función | Devuelve |
|---|---|
| `pdf_text_width(texto, fuente = nulo, tamano = nulo)` | `numero` |
| `pdf_add_page(&mut d, tamano = nulo)` | `numero` |
| `pdf_text(&mut d, x, y, texto, &mut opciones = nulo)` | `numero` |
| `pdf_bytes(&mut d)` | `texto` |

## `permisos`

| Función | Devuelve |
|---|---|
| `permisos_puede(p, usuario, recurso, accion, dominio = nulo)` | `booleano` |

## `piloto`

| Función | Devuelve |
|---|---|
| `piloto_titulo(&mut p)` | `texto` |
| `piloto_url(&mut p)` | `texto` |
| `piloto_texto(&mut p, selector)` | `texto` |
| `piloto_captura(&mut p, opciones = nulo)` | `texto` |
| `piloto_fijar_cookie(&mut p, nombre, valor, url)` | `booleano` |

## `pines`

| Función | Devuelve |
|---|---|
| `pines_sim_nivel(chip, linea)` | `numero` |
| `pines_i2c_escribir_leer(&mut bus, dir, bytes, n)` | `texto` |
| `pines_i2c_leer_registro(&mut bus, dir, registro, n)` | `texto` |
| `pines_i2c_leer_byte(&mut bus, dir, registro)` | `numero` |
| `pines_spi_transferir(&mut spi, bytes)` | `texto` |

## `pizarra`

| Función | Devuelve |
|---|---|
| `pizarra_contiene(ob, x, y)` | `booleano` |
| `pizarra_deshacer(&mut pz)` | `booleano` |
| `pizarra_rehacer(&mut pz)` | `booleano` |
| `pizarra_a_json(pz)` | `texto` |
| `pizarra_exportar(pz, formato, con_seleccion = nulo)` | `texto` |

## `plantilla`

| Función | Devuelve |
|---|---|
| `plantilla_render(texto, datos = nulo)` | `texto` |

## `portaudio`

| Función | Devuelve |
|---|---|
| `pa_is_stream_stopped(f)` | `booleano` |
| `pa_process_stream(&mut f, segundos)` | `numero` |

## `pregunta`

| Función | Devuelve |
|---|---|
| `pregunta_texto(mensaje, opciones = nulo)` | `texto` |
| `pregunta_numero(mensaje, min = nulo, max = nulo, opciones = nulo)` | `numero` |

## `proceso`

| Función | Devuelve |
|---|---|
| `proceso_tic(m)` | `numero` |

## `progreso`

| Función | Devuelve |
|---|---|
| `progreso_linea(p)` | `texto` |

## `progress`

| Función | Devuelve |
|---|---|
| `progress_line(p)` | `texto` |

## `prompt`

| Función | Devuelve |
|---|---|
| `prompt_confirm(mensaje, defecto = nulo)` | `booleano` |

## `protobuf`

| Función | Devuelve |
|---|---|
| `protobuf_encode(e, mensaje, valor)` | `texto` |

## `puertos`

| Función | Devuelve |
|---|---|
| `puertos_msearch(objetivo, espera_s = nulo)` | `texto` |
| `puertos_soap(servicio, accion, args)` | `texto` |
| `puertos_ip_externa(gw)` | `texto` |
| `puertos_natpmp_peticion(protocolo, interno, externo, duracion_s)` | `texto` |

## `qrcode`

| Función | Devuelve |
|---|---|
| `qr_to_svg(q, opciones = nulo)` | `texto` |

## `quaternion`

| Función | Devuelve |
|---|---|
| `quat_allclose(a, b, tol = nulo)` | `booleano` |

## `queue`

| Función | Devuelve |
|---|---|
| `queue_add(&mut c, tipo_t, datos, opciones = nulo)` | `texto` |
| `queue_process(&mut c, manejadores, limite = nulo)` | `numero` |

## `quinn`

| Función | Devuelve |
|---|---|
| `quic_is_connected(q)` | `booleano` |
| `h3_request(&mut q, method, authority, path, headers = nulo, body = nulo)` | `numero` |

## `raft`

| Función | Devuelve |
|---|---|
| `raft_propose(&mut n, cmd)` | `numero` |
| `raft_network_leader(r)` | `texto` |

## `rastreo`

| Función | Devuelve |
|---|---|
| `rastreo_coincide(patron, ruta)` | `booleano` |

## `ratelimit`

| Función | Devuelve |
|---|---|
| `ratelimit_allow(&mut f, clave, costo = nulo)` | `booleano` |
| `ratelimit_wait_ms(&mut f, clave)` | `numero` |

## `rayo_json`

| Función | Devuelve |
|---|---|
| `rayo_json_crudo(d, puntero)` | `texto?` |
| `rayo_json_existe(d, puntero)` | `booleano` |
| `rayo_json_contar(d, puntero)` | `numero` |
| `rayo_json_minificar(texto)` | `texto` |
| `rayo_json_a_lineas(valores)` | `texto` |

## `rbac`

| Función | Devuelve |
|---|---|
| `rbac_can(p, usuario, recurso, accion, dominio = nulo)` | `booleano` |

## `rdkit`

| Función | Devuelve |
|---|---|
| `mol_to_smiles(&mut m)` | `texto` |
| `calc_mol_formula(m)` | `texto` |
| `num_rotatable_bonds(m)` | `numero` |
| `calc_tpsa(m)` | `numero` |
| `has_substruct_match(m, patron)` | `booleano` |

## `recolecta`

| Función | Devuelve |
|---|---|
| `recolecta_resolver(base, rel)` | `texto` |
| `recolecta_permitido(robots, ruta_o_url)` | `booleano` |

## `recolector`

| Función | Devuelve |
|---|---|
| `recolector_plantilla(t, e)` | `texto` |
| `recolector_bulk(evs, indice)` | `texto` |

## `red`

| Función | Devuelve |
|---|---|
| `get(url: texto)` | `mapa` |
| `get_json(url: texto)` | `cualquiera` |
| `post(url: texto, cuerpo: texto, tipo_contenido: texto)` | `mapa` |
| `post_json(url: texto, datos: cualquiera)` | `mapa` |
| `put_json(url: texto, datos: cualquiera)` | `mapa` |
| `delete(url: texto)` | `mapa` |
| `peticion(metodo: texto, url: texto, cuerpo: texto, cabeceras: mapa)` | `mapa` |
| `peticion_auth(metodo: texto, url: texto, token: texto)` | `mapa` |
| `respuesta_ok(resp: mapa)` | `booleano` |
| `respuesta_json(resp: mapa)` | `cualquiera` |
| `url_codificar_params(params: mapa)` | `texto` |
| `url_con_params(base: texto, params: mapa)` | `texto` |
| `udp_abrir(puerto: numero)` | `numero` |
| `udp_abrir_emisor()` | `numero` |
| `udp_mandar(sock: numero, host: texto, puerto: numero, datos: texto)` | `nulo` |
| `udp_mandar_json(sock: numero, host: texto, puerto: numero, datos: cualquiera)` | `nulo` |
| `udp_leer(sock: numero)` | `mapa` |
| `udp_terminar(sock: numero)` | `nulo` |
| `ws_guid()` | `texto` |
| `ws_aceptacion(clave: texto)` | `texto` |
| `ws_conectar_url(url: texto)` | `mapa` |
| `ws_conectar(host: texto, puerto: numero, ruta = "/")` | `mapa` |
| `ws_es_solicitud(req: mapa)` | `booleano` |
| `ws_aceptar(srv: numero, req: mapa)` | `mapa` |
| `ws_trama(conn: mapa, opcode: numero, datos: texto)` | `texto` |
| `servidor_crear(puerto: numero)` | `numero` |
| `servidor_solicitud(srv: numero)` | `mapa` |
| `servidor_responder(req: mapa, estado: numero, cuerpo: texto)` | `nulo` |
| `servidor_responder_json(req: mapa, estado: numero, datos: cualquiera)` | `nulo` |

## `redisx`

| Función | Devuelve |
|---|---|
| `redisx_slot(clave)` | `numero` |
| `redisx_mset(&mut c, m)` | `texto` |

## `regex`

| Función | Devuelve |
|---|---|
| `regex_coincidir(patron: texto, txt: texto)` | `booleano` |
| `regex_buscar(patron: texto, txt: texto)` | `cualquiera` |
| `regex_buscar_todos(patron: texto, txt: texto)` | `lista` |
| `regex_reemplazar(patron: texto, txt: texto, reemplazo: texto)` | `texto` |
| `regex_dividir(patron: texto, txt: texto)` | `lista` |
| `es_email(txt: texto)` | `booleano` |
| `es_numero_txt(txt: texto)` | `booleano` |
| `es_url(txt: texto)` | `booleano` |

## `registro`

| Función | Devuelve |
|---|---|
| `registro_nivel_de(nombre)` | `texto` |
| `registro_activo(r, nivel)` | `booleano` |
| `registro_formatear(ev, patron = nulo)` | `texto` |
| `registro_json(&mut ev)` | `texto` |
| `registro_evento(&mut r, nivel, mensaje, &mut campos = nulo)` | `booleano` |
| `registro_depuracion(&mut r, m, &mut c = nulo)` | `booleano` |
| `registro_info(&mut r, m, &mut c = nulo)` | `booleano` |
| `registro_aviso(&mut r, m, &mut c = nulo)` | `booleano` |
| `registro_error(&mut r, m, &mut c = nulo)` | `booleano` |
| `registro_fatal(&mut r, m, &mut c = nulo)` | `booleano` |

## `regla`

| Función | Devuelve |
|---|---|
| `regla_rut_valido(rut)` | `booleano` |

## `reloj`

| Función | Devuelve |
|---|---|
| `reloj_coincide(c, ms)` | `booleano` |
| `reloj_siguiente(c, ms)` | `numero` |
| `reloj_formato(c, ms)` | `texto` |

## `resilience`

| Función | Devuelve |
|---|---|
| `retry(f, intentos = nulo, espera_ms = nulo, factor = nulo)` | `texto` |
| `breaker_state(&mut c)` | `texto` |

## `resiste`

| Función | Devuelve |
|---|---|
| `resiste_estado(&mut c)` | `texto` |
| `resiste_llamar(&mut c, f)` | `texto` |

## `revelado`

| Función | Devuelve |
|---|---|
| `revelado_a_bytes(img, formato = nulo, opciones = nulo)` | `texto` |

## `rich`

| Función | Devuelve |
|---|---|
| `rich_table(encabezados, filas, opciones = nulo)` | `texto` |
| `rich_tree(raiz)` | `texto` |

## `ruido`

| Función | Devuelve |
|---|---|
| `ruido_perlin(r, x, yv, z = nulo)` | `numero` |
| `ruido_simplex(r, x, yv)` | `numero` |
| `ruido_valor(r, x, yv)` | `numero` |
| `ruido_celular(r, x, yv)` | `numero` |
| `ruido_fractal(r, x, yv, opciones = nulo)` | `numero` |
| `ruido_ascii(mapa)` | `texto` |

## `rustls`

| Función | Devuelve |
|---|---|
| `rustls_is_ready(c)` | `booleano` |

## `s3`

| Función | Devuelve |
|---|---|
| `s3_presign_url(&mut c, metodo, bucket = nulo, clave = nulo, segundos = nulo, ahora_ms = nulo, &mut consulta_extra = nulo)` | `texto` |

## `scenetree`

| Función | Devuelve |
|---|---|
| `scene_path(n)` | `texto` |

## `schedule`

| Función | Devuelve |
|---|---|
| `tz_format(zona, ms)` | `texto` |

## `scrape`

| Función | Devuelve |
|---|---|
| `scrape_text(nodo)` | `texto` |

## `sdl`

| Función | Devuelve |
|---|---|
| `sdl_tecla_presionada(eventos: lista, scancode: numero)` | `booleano` |
| `sdl_tecla_soltada(eventos: lista, scancode: numero)` | `booleano` |
| `sdl_quiere_salir(eventos: lista)` | `booleano` |
| `sdl_fps_limitar(objetivo: numero, ultimo_tick: numero)` | `numero` |
| `sdl_delta_tiempo(ultimo_tick: numero)` | `numero` |
| `sdl_circulo(ren: numero, cx: numero, cy: numero, radio: numero)` | `nulo` |
| `acotar(valor: numero, minimo: numero, maximo: numero)` | `numero` |
| `distancia(x1: numero, y1: numero, x2: numero, y2: numero)` | `numero` |
| `lerp(a: numero, b: numero, t: numero)` | `numero` |
| `signo(n: numero)` | `numero` |

## `secp256k1`

| Función | Devuelve |
|---|---|
| `secp256k1_public_key(priv, comprimida = nulo)` | `texto` |
| `secp256k1_sign(priv, resumen)` | `texto` |
| `secp256k1_verify(pub, resumen, firma)` | `booleano` |
| `schnorr_sign(priv, mensaje, aux = nulo)` | `texto` |

## `secretos`

| Función | Devuelve |
|---|---|
| `secretos_clave()` | `texto` |
| `secretos_es_cifrado(v)` | `booleano` |
| `secretos_cifrar_json(&mut datos, clave, en_claro = nulo)` | `texto` |
| `secretos_cifrar_env(texto, clave, en_claro = nulo)` | `texto` |
| `secretos_rotar_json(texto, vieja, nueva)` | `texto` |

## `secrets`

| Función | Devuelve |
|---|---|
| `secrets_key()` | `texto` |
| `secrets_encrypt_json(&mut datos, clave, en_claro = nulo)` | `texto` |

## `segundo_factor`

| Función | Devuelve |
|---|---|
| `segundo_factor_base32(bytes)` | `texto` |
| `segundo_factor_desde_base32(texto)` | `texto` |
| `segundo_factor_secreto(bytes_n = nulo)` | `texto` |
| `segundo_factor_hotp(secreto, contador, digitos = nulo)` | `texto` |
| `segundo_factor_totp(secreto, ms = nulo, paso_s = nulo, digitos = nulo)` | `texto` |
| `segundo_factor_verificar(secreto, codigo, ventana = nulo, ms = nulo, paso_s = nulo)` | `booleano` |
| `segundo_factor_uri(secreto, cuenta, emisor = nulo)` | `texto` |

## `semilla`

| Función | Devuelve |
|---|---|
| `semilla_desde_entropia(entropia, idioma = nulo)` | `texto` |
| `semilla_a_entropia(frase, idioma = nulo)` | `texto` |
| `semilla_valida(frase, idioma = nulo)` | `booleano` |
| `semilla_pbkdf2_sha512(clave, sal, iteraciones, largo)` | `texto` |
| `semilla_a_semilla(frase, contrasena = nulo)` | `texto` |
| `semilla_ripemd160(datos)` | `texto` |
| `semilla_hash160(x)` | `texto` |
| `semilla_base58(b)` | `texto` |
| `semilla_de_base58(s)` | `texto` |
| `semilla_base58check(b)` | `texto` |
| `semilla_de_base58check(s)` | `texto` |
| `semilla_segwit(hrp, version, programa)` | `texto` |
| `semilla_extendida(nodo, publica = nulo, red = nulo)` | `texto` |
| `semilla_wif(nodo, red = nulo)` | `texto` |
| `semilla_direccion(nodo, tipo_ = nulo, red = nulo)` | `texto` |

## `senal`

| Función | Devuelve |
|---|---|
| `senal_codificar(m)` | `texto` |
| `senal_saludo()` | `texto` |
| `senal_invocar(&mut c, metodo, args = nulo)` | `numero?` |
| `senal_flujo_cada(&mut c, metodo, args, fn)` | `numero` |

## `sensor`

| Función | Devuelve |
|---|---|
| `sensor_paquete_conectar(o)` | `texto` |
| `sensor_paquete_connack(presente, codigo = nulo, version = nulo)` | `texto` |
| `sensor_paquete_publicar(topico, mensaje, o = nulo, version = nulo)` | `texto` |
| `sensor_paquete_puback(id)` | `texto` |
| `sensor_paquete_pubrec(id)` | `texto` |
| `sensor_paquete_pubrel(id)` | `texto` |
| `sensor_paquete_pubcomp(id)` | `texto` |
| `sensor_paquete_suscribir(id, filtros, version)` | `texto` |
| `sensor_paquete_suback(id, codigos)` | `texto` |
| `sensor_paquete_ping()` | `texto` |
| `sensor_coincide(filtro, topico)` | `booleano` |
| `sensor_publicar(&mut c, topico, mensaje, opciones = nulo)` | `numero?` |
| `sensor_suscribir(&mut c, filtro, qos = nulo)` | `numero` |
| `sensor_pendientes(c)` | `numero` |

## `serde`

| Función | Devuelve |
|---|---|
| `serde_to_json(m, v, con_sangria = nulo)` | `texto` |

## `serialport`

| Función | Devuelve |
|---|---|
| `cobs_encode(datos, delimitar = nulo)` | `texto` |
| `cobs_decode(datos)` | `texto` |
| `modbus_crc(datos)` | `numero` |

## `serie`

| Función | Devuelve |
|---|---|
| `serie_codigo_velocidad(v)` | `numero` |
| `serie_cflag(base, opciones = nulo, k = nulo)` | `numero` |
| `serie_escribir(p, datos)` | `numero` |
| `serie_leer(&mut p)` | `texto` |
| `serie_leer_exacto(&mut p, n, tiempo_max = nulo)` | `texto` |
| `serie_leer_linea(&mut p, tiempo_max = nulo, delimitador = nulo)` | `texto?` |
| `serie_slip_codificar(datos)` | `texto` |
| `serie_slip_decodificar(datos)` | `texto` |
| `serie_cobs_codificar(datos, delimitar = nulo)` | `texto` |
| `serie_cobs_decodificar(datos)` | `texto` |
| `serie_crc_modbus(datos)` | `numero` |
| `serie_modbus_peticion(unidad, funcion_m, direccion, valor)` | `texto` |

## `shader`

| Función | Devuelve |
|---|---|
| `shader_translate(source, target, options = nulo)` | `texto` |

## `signalr`

| Función | Devuelve |
|---|---|
| `signalr_invoke(&mut c, metodo, args = nulo)` | `numero` |

## `simbolo`

| Función | Devuelve |
|---|---|
| `simbolo_contiene(e, x)` | `booleano` |
| `simbolo_texto(e)` | `texto` |
| `simbolo_latex(e)` | `texto` |
| `simbolo_integrar(e, x, a, b, n = nulo)` | `numero` |

## `simdjson`

| Función | Devuelve |
|---|---|
| `simdjson_at(d, puntero)` | `texto` |
| `simdjson_exists(d, puntero)` | `booleano` |
| `simdjson_count(d, puntero)` | `numero` |
| `simdjson_minify(texto)` | `texto` |
| `simdjson_to_ndjson(valores)` | `texto` |

## `sin_copia`

| Función | Devuelve |
|---|---|
| `sin_copia_codificar(&mut esquema, valor, tipo_raiz = nulo)` | `texto` |
| `sin_copia_identificador(bytes_)` | `texto` |
| `sin_copia_tiene(obj, nombre)` | `booleano` |

## `sintaxis`

| Función | Devuelve |
|---|---|
| `sintaxis_sexp(arbol_o_nodo)` | `texto` |
| `sintaxis_texto(arbol, nodo)` | `texto` |

## `sistema`

| Función | Devuelve |
|---|---|
| `sistema_pid()` | `numero` |
| `sistema_resumen()` | `texto` |

## `skeleton2d`

| Función | Devuelve |
|---|---|
| `skel_duration(e, nombre)` | `numero` |

## `sobre`

| Función | Devuelve |
|---|---|
| `sobre_publica_de(secreta)` | `texto` |
| `sobre_cifrar(datos, destinatarios)` | `texto` |
| `sobre_cifrar_clave(datos, contrasena, vueltas = nulo)` | `texto` |
| `sobre_descifrar(sobre, secreta)` | `texto` |
| `sobre_descifrar_clave(sobre, contrasena)` | `texto` |
| `sobre_armar(sobre)` | `texto` |
| `sobre_desarmar(texto)` | `texto` |

## `solido`

| Función | Devuelve |
|---|---|
| `solido_cuerpo(&mut m, opciones = nulo)` | `numero` |
| `solido_dormido(m, id)` | `booleano` |
| `solido_distancia(&mut m, a, b, punto_a, punto_b, opciones = nulo)` | `numero` |
| `solido_bisagra(&mut m, a, b, punto, eje, opciones = nulo)` | `numero` |
| `solido_fija(&mut m, a, b)` | `numero` |
| `solido_angulo(m, r)` | `numero` |

## `sombreador`

| Función | Devuelve |
|---|---|
| `sombreador_traducir(fuente, destino, opciones = nulo)` | `texto` |

## `sonda`

| Función | Devuelve |
|---|---|
| `sonda_mac_texto(b)` | `texto` |
| `sonda_mac_bytes(t)` | `texto` |
| `sonda_ipv4_texto(b)` | `texto` |
| `sonda_ipv4_bytes(t)` | `texto` |
| `sonda_ipv6_texto(b)` | `texto` |
| `sonda_ipv6_bytes(t)` | `texto` |
| `sonda_suma_verificacion(b)` | `numero` |
| `sonda_a_bytes(&mut paquetes, opciones = nulo)` | `texto` |
| `sonda_coincide(d, f)` | `booleano` |
| `sonda_paquete(capas)` | `texto` |

## `sqlfiles`

| Función | Devuelve |
|---|---|
| `sql_scalar(c, sql, params = nulo)` | `numero` |

## `sqlite`

| Función | Devuelve |
|---|---|
| `db_abrir(ruta)` | `numero` |
| `db_ejecutar(db, sql)` | `numero` |
| `db_cambios(db)` | `numero` |
| `db_ultimo_id(db)` | `numero` |

## `ssa_ir`

| Función | Devuelve |
|---|---|
| `ir_print(m)` | `texto` |
| `ir_interpret(&mut m, nombre, &mut args)` | `numero` |

## `stats`

| Función | Devuelve |
|---|---|
| `stats_normal_ppf(p, media = nulo, desv = nulo)` | `numero` |

## `subida`

| Función | Devuelve |
|---|---|
| `subida_frontera(tipo_contenido)` | `texto` |
| `subida_nombre_seguro(nombre)` | `texto` |

## `suricata`

| Función | Devuelve |
|---|---|
| `pcap_write(paquetes, enlace = nulo)` | `texto` |

## `symbolic`

| Función | Devuelve |
|---|---|
| `symbolic_str(e)` | `texto` |

## `sysinfo`

| Función | Devuelve |
|---|---|
| `system_pid()` | `numero` |

## `tabla`

| Función | Devuelve |
|---|---|
| `tabla_csv(t, separador = nulo, seguro = nulo)` | `texto` |
| `tabla_largo(t)` | `numero` |
| `tabla_texto(t, limite = nulo)` | `texto` |

## `tailwind`

| Función | Devuelve |
|---|---|
| `tailwind_css(entrada, &mut opciones = nulo)` | `texto` |
| `tw_merge(partes)` | `texto` |

## `tauri`

| Función | Devuelve |
|---|---|
| `tauri_url(app)` | `texto` |
| `tauri_serve(&mut app, puerto)` | `numero` |

## `telefono`

| Función | Devuelve |
|---|---|
| `telefono_valido(texto, pais = nulo)` | `booleano` |
| `telefono_formatear(t, nacional = nulo)` | `texto` |
| `telefono_enlace(t, tipo_e = nulo)` | `texto` |

## `template`

| Función | Devuelve |
|---|---|
| `template_render(texto, datos = nulo)` | `texto` |

## `terminal`

| Función | Devuelve |
|---|---|
| `terminal_parrafo(&mut b, area, contenido, opciones = nulo)` | `numero` |
| `terminal_ansi(b)` | `texto` |
| `terminal_diferencia(anterior, actual)` | `texto` |

## `territorio`

| Función | Devuelve |
|---|---|
| `territorio_area(g)` | `numero` |
| `territorio_contiene(g, p)` | `booleano` |
| `territorio_a_wkt(g)` | `texto` |
| `territorio_a_wkb(g, big_endian = nulo)` | `texto` |
| `territorio_a_geojson(capa)` | `texto` |
| `territorio_escribir_shp(capa, ruta)` | `texto` |

## `tesseract`

| Función | Devuelve |
|---|---|
| `tess_image_to_string(img, modelo = nulo)` | `texto` |

## `testcontainers`

| Función | Devuelve |
|---|---|
| `tc_logs(e)` | `texto` |
| `tc_with(&mut dc, fn)` | `texto` |

## `texcompress`

| Función | Devuelve |
|---|---|
| `texture_compress(img, formato)` | `texto` |
| `texture_psnr(a, b, con_alfa)` | `numero` |
| `texture_dds(img, formato, mips)` | `texto` |

## `textura`

| Función | Devuelve |
|---|---|
| `textura_comprimir(img, formato)` | `texto` |
| `textura_psnr(a, b, con_alfa)` | `numero` |
| `textura_dds(img, formato, mips)` | `texto` |
| `textura_ktx(img, formato, mips)` | `texto` |

## `tinta`

| Función | Devuelve |
|---|---|
| `tinta_activa()` | `booleano` |
| `tinta_negrita(t)` | `texto` |
| `tinta_rojo(t)` | `texto` |
| `tinta_verde(t)` | `texto` |
| `tinta_azul(t)` | `texto` |
| `tinta_cian(t)` | `texto` |
| `tinta_rgb(r, g, b, t)` | `texto` |
| `tinta_hex(color, t)` | `texto` |
| `tinta_quitar(t)` | `texto` |
| `tinta_largo(t)` | `numero` |

## `tokenizers`

| Función | Devuelve |
|---|---|
| `tokenizer_decode(t, ids, saltar_especiales = nulo)` | `texto` |

## `totp`

| Función | Devuelve |
|---|---|
| `totp_base32(bytes)` | `texto` |
| `totp_code(secreto, ms = nulo, paso_s = nulo, digitos = nulo)` | `texto` |
| `totp_verify(secreto, codigo, ventana = nulo, ms = nulo, paso_s = nulo)` | `booleano` |

## `transporte`

| Función | Devuelve |
|---|---|
| `transporte_decodificar(t)` | `texto` |
| `transporte_codificar(t, dejar_barras = nulo)` | `texto` |
| `transporte_borrar(url, opciones = nulo)` | `booleano` |

## `traza`

| Función | Devuelve |
|---|---|
| `traza_continuar(&mut t, cabeceras)` | `booleano` |
| `traza_otlp(t)` | `texto` |

## `trazo`

| Función | Devuelve |
|---|---|
| `trazo_tamano(e)` | `numero` |

## `treesitter`

| Función | Devuelve |
|---|---|
| `ts_sexp(arbol_o_nodo)` | `texto` |
| `ts_node_text(arbol, nodo)` | `texto` |

## `trpc`

| Función | Devuelve |
|---|---|
| `trpc_typescript(enrutador, nombre = nulo)` | `texto` |

## `tunel`

| Función | Devuelve |
|---|---|
| `tunel_blake2s(datos, n, clave = nulo)` | `texto` |
| `tunel_xchacha_cifrar(k, n24, texto, ad)` | `texto` |
| `tunel_xchacha_descifrar(k, n24, cifrado, ad)` | `texto` |
| `tunel_iniciar(&mut t)` | `texto` |
| `tunel_keepalive(&mut t, forzar)` | `texto?` |
| `tunel_paquete_udp(origen, destino, puerto_o, puerto_d, datos)` | `texto` |

## `typeset`

| Función | Devuelve |
|---|---|
| `typeset_pdf(&mut c)` | `texto` |

## `unicode`

| Función | Devuelve |
|---|---|
| `unicode_texto(puntos)` | `texto` |
| `unicode_largo(t)` | `numero` |
| `unicode_nfd(t)` | `texto` |
| `unicode_nfc(t)` | `texto` |
| `unicode_es_nfc(t)` | `booleano` |
| `unicode_minusculas(t)` | `texto` |
| `unicode_mayusculas(t)` | `texto` |
| `unicode_titulo(t)` | `texto` |
| `unicode_plegar(t)` | `texto` |
| `unicode_iguales_sin_caso(a, b)` | `booleano` |
| `unicode_sin_acentos(t)` | `texto` |
| `unicode_slug(t, sep = nulo)` | `texto` |
| `unicode_ancho(t)` | `numero` |
| `unicode_cortar(t, ancho, sufijo = nulo)` | `texto` |
| `unicode_invertir(t)` | `texto` |
| `unicode_rellenar(t, ancho, alinear)` | `texto` |
| `unicode_comparar(a, b, opciones = nulo)` | `numero` |

## `unicode_en`

| Función | Devuelve |
|---|---|
| `unicode_upper(t)` | `texto` |
| `unicode_strip_accents(t)` | `texto` |
| `unicode_width(t)` | `numero` |

## `unicorn`

| Función | Devuelve |
|---|---|
| `uc_reg_read(e, nombre)` | `numero` |
| `uc_reg_read_hex(e, nombre)` | `texto` |

## `usb`

| Función | Devuelve |
|---|---|
| `usb_nombre_clase(c)` | `texto` |
| `usb_hex4(v)` | `texto` |
| `usb_texto_descriptor(d)` | `texto` |
| `usb_paquete_setup(tipo_req, peticion, valor, indice, largo)` | `texto` |
| `usb_tipo_peticion(direccion, tipo_r, destino)` | `numero` |

## `vad`

| Función | Devuelve |
|---|---|
| `vad_valid_frame(frecuencia, n)` | `booleano` |
| `vad_is_speech(&mut v, cuadro, frecuencia)` | `booleano` |

## `vecindad`

| Función | Devuelve |
|---|---|
| `vecindad_quitar(&mut v, id)` | `booleano` |
| `vecindad_tamano(v)` | `numero` |
| `vecindad_coseno(a, b)` | `numero` |

## `vecinos`

| Función | Devuelve |
|---|---|
| `vecinos_txt(datos)` | `texto` |
| `vecinos_codificar(m)` | `texto` |
| `vecinos_anuncio(servicio, ttl_cero = nulo)` | `texto` |
| `vecinos_responder(servicios, paquete)` | `texto?` |
| `vecinos_pregunta(nombre, tipo_r = nulo, id = nulo)` | `texto` |

## `vector`

| Función | Devuelve |
|---|---|
| `vector_camino_d(c)` | `texto` |
| `vector_terminar(&mut c)` | `texto` |

## `vectorgfx`

| Función | Devuelve |
|---|---|
| `vgfx_finish(&mut c)` | `texto` |

## `vela`

| Función | Devuelve |
|---|---|
| `vela_texto(modelo, nombres = nulo)` | `texto` |

## `vello`

| Función | Devuelve |
|---|---|
| `vello_scene_len(e)` | `numero` |

## `veloz`

| Función | Devuelve |
|---|---|
| `veloz_varint(v)` | `texto` |
| `veloz_proteger(k, cabecera, pn, pn_pos, pn_largo, carga)` | `texto` |
| `veloz_flujo_abrir(&mut q, bidireccional)` | `numero` |
| `veloz_conectado(q)` | `booleano` |
| `veloz_qpack_codificar(cabeceras)` | `texto` |
| `veloz_huffman_decodificar(d)` | `texto` |
| `veloz_h3_solicitar(&mut q, metodo, autoridad, ruta, cabeceras = nulo, cuerpo = nulo)` | `numero` |
| `veloz_h3_atender(&mut q, manejador)` | `numero` |

## `vigia`

| Función | Devuelve |
|---|---|
| `vigia_coincide(patron, nombre)` | `booleano` |

## `vips`

| Función | Devuelve |
|---|---|
| `vips_save_buffer(img, formato = nulo, &mut opciones = nulo)` | `texto` |

## `vitrina`

| Función | Devuelve |
|---|---|
| `vitrina_ancho(t)` | `numero` |
| `vitrina_tabla(encabezados, filas, opciones = nulo)` | `texto` |
| `vitrina_panel(texto, titulo = nulo, borde = nulo)` | `texto` |
| `vitrina_arbol(raiz)` | `texto` |

## `vorbis`

| Función | Devuelve |
|---|---|
| `vorbis_is_vorbis(datos)` | `booleano` |

## `voz_activa`

| Función | Devuelve |
|---|---|
| `voz_cuadro_valido(frecuencia, n)` | `booleano` |
| `voz_hay(&mut v, cuadro, frecuencia)` | `booleano` |

## `wasm`

| Función | Devuelve |
|---|---|
| `wasm_call(&mut inst, nombre, args = nulo)` | `numero` |

## `web`

| Función | Devuelve |
|---|---|
| `web_escuchar(puerto: numero)` | `numero` |
| `web_escuchar_en(host: texto, puerto: numero)` | `numero` |
| `web_compartir(srv: numero)` | `numero` |
| `web_solicitud(srv: numero)` | `mapa` |
| `web_responder(req: mapa, estado: numero, cuerpo: texto, tipo: texto = "text/plain; charset=utf-8")` | `nulo` |
| `web_responder_con(req: mapa, estado: numero, cuerpo: texto, tipo: texto, cabeceras: mapa)` | `nulo` |
| `web_responder_json(req: mapa, estado: numero, datos: cualquiera)` | `nulo` |
| `web_ok(req: mapa, cuerpo: texto)` | `nulo` |
| `web_ok_json(req: mapa, datos: cualquiera)` | `nulo` |
| `web_no_encontrado(req: mapa)` | `nulo` |
| `web_error(req: mapa, msg: texto)` | `nulo` |
| `web_cerrar(srv: numero)` | `nulo` |
| `web_parsear_query(qs: texto)` | `mapa` |
| `web_iniciar(puerto: numero, rutas: mapa)` | `nulo` |

## `webrtc`

| Función | Devuelve |
|---|---|
| `webrtc_stun_build(tipo_m, txid, atributos, clave = nulo)` | `texto` |
| `webrtc_is_stun(p)` | `booleano` |
| `webrtc_fingerprint(der)` | `texto` |
| `webrtc_create_offer(&mut p)` | `texto` |
| `webrtc_create_answer(&mut p, oferta)` | `texto` |
| `webrtc_is_connected(p)` | `booleano` |
| `webrtc_create_data_channel(&mut p, etiqueta, &mut opciones = nulo)` | `numero` |
| `webrtc_rtp_build(c)` | `texto` |

## `windows`

| Función | Devuelve |
|---|---|
| `windows_to_utf16(t)` | `texto` |
| `windows_from_utf16(b)` | `texto` |
| `windows_guid_to_string(b)` | `texto` |
| `windows_guid_from_string(t)` | `texto` |
| `windows_hresult_from_win32(e)` | `numero` |

## `wireguard`

| Función | Devuelve |
|---|---|
| `wg_udp_packet(origen, destino, puerto_o, puerto_d, datos)` | `texto` |

## `workflow`

| Función | Devuelve |
|---|---|
| `workflow_activity(&mut ctx, nombre, fn, args = nulo, &mut opciones = nulo)` | `texto` |
| `workflow_wait_signal(&mut ctx, nombre, tiempo_ms_max = nulo)` | `texto` |

## `xlsx`

| Función | Devuelve |
|---|---|
| `xlsx_bytes(libro)` | `texto` |

## `xml`

| Función | Devuelve |
|---|---|
| `xml_escapar(t)` | `texto` |
| `xml_texto(nodo, sangria = nulo)` | `texto` |
| `xml_text(nodo)` | `texto` |

## `yara`

| Función | Devuelve |
|---|---|
| `yara_validate(texto)` | `texto` |

## `zeroconf`

| Función | Devuelve |
|---|---|
| `zeroconf_announce(servicio, ttl_cero = nulo)` | `texto` |
