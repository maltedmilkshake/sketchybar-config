#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

ACTIVITY_MONITOR_COMMAND="open -a 'Activity Monitor'"

# --------------------------------------------------
# RAM-naam
# --------------------------------------------------

sketchybar --add item memory.name "$SYSTEM_METERS_POSITION" \
  --set memory.name \
    width="$MEMORY_NAME_WIDTH" \
    icon.drawing=off \
    label="RAM" \
    label.font="$FONT_MEMORY_NAME" \
    label.color="$MUTED_COLOR" \
    label.width="$MEMORY_NAME_WIDTH" \
    label.align=center \
    label.padding_left=0 \
    label.padding_right=0 \
    label.y_offset=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$ACTIVITY_MONITOR_COMMAND"

# --------------------------------------------------
# Gebruikt geheugen
# --------------------------------------------------

sketchybar --add item memory.value "$SYSTEM_METERS_POSITION" \
  --set memory.value \
    width="$MEMORY_VALUE_WIDTH" \
    icon.drawing=off \
    label="--.- GB" \
    label.font="$FONT_MEMORY_VALUE" \
    label.color="$TEXT_COLOR" \
    label.width="$MEMORY_VALUE_WIDTH" \
    label.align=center \
    label.padding_left=3 \
    label.padding_right=8 \
    label.y_offset=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    update_freq="$MEMORY_UPDATE_INTERVAL" \
    updates=on \
    script="$SKETCHYBAR_PLUGINS_DIR/memory.sh" \
    click_script="$ACTIVITY_MONITOR_COMMAND"

# --------------------------------------------------
# RAM-sparkline
# --------------------------------------------------

sketchybar --add item memory.sparkline "$SYSTEM_METERS_POSITION" \
  --set memory.sparkline \
    drawing="$MEMORY_SPARKLINE_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$MEMORY_SPARKLINE_ITEM_WIDTH" \
    icon.drawing=off \
    label="▁▁▁▁▁" \
    label.font="$FONT_MEMORY_SPARKLINE" \
    label.color="$MEMORY_GRAPH_COLOR" \
    label.width="$MEMORY_SPARKLINE_TEXT_WIDTH" \
    label.align=center \
    label.padding_left="$MEMORY_SPARKLINE_EDGE_PADDING" \
    label.padding_right="$PILL_EDGE_PADDING" \
    label.y_offset=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$ACTIVITY_MONITOR_COMMAND"

# --------------------------------------------------
# Gezamenlijke capsule + ruimte naar volgende widget
# --------------------------------------------------

widget_add_pill memory \
  memory.name \
  memory.value \
  memory.sparkline

widget_add_gap memory "$SYSTEM_METERS_POSITION"
for item in memory.name memory.value gap.memory; do
  sketchybar --set "$item" drawing="$METERS_FULL_DRAWING" associated_display="$EXTERNAL_DISPLAY_ID"
done
source "$SKETCHYBAR_HELPERS_DIR/compact_meters.sh"
compact_meter_add memory RAM
