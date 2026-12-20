#!/bin/sh
# El instalador y Sigstore: con el SHA-256 y la firma RSA ya verificados,
# solo se detiene si Sigstore respondió y dice que el archivo no corresponde.
#   sh tests/instalar/sigstore.sh
set -eu
cd "$(dirname "$0")/../.."
eval "$(sed -n '/^sigstore_no_corresponde() {/,/^}/p' install.sh)"
T=$(mktemp)
trap 'rm -f "$T"' EXIT
n=0
caso() { # esperado (0 = detiene, 1 = sigue) y la salida de gh
  printf '%s\n' "$2" > "$T"
  if sigstore_no_corresponde "$T"; then r=0; else r=1; fi
  [ "$r" = "$1" ] || { echo "  ✗ tests/instalar/sigstore: «$2» → $r, se esperaba $1"; exit 1; }
  n=$((n + 1))
}
caso 0 "✗ Sigstore verification failed
Error: verifying with issuer \"sigstore.dev\""
caso 0 "Error: failed to verify signature: the subject digest does not match"
caso 1 "✗ Loading attestations from GitHub API failed
Error: HTTP 404: Not Found (https://api.github.com/repos/x/y/attestations/sha256:abc)"
caso 1 "Error: Get \"https://api.github.com/\": dial tcp: lookup api.github.com: no such host"
caso 1 "Error: HTTP 503: Service Unavailable"
caso 1 "Error: HTTP 429: API rate limit exceeded"
caso 1 "Error: failed to create verifier: TUF: failed to fetch root: context deadline exceeded (timeout)"
caso 1 "✗ Sigstore verification failed
Error: Post \"https://tuf-repo-cdn.sigstore.dev\": net/http: TLS handshake timeout"
caso 1 "To get started with GitHub CLI, please run:  gh auth login"
caso 1 ""
grep -q 'Sigstore no respondi' install.sh && grep -q 'Sigstore no respondio' install.ps1 || { echo "  ✗ tests/instalar/sigstore: falta el aviso en un instalador"; exit 1; }
echo "  ✓ instalador y Sigstore: $n respuestas (solo detiene una verificación que falló)"
