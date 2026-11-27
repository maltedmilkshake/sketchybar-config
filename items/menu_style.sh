#!/bin/bash
# Apply after all menu items exist. Does not replace their click actions.
for parent in apple; do
  sketchybar --set "$parent" popup.height=30 popup.blur_radius=30 \
    popup.background.color="$MENU_BG_COLOR" popup.background.border_width=1 \
    popup.background.border_color="$MENU_BORDER_COLOR" \
    popup.background.corner_radius=14 popup.background.shadow.drawing=on
done

for row in apple.settings apple.activity apple.sleep; do
  sketchybar --set "$row" \
    icon.font="$FONT_SYMBOL:Regular:14" label.font="$FONT_TEXT:Regular:14" \
    icon.padding_left=10 icon.padding_right=8 label.padding_left=0 \
    label.padding_right=14 padding_left=5 padding_right=5 \
    background.drawing=on background.color=0x00000000 \
    background.height=26 background.corner_radius=8
  sketchybar --set "$row" icon.color="$TEXT_COLOR" label.color="$TEXT_COLOR" \
    script="/bin/bash $SKETCHYBAR_PLUGINS_DIR/menu_hover.sh" \
    --subscribe "$row" mouse.entered mouse.exited mouse.exited.global
done
