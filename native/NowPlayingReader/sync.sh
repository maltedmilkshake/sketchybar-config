#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LIBRARY="$SCRIPT_DIR/bin/now_playing.dylib"

if [[ ! -f "$LIBRARY" || "$SCRIPT_DIR/now_playing.m" -nt "$LIBRARY" ]]; then
  "$SCRIPT_DIR/build.sh"
fi
