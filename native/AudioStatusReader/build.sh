#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"

mkdir -p "$BIN_DIR"

clang++ \
  -std=c++17 \
  -O2 \
  -Wall \
  -Wextra \
  -framework CoreAudio \
  -framework AudioToolbox \
  -framework CoreFoundation \
  "$SCRIPT_DIR/main.cpp" \
  -o "$BIN_DIR/audio-status-reader"

codesign --force --sign - "$BIN_DIR/audio-status-reader" >/dev/null
