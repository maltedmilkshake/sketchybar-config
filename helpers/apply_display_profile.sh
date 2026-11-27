#!/bin/bash

set -euo pipefail

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/helpers/display_profile.sh"

export SKETCHYBAR_DISPLAY_PROFILE="${1:-$(detect_sketchybar_display_profile)}"
BUILTIN_TARGET="${2:-}"
EXTERNAL_TARGET="${3:-}"

if [[ -n "$BUILTIN_TARGET" || -n "$EXTERNAL_TARGET" ]]; then
  requested_state="${SKETCHYBAR_DISPLAY_PROFILE}"$'\t'"${BUILTIN_TARGET:-0}"$'\t'"${EXTERNAL_TARGET:-0}"
  [[ "$requested_state" == "$(current_sketchybar_display_state)" ]] && exit 0
fi

write_sketchybar_display_profile "$SKETCHYBAR_DISPLAY_PROFILE"
write_sketchybar_display_targets "$BUILTIN_TARGET" "$EXTERNAL_TARGET"
source "$CONFIG_DIR/settings/init.sh"

sketchybar --bar padding_left="$BAR_PADDING_LEFT" padding_right="$BAR_PADDING_RIGHT"

for item in network.name network.led network.download network.transfer_gap network.upload; do
  sketchybar --set "$item" drawing="$NETWORK_FULL_DRAWING" associated_display="$EXTERNAL_DISPLAY_ID"
done
sketchybar --set network.mini drawing="$NETWORK_MINI_DRAWING" associated_display="$BUILTIN_DISPLAY_ID"
sketchybar --set network.mini.name drawing="$NETWORK_MINI_DRAWING" associated_display="$BUILTIN_DISPLAY_ID"
for item in cpu.name cpu.value memory.name memory.value gap.cpu gap.memory; do
  sketchybar --set "$item" drawing="$METERS_FULL_DRAWING" associated_display="$EXTERNAL_DISPLAY_ID"
done
for item in cpu.mini memory.mini gap.resources.compact gap.resources.leading; do
  sketchybar --set "$item" drawing="$METERS_MINI_DRAWING" associated_display="$BUILTIN_DISPLAY_ID"
done
# Media pill: full on the external display, icon only on the built-in one.
sketchybar --set media.icon associated_display="$EXTERNAL_DISPLAY_ID" \
  --set media.title associated_display="$EXTERNAL_DISPLAY_ID" \
  --set media.meta associated_display="$EXTERNAL_DISPLAY_ID" \
  --set gap.media associated_display="$EXTERNAL_DISPLAY_ID" \
  --set media.mini.icon associated_display="$BUILTIN_DISPLAY_ID" \
  --set gap.media.builtin associated_display="$BUILTIN_DISPLAY_ID"

sketchybar --set cpu.sparkline drawing="$CPU_SPARKLINE_DRAWING" associated_display="$EXTERNAL_DISPLAY_ID" \
  --set memory.sparkline drawing="$MEMORY_SPARKLINE_DRAWING" associated_display="$EXTERNAL_DISPLAY_ID" \
  --set clock.date width=dynamic label.width=dynamic icon.width=dynamic

if [[ "$BATTERY_WIDGET_DRAWING" == "off" ]]; then
  sketchybar --set battery.name drawing=off \
    --set battery.icon drawing=off \
    --set battery.value drawing=off \
    --set battery drawing=off \
    --set gap.battery drawing=off
else
  sketchybar --set battery.icon drawing=on \
    --set battery drawing=on \
    --set gap.battery drawing=on
fi

source "$CONFIG_DIR/helpers/order_widgets.sh"
for gap_id in volume battery weather cappuccino clock; do
  full_gap=on
  mini_gap=on
  [[ "$EXTERNAL_DISPLAY_ID" == 0 ]] && full_gap=off
  [[ "$BUILTIN_DISPLAY_ID" == 0 ]] && mini_gap=off
  [[ "$gap_id" == battery && "$BATTERY_WIDGET_DRAWING" == off ]] && full_gap=off
  sketchybar --set "gap.$gap_id" drawing="$full_gap" associated_display="$EXTERNAL_DISPLAY_ID" \
    --set "gap.$gap_id.builtin" drawing="$mini_gap" associated_display="$BUILTIN_DISPLAY_ID"
done
