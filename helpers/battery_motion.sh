#!/bin/bash
# One stable hit area. Under 20% the percentage also stays visible off-hover.
battery_render() {
  local drawing="$1" percent="$2" icon="$3" color="$4" background="$5"
  local glyph="$icon" font="$FONT_BATTERY_ICON" previous args=() initial_color="$color"
  if [[ "$drawing" == on ]]; then glyph="${percent}%"; font="$FONT_BATTERY_VALUE"; fi
  previous="$(sketchybar --query battery.icon 2>/dev/null | jq -r '.icon.value // empty')"
  if [[ "$previous" != "$glyph" && "$WIDGET_ANIMATION_STYLE" != off ]]; then
    # A gentle opacity settle, without translation or disappearing content.
    # Preserve RGB and start at 65% of the target opacity.
    printf -v initial_color '0x%08x' "$(( ((color >> 24 & 255) * 65 / 100 << 24) | (color & 0xffffff) ))"
    args+=(--animate sin 12)
  fi
  # Fixed geometry and typography in both directions; no bounce or resize.
  sketchybar --set battery.value drawing=off \
    --set battery.icon width="$BATTERY_VALUE_WIDTH" icon="$glyph" \
    icon.font="$font" icon.width=dynamic icon.y_offset=0 icon.color="$initial_color"
  sketchybar "${args[@]}" --set battery.icon icon.y_offset=0 icon.color="$color" \
    --set battery background.color="$background"
}
