#!/bin/bash
# Sourced by the workspace updater; all monitor values come from AeroSpace.
workspace_pair_color() {
  local sid="$1" pairs="$2" anchor
  anchor="$(printf '%s' "$pairs" | jq -r --argjson sid "$sid" \
    '.[] | select(type == "array" and length == 2) | select(.[0] >= 1 and .[1] <= 7 and .[1] == .[0] + 1) | select(index($sid)) | .[0]' 2>/dev/null | head -1)"
  case "$anchor" in
    1) printf 0x508dc8ed;;
    2) printf 0x508fd2bf;;
    3) printf 0x50b5a4eb;;
    4) printf 0x50edbd8d;;
    5) printf 0x50e7a4c3;;
    6) printf 0x50c2ce8d;;
    *) printf '%s' "$WORKSPACE_BG_COLOR";;
  esac
}

style_workspace() {
  local sid="$1" display color
  color="$(workspace_pair_color "$sid" "$WORKSPACE_PAIRS")"
  sketchybar --set "workspace.$sid" background.color="$color" \
    --set "workspace.number.$sid" label.color="$TEXT_COLOR" \
    --set "/workspace.window.$sid\\..*/" label.color="$WORKSPACE_APP_ACTIVE"
  display="$(printf '%s\n' "$VISIBLE_WORKSPACES" | awk -F'|' -v sid="$sid" '$1 == sid && $2 ~ /^[1-9][0-9]*$/ {print $2; exit}')"
  if [[ "$display" =~ ^[1-9][0-9]*$ ]]; then
    sketchybar --set "workspace.visible.$sid" drawing=on display="$display"
  else
    sketchybar --set "workspace.visible.$sid" drawing=off
  fi
}
