#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

sketchybar --add item cappuccino "$SYSTEM_METERS_POSITION" \
  --set cappuccino \
    drawing=on \
    width=32 \
    icon="☕︎" \
    icon.font="$FONT_CAPPUCCINO_ICON" \
    icon.color="$CAPPUCCINO_OFF_COLOR" \
    icon.padding_left=0 \
    icon.width=32 \
    icon.align=center \
    icon.padding_right=0 \
    label="" \
    label.width=0 \
    label.font="$FONT_CAPPUCCINO_VALUE" \
    label.color="$CAPPUCCINO_OFF_COLOR" \
    label.padding_left=0 \
    label.padding_right=0 \
    background.drawing=on \
    background.color="$CAPPUCCINO_OFF_BACKGROUND" \
    background.height=28 \
    background.corner_radius=14 \
    background.border_width="$PILL_BORDER_WIDTH" \
    background.border_color="$GLASS_BORDER_COLOR" \
    update_freq="$CAPPUCCINO_UPDATE_INTERVAL" \
    updates=on \
    script="$SKETCHYBAR_PLUGINS_DIR/cappuccino.sh" \
    click_script="$SKETCHYBAR_PLUGINS_DIR/cappuccino.sh toggle"

sketchybar --subscribe cappuccino bar_wake_refresh

widget_add_gap cappuccino "$SYSTEM_METERS_POSITION"
