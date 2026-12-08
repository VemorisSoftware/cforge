#!/bin/sh
# site/revisar_publicado.sh VERSIÓN — revisa que c-forge.org (lo que ve un
# visitante, sin parámetros) muestre la versión en inicio, instalar y
# novedades, en español y en inglés. Espera hasta 20 minutos (el build de
# Cloudflare Pages tarda) y cada 5 minutos purga la caché de Cloudflare si
# hay CF_TOKEN y CF_ZONA. Sale con 1 si no la muestra.
VERSION=$1
CF_TOKEN=${CF_TOKEN:-}
CF_ZONA=${CF_ZONA:-}
GITHUB_RUN_ID=${GITHUB_RUN_ID:-$$}
# [ruta, texto que tiene que aparecer]: botón Instalar, ejemplo de
# instalación (.deb) y la versión en novedades.
revisar() {
  ok=0
  for par in "/|Instalar v$VERSION" "/|cforge_${VERSION}_amd64.deb" "/instalar|cforge_${VERSION}_amd64.deb" \
             "/novedades|id=\"v$VERSION\"" "/en/|Install v$VERSION" "/en/install|cforge_${VERSION}_amd64.deb" \
             "/en/changelog|id=\"v$VERSION\""; do
    ruta=${par%%|*}; buscado=${par#*|}
    p=$(curl -fsSL --compressed -H 'Cache-Control: no-cache' "https://c-forge.org$ruta" 2>/dev/null) || { echo "  $ruta: sin respuesta"; continue; }
    if printf '%s' "$p" | grep -qF "$buscado"; then ok=$((ok + 1)); else
      vista=$(printf '%s' "$p" | grep -o 'v6\.[0-9]*\.[0-9]*' | sort | uniq -c | sort -rn | head -3 | tr '\n' ' ')
      echo "  $ruta: falta «$buscado» (muestra: $vista)"
    fi
  done
  [ "$ok" = 7 ]
}
purgar() {
  if [ -n "$CF_TOKEN" ] && [ -n "$CF_ZONA" ]; then
    curl -fsS -X POST "https://api.cloudflare.com/client/v4/zones/$CF_ZONA/purge_cache" \
      -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" \
      --data '{"purge_everything":true}' | grep -q '"success":true' && echo "  caché de Cloudflare purgada"
  else
    echo "::warning::sin CLOUDFLARE_API_TOKEN / CLOUDFLARE_ZONE_ID: no se puede purgar la caché"
  fi
}
for i in $(seq 1 40); do
  echo "── intento $i ($(date -u +%H:%M:%S)) ──"
  if revisar; then echo "✓ c-forge.org muestra v$VERSION en inicio, instalar y novedades (es y en)"; exit 0; fi
  if curl -fsSL "https://c-forge.org/?v=$GITHUB_RUN_ID-$i" 2>/dev/null | grep -qF "Instalar v$VERSION"; then echo "  el despliegue ya llegó: lo viejo es caché"; fi
  [ $((i % 10)) = 0 ] && purgar
  sleep 30
done
echo "::error::c-forge.org no muestra v$VERSION después de 20 minutos"
exit 1
