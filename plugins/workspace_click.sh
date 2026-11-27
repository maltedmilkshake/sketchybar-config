#!/bin/bash
# Left click: switch to the workspace. Right click: move the focused window there.
set -euo pipefail
export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin
sid="${1:-}"
[[ "$sid" =~ ^[1-7]$ ]] || exit 2
if [[ "${BUTTON:-left}" == right ]]; then
  aerospace move-node-to-workspace "$sid"
  sketchybar --trigger aerospace_workspace_change
else
  aerospace workspace "$sid"
fi
