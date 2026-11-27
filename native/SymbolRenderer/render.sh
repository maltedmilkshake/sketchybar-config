#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$HOME/.config/sketchybar"
OUTPUT_DIR="$CONFIG_DIR/assets"
AIRPODS_OUTPUT="$OUTPUT_DIR/airpods-pro-hierarchical.png"
DUET_OUTPUT="$OUTPUT_DIR/duet-audio-interface.png"
BINARY="$PROJECT_DIR/symbol-renderer"
SDK="$(xcrun --show-sdk-path)"

mkdir -p "$OUTPUT_DIR" "$PROJECT_DIR/.module-cache"

SDKROOT="$SDK" \
CLANG_MODULE_CACHE_PATH="$PROJECT_DIR/.module-cache" \
  swiftc \
    -sdk "$SDK" \
    -O \
    "$PROJECT_DIR/main.swift" \
    -o "$BINARY"

"$BINARY" airpods.pro "$AIRPODS_OUTPUT"
"$BINARY" hifispeaker "$DUET_OUTPUT"
