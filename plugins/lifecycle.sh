#!/bin/bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
# Visibility is urgent and idempotent; never wait for refresh deduplication.
# Avoid a full reload or recompiling helpers just to reveal existing widgets.
sketchybar --bar hidden=off y_offset=0
source "$CONFIG_DIR/helpers/diagnostics.sh"
source "$CONFIG_DIR/helpers/slot.sh"

WAKE_STATE_FILE="${BAR_WAKE_STATE_FILE:-/tmp/sketchybar_wake_state_${UID}}"
WAKE_LOCK_DIR="${BAR_WAKE_LOCK_DIR:-/tmp/sketchybar_wake_lock_${UID}}"
WAKE_DEBOUNCE_SECONDS="${BAR_WAKE_DEBOUNCE_SECONDS:-5}"
NOW="${BAR_NOW_EPOCH:-$(date +%s)}"

bar_slot_take "$WAKE_LOCK_DIR" 120 || {
  bar_diagnostics_increment wake_duplicates_suppressed "$NOW"
  exit 0
}
trap 'rmdir "$WAKE_LOCK_DIR" 2>/dev/null || true' EXIT

LAST_WAKE=0
[[ -r "$WAKE_STATE_FILE" ]] && read -r LAST_WAKE < "$WAKE_STATE_FILE"
[[ "$LAST_WAKE" =~ ^[0-9]+$ ]] || LAST_WAKE=0

if (( NOW - LAST_WAKE < WAKE_DEBOUNCE_SECONDS )); then
  bar_diagnostics_increment wake_duplicates_suppressed "$NOW"
  exit 0
fi

printf '%s\n' "$NOW" > "${WAKE_STATE_FILE}.$$"
mv "${WAKE_STATE_FILE}.$$" "$WAKE_STATE_FILE"
bar_diagnostics_increment wake_events "$NOW"

# Een lifecycle-handler publiceert nooit opnieuw system_woke. Dit gerichte
# event ververst alleen widgets die na wake een externe bron opnieuw lezen.
sketchybar --trigger bar_wake_refresh
