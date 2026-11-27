#!/bin/bash
# Appearance only: never starts/stops caffeinate, safe for a visual preview.
cappuccino_render() {
  local hours="$1" previous="" label="" label_width=0 color background
  case "$hours" in
    2) label=2h; label_width=24; color="$CAPPUCCINO_ACTIVE_COLOR"; background="$CAPPUCCINO_2H_BACKGROUND" ;;
    4) label=4h; label_width=24; color="$CAPPUCCINO_ACTIVE_COLOR"; background="$CAPPUCCINO_4H_BACKGROUND" ;;
    *) hours=0; color="$CAPPUCCINO_OFF_COLOR"; background="$CAPPUCCINO_OFF_BACKGROUND" ;;
  esac
  local item_width=$((32 + label_width))
  [[ -r "$CAPPUCCINO_APPEARANCE_FILE" ]] && read -r previous < "$CAPPUCCINO_APPEARANCE_FILE"
  if [[ -n "$previous" && "$hours" != "$previous" && "$WIDGET_ANIMATION_STYLE" != off ]]; then
    # A small lift, then a width/color morph using the same curve as the other widgets.
    sketchybar --set cappuccino label="$label" \
      --animate "$WIDGET_ANIMATION_CURVE" "$WIDGET_ANIMATION_STATUS_DURATION" \
      --set cappuccino icon.y_offset=2
    sleep 0.12
    sketchybar --animate "$WIDGET_ANIMATION_CURVE" "$WIDGET_ANIMATION_DURATION" \
      --set cappuccino width="$item_width" icon.y_offset=0 icon.color="$color" \
        label.width="$label_width" label.color="$color" background.color="$background"
  else
    sketchybar --set cappuccino width="$item_width" icon.y_offset=0 icon.color="$color" \
      label="$label" label.width="$label_width" label.color="$color" background.color="$background"
  fi
  printf '%s\n' "$hours" > "$CAPPUCCINO_APPEARANCE_FILE"
}
