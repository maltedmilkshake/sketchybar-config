#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"

source "$SKETCHYBAR_HELPERS_DIR/slot.sh"
ICON_MAP="$CONFIG_DIR/icon_map.sh"
WORKSPACE_IDS=(1 2 3 4 5 6 7)

# --------------------------------------------------
# Gefocuste workspace
# --------------------------------------------------

source "$CONFIG_DIR/plugins/workspace_style.sh"
VISIBLE_WORKSPACES="$(aerospace list-workspaces --monitor all --visible \
  --format '%{workspace}|%{monitor-appkit-nsscreen-screens-id}' 2>/dev/null)"
# Optional: pair workspaces (e.g. [[1,2],[3,4]]) to tint them alike and group them visually.
WORKSPACE_PAIRS="$(cat "${WORKSPACE_PAIRS_FILE:-$HOME/.config/sketchybar/settings/workspace-pairs.json}" 2>/dev/null || printf '[]')"

# Space after a pill: 3 inside a pair, 12 around a pair, otherwise 6.
workspace_gap() {
  printf '%s' "$2" | jq -r --argjson s "$1" '
    [.[]? | select(type == "array" and length == 2) | map(tonumber)] as $p
    | if any($p[]; .[0] == $s) then 3 elif any($p[]; .[1] == $s or .[0] == $s + 1) then 12 else 6 end
  ' 2>/dev/null
}

# --------------------------------------------------
# Workspace bijwerken
# --------------------------------------------------

update_workspace() (
  local sid="$1"
  local windows app_name wid item window_icon
  local icons=""
  local apps=()

  # One updater per workspace, including the fallback refresher.
  local cache="${TMPDIR:-/tmp}/sketchybar-workspaces-$UID"
  mkdir -p "$cache"
  bar_slot_take "$cache/$sid.lock" 360 || return
  trap 'rmdir "$cache/$sid.lock" 2>/dev/null' EXIT

  if [[ "$sid" != 7 && "$WORKSPACE_PAIRS" != "[]" ]]; then
    local gap
    gap="$(workspace_gap "$sid" "$WORKSPACE_PAIRS")"
    [[ "$gap" =~ ^[0-9]+$ ]] && sketchybar --set "gap.workspace.$sid" width="$gap"
  fi

  # Include every window assigned to the workspace, floating or tiled.
  windows="$(
    aerospace list-windows --workspace "$sid" \
      --format '%{window-id}|%{app-name}|%{window-title}' 2>/dev/null |
      awk -F'|' '{
        print $1 "|" $2
      }' | sort -t'|' -k1,1n
  )"

  # Appnamen normaliseren en verzamelen.
  if [[ -n "$windows" && -x "$ICON_MAP" ]]; then
    while IFS='|' read -r wid app_name; do
      [[ "$wid" =~ ^[0-9]+$ && -n "$app_name" ]] || continue
      case "$app_name" in
        "ChatGPT Classic")
          app_name="ChatGPT"
          ;;
      esac

      apps+=("$app_name")
    done <<< "$windows"

    if (( ${#apps[@]} > 0 )); then
      icons="$("$ICON_MAP" "${apps[@]}" 2>/dev/null)"
      icons="$(printf '%s' "$icons" | xargs)"
    fi
  fi

  # Each real window has its own hit target (including floating windows).
  # Keep the number and trailing anchor so the existing capsule spans them all.
  local previous="$(cat "$cache/$sid.windows" 2>/dev/null)"
  local first="${windows%%|*}" ready=""
  [[ "$first" =~ ^[0-9]+$ ]] && ready="$(sketchybar --query "workspace.window.$sid.$first" 2>/dev/null | jq -r '.name // empty' 2>/dev/null)"
  if [[ "$windows" != "$previous" || ( -n "$windows" && -z "$ready" ) ]]; then
    local args=(--remove "/workspace.window.$sid\\..*/")
    while IFS='|' read -r wid app_name; do
      [[ "$wid" =~ ^[0-9]+$ && -n "$app_name" ]] || continue
      [[ "$app_name" == 'ChatGPT Classic' ]] && app_name=ChatGPT
      item="workspace.window.$sid.$wid"
      window_icon="$("$ICON_MAP" "$app_name" | xargs)"
      args+=(--add item "$item" left --set "$item"
        width=dynamic icon.drawing=off label.drawing=on
        "label=$window_icon" "label.font=$FONT_WORKSPACE_APPS"
        label.width=dynamic label.padding_left=3 label.padding_right=3
        label.y_offset=-1 padding_left=0 padding_right=0 background.drawing=off
        "click_script=/bin/bash $SKETCHYBAR_PLUGINS_DIR/workspace_window.sh $wid $sid"
        --move "$item" before "workspace.apps.$sid")
    done <<< "$windows"
    sketchybar "${args[@]}"
    printf '%s' "$windows" > "$cache/$sid.windows"
  fi

  # ------------------------------------------------
  # Appgedeelte tonen of verbergen
  # ------------------------------------------------

if [[ -n "$icons" ]]; then
  # Workspace met apps krijgt aan beide buitenzijden
  # een vaste, symmetrische hoeveelheid ademruimte.
  sketchybar \
    --set "workspace.number.$sid" \
      padding_left=0 width=dynamic label.width=dynamic \
      label.padding_left="$PILL_EDGE_PADDING" label.padding_right=8 \
    --set "workspace.apps.$sid" \
      drawing=on \
      label="" label.drawing=off width="$((PILL_EDGE_PADDING - 3))" \
      padding_right=0 padding_left=0
else
  # Een lege workspace blijft een zuivere ronde pill.
  sketchybar \
    --set "workspace.number.$sid" \
      padding_left=0 width="$WORKSPACE_NUMBER_WIDTH" label.width="$WORKSPACE_NUMBER_WIDTH" \
      label.padding_left=0 label.padding_right=0 \
    --set "workspace.apps.$sid" \
      drawing=off \
      label="" \
      padding_right=0
fi

  # ------------------------------------------------
  # Actieve of inactieve styling
  # ------------------------------------------------

  style_workspace "$sid"
)

# --------------------------------------------------
# Eén of alle workspaces bijwerken
# --------------------------------------------------

if [[ "$1" == "--all" ]]; then
  for sid in "${WORKSPACE_IDS[@]}"; do
    update_workspace "$sid"
  done
elif [[ "$1" =~ ^[1-7]$ ]]; then
  update_workspace "$1"
fi
