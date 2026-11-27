#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

ICON_MAP="$CONFIG_DIR/icon_map.sh"
TARGET_ITEM="${NAME:-front_app}"

# --------------------------------------------------
# Actieve applicatie bepalen
# --------------------------------------------------

APP_NAME="${INFO:-}"

if [[ -z "$APP_NAME" ]]; then
  APP_NAME="$(
    aerospace list-windows --focused \
      --format '%{app-name}' 2>/dev/null |
      head -n 1
  )"
fi

# Standaardwaarden.
LOOKUP_NAME="$APP_NAME"
DISPLAY_NAME="$APP_NAME"

# --------------------------------------------------
# Namen normaliseren
# --------------------------------------------------

case "$APP_NAME" in
  "ChatGPT Classic")
    LOOKUP_NAME="ChatGPT"
    DISPLAY_NAME="ChatGPT"
    ;;

  "Code")
    LOOKUP_NAME="Code"
    DISPLAY_NAME="VS Code"
    ;;

  "Google Chrome")
    LOOKUP_NAME="Google Chrome"
    DISPLAY_NAME="Chrome"
    ;;

  "DaVinci Resolve")
    LOOKUP_NAME="DaVinci Resolve"
    DISPLAY_NAME="DaVinci"
    ;;

  "System Settings")
    LOOKUP_NAME="System Settings"
    DISPLAY_NAME="Settings"
    ;;

  "Logic Pro")
    LOOKUP_NAME="Logic Pro"
    DISPLAY_NAME="Logic"
    ;;

  "")
    LOOKUP_NAME="Finder"
    DISPLAY_NAME="Desktop"
    ;;
esac

# --------------------------------------------------
# App-icoon opzoeken
# --------------------------------------------------

if [[ -x "$ICON_MAP" ]]; then
  APP_ICON="$("$ICON_MAP" "$LOOKUP_NAME" 2>/dev/null | xargs)"
else
  APP_ICON=""
fi

[[ -z "$APP_ICON" ]] && APP_ICON=":default:"
[[ -z "$DISPLAY_NAME" ]] && DISPLAY_NAME="Desktop"

# --------------------------------------------------
# Widget bijwerken
# --------------------------------------------------

sketchybar --set "$TARGET_ITEM" \
  icon="$APP_ICON" \
  label="$DISPLAY_NAME"