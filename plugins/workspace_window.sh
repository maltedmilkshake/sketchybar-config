#!/bin/bash
set -euo pipefail
export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin
wid="${1:-}"
[[ "$wid" =~ ^[0-9]+$ ]] || exit 2
[[ "${2:-}" =~ ^[1-7]$ ]] || exit 2
parent="workspace.window.${2:-}.$wid"
if [[ "${3:-}" == move ]]; then
  [[ "${4:-}" =~ ^[1-7]$ ]] || exit 2
  sketchybar --set "$parent" popup.drawing=off
  aerospace move-node-to-workspace --window-id "$wid" "${4}"
  sketchybar --trigger aerospace_workspace_change
elif [[ "${BUTTON:-left}" == right ]]; then
  source "$HOME/.config/sketchybar/settings/init.sh"
  sketchybar --remove '/workspace.move\..*/'
  sketchybar --set "$parent" popup.height=30 popup.blur_radius=30 \
    popup.background.color="$MENU_BG_COLOR" popup.background.border_width=1 \
    popup.background.border_color="$MENU_BORDER_COLOR" popup.background.corner_radius=14
  for target in 1 2 3 4 5 6 7; do
    sketchybar --add item "workspace.move.$target" "popup.$parent" \
      --set "workspace.move.$target" icon.drawing=off \
      "label=Verplaats naar workspace $target" "label.font=$FONT_TEXT:Regular:14" \
      label.padding_left=10 label.padding_right=10 padding_left=5 padding_right=5 \
      background.drawing=on background.color=0x00000000 background.height=26 background.corner_radius=8 \
      "script=/bin/bash $HOME/.config/sketchybar/plugins/menu_hover.sh" \
      "click_script=/bin/bash $HOME/.config/sketchybar/plugins/workspace_window.sh $wid ${2} move $target" \
      --subscribe "workspace.move.$target" mouse.entered mouse.exited mouse.exited.global
  done
  sketchybar --set "$parent" popup.drawing=on
else
  aerospace focus --window-id "$wid"
fi
