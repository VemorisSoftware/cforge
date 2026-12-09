#!/bin/sh
# Build de c-forge.org para Cloudflare Pages.
# Configuración en Pages: directorio raíz "site", comando "sh build.sh",
# directorio de salida "dist". Las páginas ya vienen generadas y verificadas
# por CI (generar.cfv + verificar.sh); aquí solo se arma la carpeta publicada.
set -eu
cd "$(dirname "$0")"
rm -rf dist
mkdir -p dist
cp -R ./*.html llms.txt llms-full.txt version.json sitemap.xml robots.txt en favicon.png _headers _redirects assets data dist/
# Los instaladores viven en la raíz del repo: una sola fuente de verdad.
cp ../install.sh ../install.ps1 dist/
# Íconos de los archivos .cfv (los instaladores los usan si el paquete no los trae).
mkdir -p dist/iconos
cp ../herramientas/iconos/cfv.ico ../herramientas/iconos/cfv.icns ../herramientas/iconos/cfv-*.png ../herramientas/iconos/cfv*.svg dist/iconos/
echo "c-forge.org listo en site/dist"
