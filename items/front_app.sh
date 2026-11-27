#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"

# --------------------------------------------------
# Actieve applicatie
# --------------------------------------------------

sketchybar --add item front_app left \
  --set front_app \
    icon=":finder:" \
    icon.font="$FONT_FRONT_APP_ICON" \
    icon.color="$FRONT_APP_ICON_COLOR" \
    icon.width="$FRONT_APP_ICON_WIDTH" \
    icon.align=center \
    icon.padding_left="$FRONT_APP_ICON_PADDING_LEFT" \
    icon.padding_right="$FRONT_APP_ICON_PADDING_RIGHT" \
    label="Desktop" \
    label.font="$FONT_FRONT_APP_LABEL" \
    label.color="$FRONT_APP_TEXT_COLOR" \
    label.padding_left="$FRONT_APP_LABEL_PADDING_LEFT" \
    label.padding_right="$FRONT_APP_LABEL_PADDING_RIGHT" \
    padding_left=6 \
    padding_right=2 \
    script="$SKETCHYBAR_PLUGINS_DIR/front_app.sh" \
  --subscribe front_app \
    front_app_switched \
    aerospace_workspace_change \
    bar_wake_refresh
