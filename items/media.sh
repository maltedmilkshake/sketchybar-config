#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

# Wat er nu speelt op deze Mac (macOS Now Playing). Extern scherm: icoon, titel en artiest of toestel. Ingebouwd scherm
# (notch): alleen het icoon. Niets actief: de pil verdwijnt helemaal.
MEDIA_OPEN_COMMAND="$SKETCHYBAR_PLUGINS_DIR/media.sh open"
# Nieuwe items staan uit: vergeet wat er getekend was, zodat de eerste ronde tekent.
rm -f "/tmp/sketchybar_media_${UID}.json"

sketchybar --add item media.icon right \
  --set media.icon \
    drawing=off \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    icon=":default:" \
    icon.font="$FONT_APP_ICON" \
    icon.color="$MEDIA_ICON_COLOR" \
    icon.padding_left="$PILL_EDGE_PADDING" \
    icon.padding_right=6 \
    label.drawing=off \
    background.drawing=off \
    updates=off \
    click_script="$MEDIA_OPEN_COMMAND"

sketchybar --add item media.title right \
  --set media.title \
    drawing=off \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    icon.drawing=off \
    label.font="$FONT_BODY" \
    label.color="$MEDIA_TITLE_COLOR" \
    label.max_chars="$MEDIA_TITLE_MAX_CHARS" \
    label.padding_left=0 \
    label.padding_right=6 \
    background.drawing=off \
    updates=off \
    click_script="$MEDIA_OPEN_COMMAND"

sketchybar --add item media.meta right \
  --set media.meta \
    drawing=off \
    associated_display="$EXTERNAL_DISPLAY_ID" \
    icon.drawing=off \
    label.font="$FONT_WIDGET_NAME" \
    label.color="$MEDIA_META_COLOR" \
    label.max_chars="$MEDIA_META_MAX_CHARS" \
    label.padding_left=0 \
    label.padding_right="$PILL_EDGE_PADDING" \
    background.drawing=off \
    updates=off \
    click_script="$MEDIA_OPEN_COMMAND"

widget_add_pill media media.icon media.title media.meta
# widget_add_pill centreert met vaste randen; deze pil groeit met de titel.
sketchybar --set media.icon icon.padding_left="$PILL_EDGE_PADDING" \
  --set media.meta label.padding_right="$PILL_EDGE_PADDING"

sketchybar --add item media.mini.icon right \
  --set media.mini.icon \
    drawing=off \
    associated_display="$BUILTIN_DISPLAY_ID" \
    width="$PILL_HEIGHT" \
    icon=":default:" \
    icon.font="$FONT_APP_ICON" \
    icon.color="$MEDIA_ICON_COLOR" \
    icon.width="$PILL_HEIGHT" \
    icon.align=center \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label.drawing=off \
    background.drawing=off \
    updates=off \
    click_script="$MEDIA_OPEN_COMMAND"

widget_add_pill media.mini media.mini.icon

sketchybar --add item gap.media right \
  --set gap.media drawing=off associated_display="$EXTERNAL_DISPLAY_ID" width="$WIDGET_GAP" \
    icon.drawing=off label.drawing=off background.drawing=off padding_left=0 padding_right=0 updates=off \
  --add item gap.media.builtin right \
  --set gap.media.builtin drawing=off associated_display="$BUILTIN_DISPLAY_ID" width=6 \
    icon.drawing=off label.drawing=off background.drawing=off padding_left=0 padding_right=0 updates=off

# Een onzichtbare updater vraagt elke paar seconden de server en anders deze Mac.
sketchybar --add item media.refresher right \
  --set media.refresher \
    drawing=off \
    update_freq="$MEDIA_UPDATE_INTERVAL" \
    updates=on \
    script="$SKETCHYBAR_PLUGINS_DIR/media.sh" \
  --subscribe media.refresher \
    bar_wake_refresh
