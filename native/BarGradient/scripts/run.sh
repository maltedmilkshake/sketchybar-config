#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"

"$PROJECT_DIR/scripts/build.sh"
"$PROJECT_DIR/scripts/stop.sh"

if [[ "${BAR_GRADIENT_ENABLED:-off}" != "on" ]]; then
  echo "BarGradient staat uit in layout.sh"
  exit 0
fi

echo "🚀 Starting BarGradient..."

nohup "$PROJECT_DIR/bin/bar-gradient" \
  --external-height "$BAR_HEIGHT" \
  --notch-height "$BAR_NOTCH_DISPLAY_HEIGHT" \
  --multiplier "$BAR_GRADIENT_HEIGHT_MULTIPLIER" \
  --material "$BAR_GRADIENT_MATERIAL" \
  --material-emphasized "$BAR_GRADIENT_MATERIAL_EMPHASIZED" \
  --material-top-alpha "$BAR_GRADIENT_MATERIAL_TOP_ALPHA" \
  --material-middle-alpha "$BAR_GRADIENT_MATERIAL_MIDDLE_ALPHA" \
  --material-bottom-alpha "$BAR_GRADIENT_MATERIAL_BOTTOM_ALPHA" \
  --material-top-location "$BAR_GRADIENT_MATERIAL_TOP_LOCATION" \
  --material-middle-location "$BAR_GRADIENT_MATERIAL_MIDDLE_LOCATION" \
  --material-bottom-location "$BAR_GRADIENT_MATERIAL_BOTTOM_LOCATION" \
  --saturation "$BAR_GRADIENT_SATURATION" \
  --contrast "$BAR_GRADIENT_CONTRAST" \
  --brightness "$BAR_GRADIENT_BRIGHTNESS" \
  --highlight-compression "$BAR_GRADIENT_HIGHLIGHT_COMPRESSION" \
  --color "$BAR_GRADIENT_COLOR" \
  --top-alpha "$BAR_GRADIENT_TOP_ALPHA" \
  --middle-alpha "$BAR_GRADIENT_MIDDLE_ALPHA" \
  --bottom-alpha "$BAR_GRADIENT_BOTTOM_ALPHA" \
  --top-location "$BAR_GRADIENT_TOP_LOCATION" \
  --middle-location "$BAR_GRADIENT_MIDDLE_LOCATION" \
  --bottom-location "$BAR_GRADIENT_BOTTOM_LOCATION" \
  --window-level-offset "$BAR_GRADIENT_WINDOW_LEVEL_OFFSET" \
  --animation-ms "$BAR_GRADIENT_ANIMATION_DURATION_MS" \
  --trigger-zone "$BAR_TOGGLE_TRIGGER_ZONE" \
  --menu-bar-height "$BAR_TOGGLE_MENU_BAR_HEIGHT" \
  --debounce-ms "$BAR_TOGGLE_DEBOUNCE_MS" \
  >"$PROJECT_DIR/bargradient.log" \
  2>&1 &

sleep 0.3

if pgrep -x bar-gradient >/dev/null; then
  echo "✅ BarGradient draait"
else
  echo "❌ BarGradient kon niet starten"
  cat "$PROJECT_DIR/bargradient.log"
  exit 1
fi
