#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"
./cforge compilador_nativo.cfv "$1" "$2"
