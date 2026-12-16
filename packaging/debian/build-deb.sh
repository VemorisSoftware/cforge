#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# build-deb.sh VERSION ARQUITECTURA BINARIO — paquete .deb de C-Forge.
# El binario (cforge para Linux x64 o ARM64) lo compila C-Forge mismo
# (make build / compilación cruzada); no se necesita C++.
set -euo pipefail

VERSION="${1:?versión}"
ARCH="${2:?arquitectura (amd64 | arm64)}"
BINARIO="${3:?ruta del binario cforge}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
STAGE="$ROOT/dist/deb-root-$ARCH"
PACKAGE="$ROOT/dist/cforge_${VERSION}_${ARCH}.deb"

rm -rf "$STAGE"
mkdir -p "$STAGE/DEBIAN" "$STAGE/usr/lib/cforge/stdlib" "$STAGE/usr/bin"
install -m 0755 "$BINARIO" "$STAGE/usr/bin/cforge"
install -m 0644 "$ROOT"/stdlib/*.cfv "$STAGE/usr/lib/cforge/stdlib/"

# Licencia (Debian: /usr/share/doc/<paquete>/copyright en formato DEP-5) y
# los avisos que pide Apache 2.0 (NOTICE) y los de terceros.
DOC="$STAGE/usr/share/doc/cforge"
mkdir -p "$DOC"
install -m 0644 "$ROOT/NOTICE" "$ROOT/THIRD_PARTY_NOTICES.md" "$DOC/"
cat > "$DOC/copyright" <<'COPYRIGHT'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: C-Forge
Upstream-Contact: Vemoris Group S.A. <contacto@vemoris.cl>
Source: https://github.com/VemorisSoftware/cforge

Files: *
Copyright: 2025-2026 Vemoris Group S.A.
License: Apache-2.0 WITH Swift-exception
Comment: "C-Forge" and the CFv logo are trademarks of Vemoris Group S.A.
 See NOTICE and https://github.com/VemorisSoftware/cforge/blob/main/TRADEMARKS.md.
 Third-party components included in C-Forge are listed, with their own
 licenses, in /usr/share/doc/cforge/THIRD_PARTY_NOTICES.md.

License: Apache-2.0 WITH Swift-exception
 Licensed under the Apache License, Version 2.0 (the "License"); you may not
 use this file except in compliance with the License. You may obtain a copy
 of the License at
 .
     http://www.apache.org/licenses/LICENSE-2.0
 .
 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
 WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
 License for the specific language governing permissions and limitations
 under the License.
 .
 On Debian systems, the complete text of the Apache License, Version 2.0
 can be found in "/usr/share/common-licenses/Apache-2.0".
 .
 Runtime Library Exception:
 As an exception, if you use this Software to compile your source code and
 portions of this Software (such as the C-Forge runtime or standard library)
 are embedded into the binary product as a result, you may redistribute such
 product without providing attribution as would otherwise be required by
 Sections 4(a), 4(b) and 4(d) of the License.
COPYRIGHT
chmod 0644 "$DOC/copyright"

cat > "$STAGE/DEBIAN/control" <<CONTROL
Package: cforge
Version: $VERSION
Section: devel
Priority: optional
Architecture: $ARCH
Maintainer: Vemoris Group <hola@vemorisgroup.com>
Homepage: https://c-forge.org
Recommends: git
Description: Lenguaje de programación C-Forge (100 % C-Forge)
 Compilador nativo autoalojado de C-Forge: genera ejecutables para Linux,
 Windows, macOS e iOS sin C++, libc ni enlazador externo.
CONTROL
dpkg-deb --root-owner-group --build "$STAGE" "$PACKAGE" >/dev/null
rm -rf "$STAGE"
echo "$PACKAGE"
