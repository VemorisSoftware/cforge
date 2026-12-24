# The `web` server in production

What the server does on its own, what it does not, and how to put it on the
internet. Español: [servidor-web.md](servidor-web.md).

## Recommendation

**For a service exposed to the internet, put a reverse proxy (nginx or
Caddy) in front and use `web_compartir` to serve with several threads.**

The `web` server handles **one request at a time per server**: while it
reads or answers one, the others wait. Its deadlines and limits keep a
client from holding it forever, but a single slow client still takes the
turn until its deadline expires. On your own network or machine that does
not matter; on the internet it does.

| What you need on the internet | Who provides it |
|---|---|
| Serving several requests at once | `web_compartir`: one server per thread on the same port |
| TLS (https), HTTP/2, certificates | the reverse proxy |
| Coping with slow clients and many open connections | the reverse proxy: it receives the whole request and only then passes it on |
| Per-IP rate limits, block lists | the reverse proxy |
| Compression and static files | the reverse proxy |

## Several threads: `web_compartir`

```cfv
importar "web"

funcion atender(srv) {
    mientras (verdadero) {
        sea req = web_solicitud(srv)
        web_responder(req, 200, "hola", "text/plain")
    }
}

funcion lanzar(id) { retornar hilo(funcion() { atender(id) }) }

sea srv = web_escuchar(8080)            // 127.0.0.1 only: the proxy goes in front
sea hilos = []
para i en rango(0, 4) {
    sea otro = web_compartir(srv)       // created before starting the threads
    hilos.agregar(lanzar(otro))
}
atender(srv)
```

## A reverse proxy in front

The program listens only on `127.0.0.1` (what `web_escuchar` does) and the
proxy is the only thing facing the internet.

Caddy (gets and renews the certificate by itself):

```
example.com {
    reverse_proxy 127.0.0.1:8080
}
```

nginx:

```nginx
server {
    listen 443 ssl;
    server_name example.com;
    # ssl_certificate and ssl_certificate_key: your domain's
    client_max_body_size 16m;
    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Behind a proxy, the IP the program sees is the proxy's: the client's comes
in `X-Forwarded-For`. Trust that header only if the program cannot be
reached without going through the proxy.

## What the server does on its own

| Protection | Default | Changed with |
|---|---|---|
| Listens on this machine only | `127.0.0.1` | `web_escuchar_en("0.0.0.0", port)` |
| Header size | 8,192 bytes (431 beyond) | `servidor_http_limites` |
| Body size | 16 MiB (413 beyond) | `servidor_http_limites` |
| Wait per read | 10 s | `servidor_http_limites` |
| Deadline for the headers | 5 s (408) | `servidor_http_limites` |
| Deadline for the whole request (since 6.28.3) | 30 s plus the body at 64 KiB/s (408) | `servidor_http_limites` |

`servidor_http_limites(srv, headers, body, ms_read, ms_headers, ms_total,
bytes_per_second)`: `nulo` leaves a value as it is.

It does not do: TLS, HTTP/2, compression or per-IP rate limits.
