#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

cd "$PROJECT_DIR"

echo "🔨 Building BarGradient..."

COMPATIBLE_SDK="/Library/Developer/CommandLineTools/SDKs/MacOSX15.sdk"

if [[ -d "$COMPATIBLE_SDK" ]]; then
  SDKROOT="$COMPATIBLE_SDK" \
  CLANG_MODULE_CACHE_PATH="$PROJECT_DIR/.build/ModuleCache" \
    swift build \
      --disable-sandbox \
      --configuration release \
      --sdk "$COMPATIBLE_SDK"
else
  swift build --configuration release
fi

mkdir -p bin

cp .build/release/bar-gradient bin/

echo "✅ Build complete"
