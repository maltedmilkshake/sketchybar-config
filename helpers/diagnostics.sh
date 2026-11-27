#!/bin/bash

# Privacyveilige, rustige diagnose voor lifecycle-herstel. Alleen
# categorieen, tellers, statussen en tijdstippen worden opgeslagen.

source "$(dirname "${BASH_SOURCE[0]}")/slot.sh"

BAR_DIAGNOSTICS_FILE="${BAR_DIAGNOSTICS_FILE:-$HOME/.config/sketchybar-state/diagnostics.json}"
BAR_DIAGNOSTICS_LOCK="${BAR_DIAGNOSTICS_LOCK:-/tmp/sketchybar_diagnostics_lock_${UID}}"

bar_diagnostics_prepare() {
  mkdir -p "$(dirname "$BAR_DIAGNOSTICS_FILE")"
}

bar_diagnostics_increment() {
  local key="$1" now="${2:-$(date +%s)}" temporary_file
  [[ "$key" =~ ^[a-z_]+$ ]] || return 0
  bar_slot_take "$BAR_DIAGNOSTICS_LOCK" 60 || return 0
  bar_diagnostics_prepare
  temporary_file="${BAR_DIAGNOSTICS_FILE}.$$"
  if [[ -r "$BAR_DIAGNOSTICS_FILE" ]] &&
     jq -e 'type == "object"' "$BAR_DIAGNOSTICS_FILE" >/dev/null 2>&1; then
    jq --arg key "$key" --argjson now "$now" '
      .counters[$key] = ((.counters[$key] // 0) + 1)
      | .updated_at_epoch = $now
      | if ($key == "profile_changes" or $key == "wake_events" or
            $key == "display_unstable")
        then .recent = (((.recent // []) + [{at: $now, event: $key}]) | .[-40:])
        else . end
    ' "$BAR_DIAGNOSTICS_FILE" > "$temporary_file"
  else
    jq -n --arg key "$key" --argjson now "$now" '
      {counters: {($key): 1}, updated_at_epoch: $now}
    ' > "$temporary_file"
  fi
  mv "$temporary_file" "$BAR_DIAGNOSTICS_FILE"
  rmdir "$BAR_DIAGNOSTICS_LOCK" 2>/dev/null || true
}
