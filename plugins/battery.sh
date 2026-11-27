#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"
source "$CONFIG_DIR/icons.sh"
source "$SKETCHYBAR_HELPERS_DIR/resource_profile.sh"
source "$SKETCHYBAR_HELPERS_DIR/battery_state.sh"
source "$SKETCHYBAR_HELPERS_DIR/battery_motion.sh"

[[ "$BATTERY_WIDGET_DRAWING" == off ]] && exit 0
HOVER_FILE="/tmp/sketchybar_battery_hover_${UID}"
case "${SENDER:-}" in
  mouse.entered) printf 'on\n' > "$HOVER_FILE" ;;
  mouse.exited|mouse.exited.global) printf 'off\n' > "$HOVER_FILE" ;;
esac
source "$SKETCHYBAR_HELPERS_DIR/slot.sh"
LOCK_DIR="/tmp/sketchybar_battery_update_${UID}.lock"
LOCKED=off
for attempt in {1..40}; do
  if bar_slot_take "$LOCK_DIR" 300; then LOCKED=on; break; fi
  sleep 0.05
done
[[ "$LOCKED" == on ]] || exit 0
trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT

BATTERY_INFO="$(pmset -g batt 2>/dev/null)"

battery_parse_state "$BATTERY_INFO" || exit 0

# Wissel het energieprofiel alleen bij echte batterijvoeding onder de grens.
# De al uitgelezen pmset-uitvoer wordt hergebruikt om een extra query te vermijden.
resource_profile_refresh_energy "$BATTERY_INFO"

# --------------------------------------------------
# Icoon en kleur
# --------------------------------------------------

BACKGROUND_COLOR="$WIDGET_BG_COLOR"
# Green bolt denotes external power, including full/paused charging.
if [[ "$ON_AC_POWER" == true ]]; then
  ICON="$ICON_BATTERY_CHARGING"
  ICON_COLOR="$BATTERY_CHARGING_COLOR"

elif (( PERCENTAGE <= 10 )); then
  ICON="$ICON_BATTERY_0"
  ICON_COLOR="$BATTERY_CRITICAL_COLOR"
  BACKGROUND_COLOR="$BATTERY_CRITICAL_BACKGROUND"

elif (( PERCENTAGE < 20 )); then
  ICON="$ICON_BATTERY_0"
  ICON_COLOR="$BATTERY_WARNING_COLOR"
  BACKGROUND_COLOR="$BATTERY_WARNING_BACKGROUND"

elif (( PERCENTAGE <= 40 )); then
  ICON="$ICON_BATTERY_25"
  ICON_COLOR="$BATTERY_ICON_COLOR"

elif (( PERCENTAGE <= 60 )); then
  ICON="$ICON_BATTERY_50"
  ICON_COLOR="$BATTERY_ICON_COLOR"

elif (( PERCENTAGE <= 80 )); then
  ICON="$ICON_BATTERY_75"
  ICON_COLOR="$BATTERY_ICON_COLOR"

else
  ICON="$ICON_BATTERY_100"
  ICON_COLOR="$BATTERY_ICON_COLOR"
fi

[[ "$(cat "$HOVER_FILE" 2>/dev/null)" == on ]] && VALUE_DRAWING=on
battery_render "$VALUE_DRAWING" "$PERCENTAGE" "$ICON" "$ICON_COLOR" "$BACKGROUND_COLOR"
