#!/bin/sh
# site/revisar_publicado.sh VERSIÓN — revisa que c-forge.org (lo que ve un
# visitante, sin parámetros) muestre la versión en inicio, instalar y
# novedades (español e inglés), en el pie de cada página y en llms.txt,
# llms-full.txt, version.json, sitemap.xml, robots.txt y los datos
# estructurados (versión y fecha en el JSON-LD). Espera a que el despliegue llegue
# (hasta 20 minutos), purga la caché de Cloudflare (CF_TOKEN y CF_ZONA) y
# revisa. Sale con 1 si no la muestra.
VERSION=$1
CF_TOKEN=${CF_TOKEN:-}
CF_ZONA=${CF_ZONA:-}
GITHUB_RUN_ID=${GITHUB_RUN_ID:-$$}
AGENTE="Mozilla/5.0 (revisar_publicado.sh; c-forge.org)"
# [ruta, texto que tiene que aparecer]: botón Instalar, ejemplo de
# instalación (.deb), la versión en novedades, la línea «C-Forge vX ·
# actualizado el …» del pie y los archivos para máquinas (llms.txt,
# llms-full.txt, version.json, sitemap.xml, robots.txt), con su caché.
FECHA=""
pares() {
  printf '%s\n' "/|Instalar v$VERSION" "/|cforge_${VERSION}_amd64.deb" "/instalar|cforge_${VERSION}_amd64.deb" \
    "/novedades|id=\"v$VERSION\"" "/en/|Install v$VERSION" "/en/install|cforge_${VERSION}_amd64.deb" \
    "/en/changelog|id=\"v$VERSION\"" "/version.json|\"version\": \"$VERSION\"" \
    "/llms.txt|Versión actual: $VERSION · Actualizado: $FECHA" "/llms-full.txt|Versión actual: $VERSION · Actualizado: $FECHA" \
    "/robots.txt|Sitemap: https://c-forge.org/sitemap.xml" \
    "/|\"softwareVersion\":\"$VERSION\"" "/en/|\"softwareVersion\":\"$VERSION\"" "/instalar|\"softwareVersion\":\"$VERSION\"" \
    "/|https://c-forge.org/assets/og/c-forge-org-es.png"
  if [ -n "$FECHA" ]; then
    corta=$(echo "$FECHA" | awk -F- '{print $3"-"$2"-"$1}')
    printf '%s\n' "/sitemap.xml|<lastmod>$FECHA</lastmod>" "/|C-Forge v$VERSION · actualizado el $corta" \
      "/aprende|C-Forge v$VERSION · actualizado el $corta" "/en/|C-Forge v$VERSION · updated on $corta" \
      "/|\"dateModified\":\"${FECHA}T00:00:00-03:00\"" "/vs-rust|\"dateModified\":\"${FECHA}T00:00:00-03:00\""
  fi
}
# Encabezados que tienen que venir: [ruta, encabezado (minúsculas)].
encabezados() {
  printf '%s\n' "/version.json|cache-control: no-cache" "/version.json|access-control-allow-origin: *" \
    "/llms.txt|cache-control: no-cache" "/sitemap.xml|cache-control: no-cache"
}
revisar() {
  ok=0; total=0
  FECHA=$(curl -sSL -A "$AGENTE" -H 'Cache-Control: no-cache' "https://c-forge.org/version.json" 2>/dev/null | sed -n 's/.*"date": *"\([0-9-]*\)".*/\1/p' | head -1)
  [ -n "$FECHA" ] || echo "  /version.json: sin fecha"
  while IFS= read -r par; do
    total=$((total + 1))
    ruta=${par%%|*}; buscado=${par#*|}
    codigo=$(curl -sSL --compressed -A "$AGENTE" -H 'Cache-Control: no-cache' -D /tmp/rp.h -o /tmp/rp.html -w '%{http_code}' "https://c-forge.org$ruta" 2>/tmp/rp.err) || codigo="error: $(head -c 120 /tmp/rp.err)"
    if [ "$codigo" != 200 ]; then
      echo "  $ruta: HTTP $codigo $(grep -i -E '^(server|cf-mitigated|cf-cache-status):' /tmp/rp.h 2>/dev/null | tr -d '\r' | tr '\n' ' ')"
      continue
    fi
    if grep -qF "$buscado" /tmp/rp.html; then ok=$((ok + 1)); else
      vista=$(grep -o 'v\{0,1\}6\.[0-9]*\.[0-9]*' /tmp/rp.html | sort | uniq -c | sort -rn | head -3 | tr '\n' ' ')
      echo "  $ruta: falta «$buscado» (muestra: $vista)"
    fi
  done <<EOF2
$(pares)
EOF2
  while IFS= read -r par; do
    total=$((total + 1))
    ruta=${par%%|*}; buscado=${par#*|}
    curl -sSL -A "$AGENTE" -D /tmp/rp.h -o /dev/null "https://c-forge.org$ruta" 2>/dev/null
    if tr -d '\r' < /tmp/rp.h | tr 'A-Z' 'a-z' | grep -qF "$buscado"; then ok=$((ok + 1)); else
      echo "  $ruta: falta el encabezado «$buscado»"
    fi
  done <<EOF2
$(encabezados)
EOF2
  echo "  $ok/$total revisiones"
  [ "$ok" = "$total" ] && [ -n "$FECHA" ]
}
# Purga toda la caché de la zona y muestra la respuesta real de la API.
purgar() {
  if [ -z "$CF_TOKEN" ] || [ -z "$CF_ZONA" ]; then
    echo "::warning::sin CLOUDFLARE_API_TOKEN / CLOUDFLARE_ZONE_ID: no se puede purgar la caché"
    return 0
  fi
  echo "  purgando la caché de Cloudflare ($(date -u +%H:%M:%S))"
  r=$(curl -sS -X POST "https://api.cloudflare.com/client/v4/zones/$CF_ZONA/purge_cache" \
    -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" \
    --data '{"purge_everything":true}' -w ' HTTP %{http_code}')
  # la respuesta trae el id de la zona: se muestra sin él
  echo "  respuesta: $(printf '%s' "$r" | sed "s/$CF_ZONA/<zona>/g")"
  printf '%s' "$r" | grep -q '"success": *true' || { echo "::error::Cloudflare no purgó la caché"; exit 1; }
  echo "  ✓ caché de Cloudflare purgada"
}

# 1. Esperar a que el despliegue llegue al origen (una URL nueva no está en caché).
# 2. Purgar la caché. 3. Revisar lo que ve un visitante (URLs sin parámetros).
llego=0
for i in $(seq 1 40); do
  if curl -fsSL -A "$AGENTE" "https://c-forge.org/?v=$GITHUB_RUN_ID-$i" 2>/dev/null | grep -qF "Instalar v$VERSION"; then
    echo "✓ el despliegue con v$VERSION llegó a Cloudflare ($(date -u +%H:%M:%S))"; llego=1; break
  fi
  echo "  esperando el despliegue ($i)"
  sleep 30
done
[ "$llego" = 1 ] || { echo "::error::el despliegue con v$VERSION no llegó en 20 minutos"; exit 1; }
purgar
for i in $(seq 1 10); do
  echo "── revisión $i ($(date -u +%H:%M:%S)) ──"
  if revisar; then echo "✓ c-forge.org muestra v$VERSION en inicio, instalar, novedades, el pie (es y en), llms.txt, llms-full.txt, version.json, sitemap.xml y robots.txt"; exit 0; fi
  sleep 30
done
echo "::error::c-forge.org no muestra v$VERSION 5 minutos después de purgar la caché"
exit 1
