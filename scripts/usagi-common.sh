#!/usr/bin/env bash
set -euo pipefail

TETI_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USAGI_SRC="${USAGI_SRC:-/Users/user/CodeX/usagi}"
TETI_GAME="${TETI_GAME:-$TETI_ROOT/teti_pet_proto}"
TETI_BUILD_PROFILE="${TETI_BUILD_PROFILE:-release}"
USAGI_TARGET_DIR="${USAGI_TARGET_DIR:-$TETI_ROOT/.build/usagi-target}"
USAGI_BIN="$USAGI_TARGET_DIR/$TETI_BUILD_PROFILE/usagi"
TETI_CMAKE_BIN="$TETI_ROOT/.build/cmake-prefix/bin"
TETI_CMAKE_PYTHON="$TETI_ROOT/.build/cmake-prefix/lib/python3.9/site-packages"

export PATH="$TETI_CMAKE_BIN:/opt/homebrew/bin:$HOME/.cargo/bin:$PATH"
export PYTHONPATH="$TETI_CMAKE_PYTHON${PYTHONPATH:+:$PYTHONPATH}"
export CARGO_TARGET_DIR="$USAGI_TARGET_DIR"

die() {
  printf '[teti] %s\n' "$*" >&2
  exit 1
}

require_file() {
  local path="$1"
  local label="$2"
  [[ -e "$path" ]] || die "$label not found: $path"
}

require_tool() {
  local tool="$1"
  command -v "$tool" >/dev/null 2>&1 || die "$tool is not installed or not on PATH"
}

build_flag() {
  if [[ "$TETI_BUILD_PROFILE" == "release" ]]; then
    printf '%s' '--release'
  elif [[ "$TETI_BUILD_PROFILE" == "debug" ]]; then
    printf '%s' ''
  else
    die "TETI_BUILD_PROFILE must be release or debug, got: $TETI_BUILD_PROFILE"
  fi
}

print_context() {
  printf '[teti] root: %s\n' "$TETI_ROOT"
  printf '[teti] usagi source: %s\n' "$USAGI_SRC"
  printf '[teti] game: %s\n' "$TETI_GAME"
  printf '[teti] cargo target: %s\n' "$USAGI_TARGET_DIR"
  printf '[teti] profile: %s\n' "$TETI_BUILD_PROFILE"
}
