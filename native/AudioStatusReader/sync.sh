#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BINARY="$SCRIPT_DIR/bin/audio-status-reader"

if [[ ! -x "$BINARY" || "$SCRIPT_DIR/main.cpp" -nt "$BINARY" ]]; then
  "$SCRIPT_DIR/build.sh"
fi
