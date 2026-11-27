#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/helpers/display_profile.sh"
source "$CONFIG_DIR/helpers/diagnostics.sh"
source "$CONFIG_DIR/helpers/slot.sh"

NOW="${BAR_NOW_EPOCH:-$(date +%s)}"
bar_diagnostics_increment display_events "$NOW"

LOCK_DIR="${BAR_DISPLAY_PROFILE_LOCK_DIR:-/tmp/sketchybar_display_profile_lock_${UID}}"
if ! bar_slot_take "$LOCK_DIR" 120; then
  bar_diagnostics_increment display_duplicates_suppressed "$NOW"
  exit 0
fi
trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT

display_change_is_suppressed() {
  local suppress_file="$HOME/.config/sketchybar-state/display-change-suppressed-until"
  local suppressed_until=0
  [[ -r "$suppress_file" ]] && read -r suppressed_until < "$suppress_file"
  [[ "$suppressed_until" =~ ^[0-9]+$ ]] && (( $(date +%s) < suppressed_until ))
}

# Het bewust tonen/verbergen van de native menubalk verandert tijdelijk de
# bruikbare schermhoogte en veroorzaakt óók een display_change. Dat is geen
# echt schermprofiel en mag SketchyBar daarom niet herladen.
if [[ -f "$HOME/.config/sketchybar-state/apple-menu-mode" ]] || display_change_is_suppressed; then
  bar_diagnostics_increment display_duplicates_suppressed "$NOW"
  exit 0
fi

# macOS publiceert tijdens aansluiten en loskoppelen een paar tijdelijke
# schermindelingen. Wacht op twee gelijke metingen.
sleep "${BAR_DISPLAY_DEBOUNCE_SECONDS:-2}"

# Een event kan vlak vóór de handmatige wissel zijn gestart. Controleer na
# de debounce daarom opnieuw voordat het schermprofiel wordt berekend.
if [[ -f "$HOME/.config/sketchybar-state/apple-menu-mode" ]] || display_change_is_suppressed; then
  bar_diagnostics_increment display_duplicates_suppressed "$NOW"
  exit 0
fi

detected_state="$(detect_sketchybar_display_state)"
sleep "${BAR_DISPLAY_CONFIRM_SECONDS:-1}"
confirmed_state="$(detect_sketchybar_display_state)"
if [[ "$detected_state" != "$confirmed_state" ]]; then
  bar_diagnostics_increment display_unstable "$NOW"
  exit 0
fi

if [[ "$confirmed_state" == "$(current_sketchybar_display_state)" ]]; then
  bar_diagnostics_increment display_noops "$NOW"
  exit 0
fi

IFS=$'\t' read -r confirmed_profile built_in_id external_id <<< "$confirmed_state"
"$CONFIG_DIR/helpers/apply_display_profile.sh" \
  "$confirmed_profile" "$built_in_id" "$external_id"
bar_diagnostics_increment profile_changes "$NOW"
