#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/widget.sh"

CALENDAR_COMMAND="/bin/bash '$SKETCHYBAR_PLUGINS_DIR/open-calendar.sh'"

# --------------------------------------------------
# Datum
# --------------------------------------------------

sketchybar --add item clock.date right \
  --set clock.date \
    width=dynamic \
    icon="---" \
    icon.font="$FONT_CLOCK_DATE" \
    icon.color="$CLOCK_DATE_COLOR" \
    icon.padding_left="$PILL_EDGE_PADDING" \
    icon.padding_right=8 \
    label="-- -- ---" \
    label.font="$FONT_CLOCK_DATE" \
    label.color="$CLOCK_DATE_COLOR" \
    label.width=dynamic \
    label.align=left \
    label.padding_left=3 \
    label.padding_right="$PILL_EDGE_PADDING" \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$CALENDAR_COMMAND"

# --------------------------------------------------
# Tijd
# --------------------------------------------------

sketchybar --add item clock.time right \
  --set clock.time \
    width="$CLOCK_TIME_WIDTH" \
    icon.drawing=off \
    label="--:--" \
    label.font="$FONT_CLOCK_TIME" \
    label.color="$CLOCK_TIME_COLOR" \
    label.width="$CLOCK_TIME_WIDTH" \
    label.align=center \
    label.padding_left=0 \
    label.padding_right=0 \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    update_freq="$CLOCK_UPDATE_INTERVAL" \
    updates=when_shown \
    script="$SKETCHYBAR_PLUGINS_DIR/clock.sh" \
    click_script="$CALENDAR_COMMAND" \
  --subscribe clock.time \
    bar_wake_refresh \
    space_change

# --------------------------------------------------
# Capsule
# --------------------------------------------------

widget_add_pill clock.date.pill clock.date
widget_add_pill clock.time.pill clock.time
widget_add_gap clock.internal right 6
widget_add_gap clock right "$CLOCK_WEATHER_GAP"
