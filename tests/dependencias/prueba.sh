#!/bin/sh
# tests/dependencias/prueba.sh CFORGE — cforge desactualizados / outdated,
# sin-usar / unused, licencias / licenses y cache, con repositorios git
# locales (CFORGE_GIT_BASE=file://...), sin red.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-deps.XXXXXX)
trap 'rm -rf "$T"' EXIT
nativa() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }
git_c() { git -c user.name=cforge -c user.email=ci@c-forge.org -c init.defaultBranch=main "$@"; }
fallas=0
bien() { echo "  ✓ dependencias: $1"; }
mal() { echo "  ✗ dependencias: $1"; fallas=$((fallas + 1)); }
# correr SEGUNDOS ARGS…: deja la salida en $s y el código en $c.
correr() { t=$1; shift; limite "$t" "$C" "$@" > "$T/salida.txt" 2>&1; c=$?; s=$(tr -d '\r' < "$T/salida.txt"); }

mkdir -p "$T/repos/v/textos" "$T/repos/v/gpl" "$T/repos/v/nada"
(cd "$T/repos/v/textos" && printf 'funcion gritar(s) { retornar texto_mayusculas(s) }\n' > textos.cfv \
  && printf 'MIT License\n\nPermission is hereby granted, free of charge, to any person\n' > LICENSE \
  && git_c init -q && git_c add -A && git_c commit -qm 1 && git_c tag v1.0.0 \
  && echo '// 1.1' >> textos.cfv && git_c commit -qam 2 && git_c tag v1.1.0 \
  && echo '// 2' >> textos.cfv && git_c commit -qam 3 && git_c tag v2.0.0)
(cd "$T/repos/v/gpl" && printf 'funcion g() { retornar 1 }\n' > gpl.cfv \
  && printf '                    GNU GENERAL PUBLIC LICENSE\n                       Version 3, 29 June 2007\n' > COPYING \
  && git_c init -q && git_c add -A && git_c commit -qm 1 && git_c tag v0.1.0)
(cd "$T/repos/v/nada" && printf 'funcion n() { retornar 0 }\n' > nada.cfv \
  && printf '[paquete]\nnombre = "nada"\nlicencia = "Apache-2.0"\n' > cforge.toml \
  && git_c init -q && git_c add -A && git_c commit -qm 1 && git_c tag v3.0.0)
export CFORGE_GIT_BASE="file:///$(nativa "$T/repos" | sed 's#^/##')/"
export CFORGE_HOME="$(nativa "$T/home")"
export CFORGE_STDLIB="$(nativa "$R/stdlib")"
mkdir -p "$T/app" && cd "$T/app"
printf '[paquete]\nnombre = "app"\nprincipal = "principal.cfv"\n\n[dependencias]\ntextos = "v/textos@^1.0.0"\ngpl = "v/gpl@v0.1.0"\nnada = "v/nada@v3.0.0"\n' > cforge.toml
printf 'importar "textos"\nimportar "gpl"\nmostrar(gritar("hola"))\n' > principal.cfv
limite 120 "$C" install > /dev/null 2>&1 || mal "cforge install"

correr 120 desactualizados
[ $c = 0 ] && echo "$s" | grep -Eq "textos +v1\.1\.0 +v1\.1\.0 +v2\.0\.0 +←" && echo "$s" | grep -Eq "gpl +v0\.1\.0 +- +v0\.1\.0$" \
  && echo "$s" | grep -q "1 con una versión más nueva" && bien "desactualizados: en uso, compatible con el rango y última" || mal "desactualizados ($c): $s"
correr 120 outdated; echo "$s" | grep -q "^  package  in use  compatible  latest" && bien "outdated en inglés" || mal "outdated: $s"

correr 60 sin-usar
[ $c = 1 ] && echo "$s" | grep -q "no se usa: nada" && ! echo "$s" | grep -q "no se usa: textos" && bien "sin-usar: encuentra la que nadie importa (código 1)" || mal "sin-usar ($c): $s"

correr 60 licencias
[ $c = 0 ] && echo "$s" | grep -Eq "textos +MIT" && echo "$s" | grep -Eq "gpl +GPL-3.0" && echo "$s" | grep -Eq "nada +Apache-2.0" \
  && bien "licencias: por LICENSE, COPYING y cforge.toml" || mal "licencias ($c): $s"
correr 60 licenses --allowed "MIT, Apache-2.0"
[ $c = 1 ] && echo "$s" | grep -Eq "gpl +GPL-3.0 +✗ not allowed" && bien "licenses --allowed: falla con una no permitida" || mal "licenses --allowed ($c): $s"
printf '\n[licencias]\npermitidas = "MIT, Apache-2.0, GPL-3.0"\n' >> cforge.toml
correr 60 licencias
[ $c = 0 ] && bien "licencias: la lista de cforge.toml" || mal "licencias con [licencias] ($c): $s"

correr 60 unused --remove
[ $c = 0 ] && ! grep -q '^nada' cforge.toml && grep -q '^textos' cforge.toml && bien "unused --remove: quita solo la que sobra" || mal "unused --remove ($c): $s"
correr 60 sin-usar
[ $c = 0 ] && echo "$s" | grep -q "todas las dependencias se usan" && bien "sin-usar: nada que quitar (código 0)" || mal "sin-usar después ($c): $s"

correr 60 cache
[ $c = 0 ] && echo "$s" | grep -Eq "paquetes de git \(versiones\) +3" && bien "cache: lo que comparten los proyectos" || mal "cache ($c): $s"
correr 60 cache clean packages
[ $c = 0 ] && [ ! -e "$CFORGE_HOME/paquetes" ] && [ -e "$CFORGE_HOME/indices" ] && bien "cache clean packages: solo los paquetes" || mal "cache clean ($c): $s"
correr 120 principal.cfv; [ $c = 0 ] && [ "$(echo "$s" | tail -1)" = "HOLA" ] && echo "$s" | grep -q "v/textos" && bien "después de limpiar, se vuelven a bajar" || mal "volver a bajar: $s"

[ $fallas = 0 ]
