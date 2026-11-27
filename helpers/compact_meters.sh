#!/bin/bash
# Keep the built-in display's expanding status controls clear of the notch.
compact_meter_add() {
  local name="$1" title="$2"
  sketchybar --add item "$name.mini" right --set "$name.mini" \
    drawing="$METERS_MINI_DRAWING" associated_display="$BUILTIN_DISPLAY_ID" \
    width=dynamic padding_left=0 padding_right=0 \
    icon="$title" icon.font="$FONT_WIDGET_NAME" icon.color="$MUTED_COLOR" \
    icon.width=dynamic icon.padding_left="$PILL_EDGE_PADDING" icon.padding_right=5 \
    label="–" label.font="$FONT_WIDGET_NAME" label.color="$TEXT_COLOR" \
    label.width=dynamic label.padding_left=0 label.padding_right="$PILL_EDGE_PADDING" \
    background.drawing=on background.color="$WIDGET_BG_COLOR" \
    background.height="$PILL_HEIGHT" background.corner_radius="$PILL_RADIUS" \
    updates=off click_script="open -a 'Activity Monitor'"
}
