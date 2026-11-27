#!/bin/bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/settings/init.sh"

[[ "${BAR_GRADIENT_ENABLED:-off}" == "on" ]] || exit 0
pgrep -x bar-gradient >/dev/null && exit 0

# Screen Sharing can terminate the detached helper while SketchyBar remains
# hidden. Restore visibility first, then restart only the missing helper.
sketchybar --bar hidden=off y_offset=0
"$CONFIG_DIR/native/BarGradient/scripts/sync.sh"
