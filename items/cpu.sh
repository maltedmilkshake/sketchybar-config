#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

ACTIVITY_MONITOR_COMMAND="open -a 'Activity Monitor'"

# --------------------------------------------------
# CPU-naam
# --------------------------------------------------

sketchybar --add item cpu.name "$SYSTEM_METERS_POSITION" \
  --set cpu.name \
    width="$CPU_NAME_WIDTH" \
    icon.drawing=off \
    label="CPU" \
    label.font="$FONT_CPU_NAME" \
    label.color="$MUTED_COLOR" \
    label.width="$CPU_NAME_WIDTH" \
    label.align=center \
    label.padding_left=0 \
    label.padding_right=0 \
    label.y_offset=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$ACTIVITY_MONITOR_COMMAND"

# --------------------------------------------------
# CPU-percentage
# --------------------------------------------------

sketchybar --add item cpu.value "$SYSTEM_METERS_POSITION" \
  --set cpu.value \
    width="$CPU_VALUE_WIDTH" \
    icon.drawing=off \
    label="--%" \
    label.font="$FONT_CPU_VALUE" \
    label.color="$TEXT_COLOR" \
    label.width="$CPU_VALUE_WIDTH" \
    label.align=center \
    label.padding_left=3 \
    label.padding_right=8 \
    label.y_offset=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    update_freq="$CPU_UPDATE_INTERVAL" \
    updates=on \
    script="$SKETCHYBAR_PLUGINS_DIR/cpu.sh" \
    click_script="$ACTIVITY_MONITOR_COMMAND"

# --------------------------------------------------
# CPU-sparkline
# --------------------------------------------------

sketchybar --add item cpu.sparkline "$SYSTEM_METERS_POSITION" \
  --set cpu.sparkline \
    drawing="$CPU_SPARKLINE_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$CPU_SPARKLINE_ITEM_WIDTH" \
    icon.drawing=off \
    label="▁▁▁▁▁" \
    label.font="$FONT_CPU_SPARKLINE" \
    label.color="$CPU_GRAPH_COLOR" \
    label.width="$CPU_SPARKLINE_TEXT_WIDTH" \
    label.align=center \
    label.padding_left="$CPU_SPARKLINE_EDGE_PADDING" \
    label.padding_right="$PILL_EDGE_PADDING" \
    label.y_offset=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$ACTIVITY_MONITOR_COMMAND"

# --------------------------------------------------
# Gezamenlijke capsule
# --------------------------------------------------

widget_add_pill cpu \
  cpu.name \
  cpu.value \
  cpu.sparkline

widget_add_gap cpu "$SYSTEM_METERS_POSITION"
for item in cpu.name cpu.value gap.cpu; do
  sketchybar --set "$item" drawing="$METERS_FULL_DRAWING" associated_display="$EXTERNAL_DISPLAY_ID"
done
source "$SKETCHYBAR_HELPERS_DIR/compact_meters.sh"
compact_meter_add cpu CPU
widget_add_gap resources.compact right 6
sketchybar --set gap.resources.compact drawing="$METERS_MINI_DRAWING" associated_display="$BUILTIN_DISPLAY_ID"
widget_add_gap resources.leading right 8
sketchybar --set gap.resources.leading drawing="$METERS_MINI_DRAWING" associated_display="$BUILTIN_DISPLAY_ID"
