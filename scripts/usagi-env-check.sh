#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/usagi-common.sh"

print_context
printf '\n[teti] toolchain\n'
if command -v xcode-select >/dev/null 2>&1; then
  printf 'xcode-select: %s\n' "$(xcode-select -p 2>/dev/null || true)"
fi
if command -v clang >/dev/null 2>&1; then
  clang --version | sed -n '1p'
else
  printf 'clang: missing\n'
fi
if command -v rustc >/dev/null 2>&1; then
  rustc --version
else
  printf 'rustc: missing\n'
fi
if command -v cargo >/dev/null 2>&1; then
  cargo --version
else
  printf 'cargo: missing\n'
fi
if command -v just >/dev/null 2>&1; then
  just --version
else
  printf 'just: missing optional helper\n'
fi

printf '\n[teti] source\n'
if [[ -f "$USAGI_SRC/Cargo.toml" ]]; then
  printf 'Usagi source: ok\n'
else
  printf 'Usagi source: missing %s/Cargo.toml\n' "$USAGI_SRC"
fi
if [[ -f "$TETI_GAME/main.lua" ]]; then
  printf 'Teti game: ok\n'
else
  printf 'Teti game: missing %s/main.lua\n' "$TETI_GAME"
fi
