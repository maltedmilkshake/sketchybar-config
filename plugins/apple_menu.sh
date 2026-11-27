#!/bin/bash
# Apple logo popup: a small, generic menu. Add your own rows in items/workspaces.sh.
set -u

close() { sketchybar --set apple popup.drawing=off; }

case "${1:-toggle}" in
  toggle) sketchybar --set apple popup.drawing=toggle ;;
  settings) close; /usr/bin/open -a "System Settings" ;;
  activity) close; /usr/bin/open -a "Activity Monitor" ;;
  sleep) close; /usr/bin/pmset displaysleepnow ;;
esac
