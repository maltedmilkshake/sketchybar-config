#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

BATTERY_SETTINGS_COMMAND="open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'"

# --------------------------------------------------
# Naam
# --------------------------------------------------

sketchybar --add item battery.name right \
  --set battery.name \
    drawing=off \
    width="$BATTERY_NAME_WIDTH" \
    icon.drawing=off \
    label="BAT" \
    label.font="$FONT_BATTERY_NAME" \
    label.color="$BATTERY_NAME_COLOR" \
    label.width="$BATTERY_NAME_WIDTH" \
    label.align=center \
    label.padding_left="$PILL_EDGE_PADDING" \
    label.padding_right="$COLUMN_GAP" \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$BATTERY_SETTINGS_COMMAND"

# --------------------------------------------------
# Batterij-icoon
# --------------------------------------------------

sketchybar --add item battery.icon right \
  --set battery.icon \
    width="$BATTERY_ICON_WIDTH" \
    icon="􀛨" \
    icon.font="$FONT_BATTERY_ICON" \
    icon.color="$BATTERY_ICON_COLOR" \
    icon.width="$BATTERY_ICON_WIDTH" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label.drawing=off \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    update_freq="$BATTERY_UPDATE_INTERVAL" \
    updates=when_shown \
    script="$SKETCHYBAR_PLUGINS_DIR/battery.sh" \
    click_script="$BATTERY_SETTINGS_COMMAND"

sketchybar --subscribe battery.icon \
  power_source_change \
  bar_wake_refresh

# --------------------------------------------------
# Percentage en updater
# --------------------------------------------------

sketchybar --add item battery.value right \
  --set battery.value \
    drawing=off \
    width="$BATTERY_VALUE_WIDTH" \
    icon.drawing=off \
    label="--%" \
    label.font="$FONT_BATTERY_VALUE" \
    label.color="$BATTERY_VALUE_COLOR" \
    label.width="$BATTERY_VALUE_WIDTH" \
    label.align=center \
    label.padding_left=0 \
    label.padding_right=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$BATTERY_SETTINGS_COMMAND"

# --------------------------------------------------
# Pill en ruimte naar de volgende widget
# --------------------------------------------------

widget_add_pill battery \
  battery.name \
  battery.icon \
  battery.value

widget_add_gap battery right

# Mouse events belong to the visible item, not the bracket behind it.
# Keep its hit area fixed while replacing the glyph with a percentage.
printf 'off\n' > "/tmp/sketchybar_battery_hover_${UID}"
sketchybar --set battery.icon width="$BATTERY_VALUE_WIDTH" icon.width=dynamic \
  --subscribe battery.icon mouse.entered mouse.exited mouse.exited.global

if [[ "$BATTERY_WIDGET_DRAWING" == "off" ]]; then
  sketchybar --set battery.name drawing=off \
    --set battery.icon drawing=off \
    --set battery.value drawing=off \
    --set battery drawing=off \
    --set gap.battery drawing=off
fi
