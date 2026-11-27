#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

NETWORK_SETTINGS_COMMAND="open 'x-apple.systempreferences:com.apple.Network-Settings.extension'"

# --------------------------------------------------
# Naam
# --------------------------------------------------

sketchybar --add item network.name "$SYSTEM_METERS_POSITION" \
  --set network.name \
    drawing="$NETWORK_FULL_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$NETWORK_NAME_WIDTH" \
    icon.drawing=off \
    label="NET" \
    label.font="$FONT_NETWORK_NAME" \
    label.color="$NETWORK_NAME_COLOR" \
    label.width="$NETWORK_NAME_WIDTH" \
    label.align=center \
    label.padding_left=0 \
    label.padding_right=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$NETWORK_SETTINGS_COMMAND"

# --------------------------------------------------
# Activiteits-led
# --------------------------------------------------

sketchybar --add item network.led "$SYSTEM_METERS_POSITION" \
  --set network.led \
    drawing="$NETWORK_FULL_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$NETWORK_LED_WIDTH" \
    icon="●" \
    icon.font="$FONT_NETWORK_LED" \
    icon.color="$NETWORK_IDLE_COLOR" \
    icon.width="$NETWORK_LED_WIDTH" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label.drawing=off \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$NETWORK_SETTINGS_COMMAND"

# --------------------------------------------------
# Downloadsnelheid
# --------------------------------------------------

sketchybar --add item network.download "$SYSTEM_METERS_POSITION" \
  --set network.download \
    drawing="$NETWORK_FULL_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$NETWORK_DOWNLOAD_WIDTH" \
    icon="↓" \
    icon.font="$FONT_NETWORK_ARROW" \
    icon.color="$NETWORK_ARROW_COLOR" \
    icon.width="$NETWORK_DOWNLOAD_ICON_WIDTH" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label="–" \
    label.font="$FONT_NETWORK_VALUE" \
    label.color="$NETWORK_VALUE_COLOR" \
    label.width="$NETWORK_DOWNLOAD_VALUE_WIDTH" \
    label.align=right \
    label.padding_left=0 \
    label.padding_right=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$NETWORK_SETTINGS_COMMAND"

# --------------------------------------------------
# Echte tussenruimte tussen download en upload
# --------------------------------------------------

sketchybar --add item network.transfer_gap "$SYSTEM_METERS_POSITION" \
  --set network.transfer_gap \
    drawing="$NETWORK_FULL_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$NETWORK_TRANSFER_GAP" \
    icon.drawing=off \
    label.drawing=off \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    updates=off

# --------------------------------------------------
# Uploadsnelheid en updater
# --------------------------------------------------

sketchybar --add item network.upload "$SYSTEM_METERS_POSITION" \
  --set network.upload \
    drawing="$NETWORK_FULL_DRAWING" \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    width="$NETWORK_UPLOAD_WIDTH" \
    icon="↑" \
    icon.font="$FONT_NETWORK_ARROW" \
    icon.color="$NETWORK_ARROW_COLOR" \
    icon.width="$NETWORK_UPLOAD_ICON_WIDTH" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label="–" \
    label.font="$FONT_NETWORK_VALUE" \
    label.color="$NETWORK_VALUE_COLOR" \
    label.width="$NETWORK_UPLOAD_VALUE_WIDTH" \
    label.align=right \
    label.padding_left=3 \
    label.padding_right="$PILL_EDGE_PADDING" \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    updates=off \
    click_script="$NETWORK_SETTINGS_COMMAND"

# --------------------------------------------------
# Gezamenlijke capsule
# --------------------------------------------------

widget_add_pill network \
  network.name \
  network.led \
  network.download \
  network.transfer_gap \
  network.upload

# Compact: titel en led, zoals de andere compacte meters.
sketchybar --add item network.mini.name "$SYSTEM_METERS_POSITION" \
  --set network.mini.name \
    drawing="$NETWORK_MINI_DRAWING" \
    associated_display="$BUILTIN_DISPLAY_ID" \
    width="$NETWORK_NAME_WIDTH" \
    icon.drawing=off \
    label="NET" label.font="$FONT_NETWORK_NAME" label.color="$MUTED_COLOR" \
    label.width="$NETWORK_NAME_WIDTH" label.align=center \
    label.padding_left=0 label.padding_right=0 \
    background.drawing=off updates=off \
    click_script="$NETWORK_SETTINGS_COMMAND"

sketchybar --add item network.mini "$SYSTEM_METERS_POSITION" \
  --set network.mini \
    drawing="$NETWORK_MINI_DRAWING" \
    associated_display="$BUILTIN_DISPLAY_ID" \
    width="$NETWORK_MINI_WIDTH" \
    icon="●" \
    icon.font="$FONT_NETWORK_LED" \
    icon.color="$NETWORK_IDLE_COLOR" \
    icon.width="$NETWORK_MINI_WIDTH" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label.drawing=off \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    updates=off \
    click_script="$NETWORK_SETTINGS_COMMAND"

widget_add_pill network.compact network.mini.name network.mini

sketchybar --add item network.refresher right \
  --set network.refresher \
    drawing=off \
    update_freq="$NETWORK_UPDATE_INTERVAL" \
    updates=on \
    script="$SKETCHYBAR_PLUGINS_DIR/network.sh"
