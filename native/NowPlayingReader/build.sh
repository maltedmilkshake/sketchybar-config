#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"

mkdir -p "$BIN_DIR"

clang \
  -dynamiclib \
  -fobjc-arc \
  -O2 \
  -Wall \
  -framework Foundation -framework ImageIO -framework CoreGraphics -framework CoreServices \
  "$SCRIPT_DIR/now_playing.m" \
  -o "$BIN_DIR/now_playing.dylib"

codesign --force --sign - "$BIN_DIR/now_playing.dylib" >/dev/null
