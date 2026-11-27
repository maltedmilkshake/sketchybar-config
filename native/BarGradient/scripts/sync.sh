#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG_DIR="$HOME/.config/sketchybar"

BINARY="$PROJECT_DIR/bin/bar-gradient"
LOG_FILE="$PROJECT_DIR/bargradient.log"

source "$CONFIG_DIR/settings/init.sh"

# Startup and the wake health check may arrive together. Build/start once.
SYNC_LOCK="/tmp/sketchybar-bar-gradient-sync-${UID}.lock"
mkdir "$SYNC_LOCK" 2>/dev/null || exit 0
trap 'rmdir "$SYNC_LOCK" 2>/dev/null || true' EXIT

# --------------------------------------------------
# Uitgeschakeld: bestaande helper stoppen
# --------------------------------------------------

if [[ "${BAR_GRADIENT_ENABLED:-off}" != "on" ]]; then
  "$PROJECT_DIR/scripts/stop.sh"
  exit 0
fi

# --------------------------------------------------
# Alleen bouwen wanneer dat nodig is
# --------------------------------------------------

NEEDS_BUILD="off"

if [[ ! -x "$BINARY" ]]; then
  NEEDS_BUILD="on"
elif [[ "$PROJECT_DIR/Package.swift" -nt "$BINARY" ]]; then
  NEEDS_BUILD="on"
elif find "$PROJECT_DIR/Sources" \
  -type f \
  -newer "$BINARY" \
  -print -quit | grep -q .; then
  NEEDS_BUILD="on"
fi

if [[ "$NEEDS_BUILD" == "on" ]]; then
  "$PROJECT_DIR/scripts/build.sh"
fi

# --------------------------------------------------
# Bestaande instantie vervangen
# --------------------------------------------------

"$PROJECT_DIR/scripts/stop.sh"

nohup "$BINARY" \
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
  --bar-show-offset "$BAR_TOGGLE_SHOW_OFFSET" \
  >"$LOG_FILE" \
  2>&1 &

sleep 0.2

if ! pgrep -x bar-gradient >/dev/null; then
  echo "BarGradient kon niet starten." >&2

  if [[ -s "$LOG_FILE" ]]; then
    cat "$LOG_FILE" >&2
  fi

  exit 1
fi
