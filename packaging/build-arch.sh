#!/usr/bin/env bash
# Build the Arch/CachyOS package from this checkout.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist"
mkdir -p "$OUT"
cd "$ROOT/packaging/arch"
makepkg -f --noconfirm
mv -f ./*.pkg.tar.* "$OUT/"
rm -rf ./pkg ./src
echo "$OUT"
ls -1 "$OUT"/*.pkg.tar.*
