# El servidor `web` en producción

Qué hace el servidor por su cuenta, qué no, y cómo ponerlo en internet.
English: [web-server.en.md](web-server.en.md).

## Recomendación

**Para un servicio expuesto a internet, pon un proxy inverso (nginx o
Caddy) delante y usa `web_compartir` para atender con varios hilos.**

El servidor de `web` atiende **una solicitud a la vez por servidor**:
mientras lee o responde una, las demás esperan. Sus plazos y límites evitan
que un cliente lo deje tomado para siempre, pero un solo cliente lento igual
ocupa el turno hasta que vence su plazo. En una red propia o en tu equipo
eso no importa; en internet, sí.

| Qué necesitas en internet | Quién lo da |
|---|---|
| Atender varias solicitudes a la vez | `web_compartir`: un servidor por hilo sobre el mismo puerto |
| TLS (https), HTTP/2, certificados | el proxy inverso |
| Aguantar clientes lentos y muchas conexiones abiertas | el proxy inverso: recibe la solicitud completa y recién entonces la pasa |
| Límite de solicitudes por IP, listas de bloqueo | el proxy inverso |
| Compresión y archivos estáticos | el proxy inverso |

## Varios hilos: `web_compartir`

```cfv
importar "web"

funcion atender(srv) {
    mientras (verdadero) {
        sea req = web_solicitud(srv)
        web_responder(req, 200, "hola", "text/plain")
    }
}

funcion lanzar(id) { retornar hilo(funcion() { atender(id) }) }

sea srv = web_escuchar(8080)            // solo 127.0.0.1: el proxy va delante
sea hilos = []
para i en rango(0, 4) {
    sea otro = web_compartir(srv)       // se crean antes de lanzar los hilos
    hilos.agregar(lanzar(otro))
}
atender(srv)
```

## Proxy inverso delante

El programa escucha solo en `127.0.0.1` (lo que hace `web_escuchar`) y el
proxy es lo único que mira a internet.

Caddy (pide y renueva el certificado solo):

```
ejemplo.cl {
    reverse_proxy 127.0.0.1:8080
}
```

nginx:

```nginx
server {
    listen 443 ssl;
    server_name ejemplo.cl;
    # ssl_certificate y ssl_certificate_key: los de tu dominio
    client_max_body_size 16m;
    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Detrás de un proxy, la IP que ve el programa es la del proxy: la del
cliente llega en `X-Forwarded-For`. Confía en esa cabecera solo si el
programa no es alcanzable sin pasar por el proxy.

## Lo que el servidor sí hace solo

| Protección | Por defecto | Se cambia con |
|---|---|---|
| Escucha solo en este equipo | `127.0.0.1` | `web_escuchar_en("0.0.0.0", puerto)` |
| Tamaño de las cabeceras | 8 192 bytes (431 si se pasa) | `servidor_http_limites` |
| Tamaño del cuerpo | 16 MiB (413 si se pasa) | `servidor_http_limites` |
| Espera por lectura | 10 s | `servidor_http_limites` |
| Plazo para las cabeceras | 5 s (408) | `servidor_http_limites` |
| Plazo para la solicitud completa (desde la 6.28.3) | 30 s más el cuerpo a 64 KiB/s (408) | `servidor_http_limites` |

`servidor_http_limites(srv, cabeceras, cuerpo, ms_lectura, ms_cabeceras,
ms_total, bytes_por_segundo)`: con `nulo` cada valor queda como está.

No hace: TLS, HTTP/2, compresión ni límite de solicitudes por IP.
