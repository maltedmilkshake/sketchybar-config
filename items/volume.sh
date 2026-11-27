#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"
source "$CONFIG_DIR/icons.sh"

MUTE_COMMAND="open 'x-apple.systempreferences:com.apple.Sound-Settings.extension'"

# --------------------------------------------------
# Volume-naam
# --------------------------------------------------

sketchybar --add item volume.name right \
  --set volume.name \
    drawing=off \
    width="$VOLUME_NAME_WIDTH" \
    icon.drawing=off \
    label="VOL" \
    label.font="$FONT_VOLUME_NAME" \
    label.color="$MUTED_COLOR" \
    label.width="$VOLUME_NAME_WIDTH" \
    label.align=center \
    label.padding_left="$PILL_EDGE_PADDING" \
    label.padding_right="$COLUMN_GAP" \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$MUTE_COMMAND"

# --------------------------------------------------
# Speakericoon
# --------------------------------------------------

sketchybar --add item volume.icon right \
  --set volume.icon \
    width="$VOLUME_ICON_WIDTH" \
    icon="$ICON_VOLUME_HIGH" \
    icon.font="$FONT_VOLUME_ICON" \
    icon.color="$TEXT_COLOR" \
    icon.width="$VOLUME_ICON_WIDTH" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label.drawing=off \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    update_freq="$VOLUME_UPDATE_INTERVAL" \
    updates=on \
    script="$SKETCHYBAR_PLUGINS_DIR/volume.sh" \
    click_script="$MUTE_COMMAND"

sketchybar --subscribe volume.icon \
  volume_change \
  bar_wake_refresh

# --------------------------------------------------
# Volume-waarde
# --------------------------------------------------

sketchybar --add item volume.value right \
  --set volume.value \
    width="$VOLUME_VALUE_WIDTH" \
    icon.drawing=off \
    label="--" \
    label.font="$FONT_VOLUME_VALUE" \
    label.color="$TEXT_COLOR" \
    label.width=dynamic \
    label.align=left \
    label.padding_left=3 \
    label.padding_right="$PILL_EDGE_PADDING" \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$MUTE_COMMAND"

# --------------------------------------------------
# Gezamenlijke capsule + ruimte naar volgende widget
# --------------------------------------------------

widget_add_pill volume \
  volume.name \
  volume.icon \
  volume.value
sketchybar --set volume.value align=left

widget_add_gap volume right
