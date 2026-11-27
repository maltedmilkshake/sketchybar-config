#!/bin/bash
source "$HOME/.config/sketchybar/settings/init.sh"
# Explicit allowlist: do not restyle unrelated bar items or informational rows.
case "${NAME:-}" in
  workspace.move.[1-7]) ;;
  apple.settings|apple.activity|apple.sleep) ;;
  *) exit 0 ;;
esac
case "${SENDER:-}" in
  mouse.entered) color="$MENU_SELECTION_COLOR" ;;
  mouse.exited|mouse.exited.global) color=0x00000000 ;;
  *) exit 0 ;;
esac
sketchybar --set "$NAME" background.color="$color"
