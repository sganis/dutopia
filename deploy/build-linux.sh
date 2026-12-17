#!/usr/bin/env bash
# deploy/build-linux.sh
#
# Run this ON the Linux build host (the production machine), from the repo root.
# It compiles the binaries natively, builds the SPA, and puts duapi and public/
# in deploy/, next to deploy/Dockerfile, the image's build context:
#
#   ./deploy/build-linux.sh
#   podman build -t <registry>/duapi:<v> deploy/
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=deploy

command -v cargo >/dev/null || { echo "cargo not found — install rustup first"; exit 1; }
command -v npm   >/dev/null || { echo "npm not found — install Node 22 first";  exit 1; }

echo "==> host glibc: $(ldd --version 2>/dev/null | head -1)"

echo "==> building Rust binaries"
# Build every binary: duapi goes into the image, while duscan/dusum/dudb stay in
# target/release for building the DB on the scan host (see deploy/README.md).
cargo build --release --locked

echo "==> building SPA"
# svelte.config.js (adapter-static) writes the SPA to browser/public, NOT browser/build.
( cd browser && npm ci && npm run build )

echo "==> staging into $OUT"
rm -rf "$OUT/public"
cp target/release/duapi "$OUT/duapi"
cp -r browser/public "$OUT/public"

# The highest GLIBC symbol version the binary references must not exceed the
# base image's: hi/core-runtime (deploy/Dockerfile) provides 2.43.
if command -v objdump >/dev/null; then
  floor=$(objdump -T "$OUT/duapi" | sed -n 's/.*GLIBC_\([0-9.]*\).*/\1/p' | sort -uV | tail -1)
  echo "==> duapi requires glibc >= ${floor:-unknown} (the image has 2.43)"
fi

echo "==> done: $OUT/duapi and $OUT/public"
ls -la "$OUT/duapi" "$OUT/public"
