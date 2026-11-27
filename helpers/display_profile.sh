#!/bin/bash

SKETCHYBAR_DISPLAY_PROFILE_FILE="${SKETCHYBAR_DISPLAY_PROFILE_FILE:-/tmp/sketchybar_display_profile_${UID}}"
SKETCHYBAR_DISPLAY_TARGETS_FILE="${SKETCHYBAR_DISPLAY_TARGETS_FILE:-/tmp/sketchybar_display_targets_${UID}}"

detect_sketchybar_display_profile() {
  local displays display_count hardware_model

  displays="$(sketchybar --query displays 2>/dev/null)"
  display_count="$(printf '%s' "$displays" | jq -r 'length' 2>/dev/null)"
  hardware_model="${BAR_HARDWARE_MODEL:-$(/usr/sbin/sysctl -n hw.model 2>/dev/null || true)}"

  # Een Mac mini met één scherm (vaak Screen Sharing) krijgt een eigen
  # profiel: geen notch en geen batterij.
  if [[ "$display_count" == "1" && "$hardware_model" == Macmini* ]]; then
    printf 'mini_virtual'
    return
  fi

  # Het MacBook-dualschermprofiel kan rekening houden met een ingebouwd
  # scherm dat direct onder het externe scherm staat. Moderne Apple-modellen
  # gebruiken generieke namen als Mac17,8; binnen deze twee-hostopstelling is
  # iedere niet-Mac-mini met meerdere displays een laptop.
  if [[ "$display_count" != "1" && "$hardware_model" != Macmini* ]]; then
    printf 'macbook_multi'
    return
  fi

  if [[ "$display_count" == "1" ]] &&
     system_profiler SPDisplaysDataType 2>/dev/null | awk '
       /Display Type:/ { built_in = ($0 ~ /Built-in/) }
       built_in && /Online: Yes/ { found = 1 }
       END { exit !found }
     '; then
    printf 'solo_builtin'
  else
    printf 'standard'
  fi
}

write_sketchybar_display_profile() {
  local profile="$1"
  local temporary_file="${SKETCHYBAR_DISPLAY_PROFILE_FILE}.$$"

  printf '%s\n' "$profile" > "$temporary_file"
  mv "$temporary_file" "$SKETCHYBAR_DISPLAY_PROFILE_FILE"
}

# SketchyBar en AeroSpace nummeren schermen elk op hun eigen manier: SketchyBar
# volgt de macOS-arrangement (hoofdscherm eerst), AeroSpace sorteert op positie.
# Met de LG boven het ingebouwde scherm kwamen ze op 11-11 omgekeerd uit en
# stonden de volle widgets in de notch. Bepaal de rol daarom per SketchyBar-
# display zelf: CoreGraphics zegt per DirectDisplayID of het ingebouwd is.
builtin_direct_display_ids() {
  osascript -l JavaScript -e '
    ObjC.import("AppKit"); ObjC.import("CoreGraphics");
    var screens = $.NSScreen.screens, ids = [];
    for (var i = 0; i < screens.count; i++) {
      var id = ObjC.unwrap(screens.objectAtIndex(i).deviceDescription.objectForKey("NSScreenNumber"));
      if ($.CGDisplayIsBuiltin(id)) ids.push(id);
    }
    ids.join(" ")' 2>/dev/null
}

# Geeft "<ingebouwd> <extern>" als SketchyBar-arrangement-id's (0 = geen).
# Faalt (exit 1) als de schermen niet te lezen zijn.
detect_sketchybar_display_roles() {
  local displays builtin_ids
  displays="$(sketchybar --query displays 2>/dev/null)"
  printf '%s' "$displays" | jq -e 'type == "array" and length > 0' >/dev/null 2>&1 || return 1
  builtin_ids="$(builtin_direct_display_ids)" || return 1
  printf '%s' "$displays" | jq -r --arg builtin " ${builtin_ids} " '
    def is_builtin: (.DirectDisplayID | tostring) as $id | ($builtin | contains(" " + $id + " "));
    ([.[] | select(is_builtin)][0]."arrangement-id" // 0) as $b
    | ([.[] | select(is_builtin | not)][0]."arrangement-id" // 0) as $e
    | "\($b) \($e)"' 2>/dev/null
}

# Oude route, alleen als terugval wanneer CoreGraphics niets geeft.
aerospace_display_roles() {
  local monitors
  monitors="$(aerospace list-monitors --json 2>/dev/null)"
  printf '%s' "$monitors" | jq -r '
    ([.[] | select(."monitor-name" | test("Built-in"; "i"))][0]."monitor-id" // 0) as $b
    | ([.[] | select(."monitor-name" | test("Built-in"; "i") | not)][0]."monitor-id" // 0) as $e
    | "\($b) \($e)"' 2>/dev/null
}

sketchybar_display_roles() {
  local roles
  roles="$(detect_sketchybar_display_roles)"
  [[ "$roles" =~ ^[0-9]+\ [0-9]+$ ]] || roles="$(aerospace_display_roles)"
  [[ "$roles" =~ ^[0-9]+\ [0-9]+$ ]] || roles="0 0"
  printf '%s\n' "$roles"
}

write_sketchybar_display_targets() {
  local built_in_id="${1:-}" external_id="${2:-}" temporary_file

  if [[ -z "$built_in_id" && -z "$external_id" ]]; then
    read -r built_in_id external_id <<< "$(sketchybar_display_roles)"
  fi

  # Bij een korte hapering blijft het soloprofiel bruikbaar.
  if [[ "${built_in_id:-0}" == 0 && "$SKETCHYBAR_DISPLAY_PROFILE" == "solo_builtin" ]]; then
    built_in_id=1
  fi

  temporary_file="${SKETCHYBAR_DISPLAY_TARGETS_FILE}.$$"
  printf '%s\n' \
    "builtin_display_id=${built_in_id:-0}" \
    "external_display_id=${external_id:-0}" > "$temporary_file"
  mv "$temporary_file" "$SKETCHYBAR_DISPLAY_TARGETS_FILE"
}

detect_sketchybar_display_state() {
  local profile built_in_id external_id
  profile="$(detect_sketchybar_display_profile)"
  read -r built_in_id external_id <<< "$(sketchybar_display_roles)"
  [[ "$built_in_id" =~ ^[0-9]+$ ]] || built_in_id=0
  [[ "$external_id" =~ ^[0-9]+$ ]] || external_id=0
  if [[ "$profile" == "solo_builtin" && "$built_in_id" == 0 ]]; then
    built_in_id=1
  fi
  printf '%s\t%s\t%s\n' "$profile" "$built_in_id" "$external_id"
}

current_sketchybar_display_state() {
  local profile="standard" built_in_id=0 external_id=0
  [[ -r "$SKETCHYBAR_DISPLAY_PROFILE_FILE" ]] &&
    read -r profile < "$SKETCHYBAR_DISPLAY_PROFILE_FILE"
  if [[ -r "$SKETCHYBAR_DISPLAY_TARGETS_FILE" ]]; then
    built_in_id="$(awk -F= '$1 == "builtin_display_id" {print $2; exit}' "$SKETCHYBAR_DISPLAY_TARGETS_FILE")"
    external_id="$(awk -F= '$1 == "external_display_id" {print $2; exit}' "$SKETCHYBAR_DISPLAY_TARGETS_FILE")"
  fi
  [[ "$built_in_id" =~ ^[0-9]+$ ]] || built_in_id=0
  [[ "$external_id" =~ ^[0-9]+$ ]] || external_id=0
  printf '%s\t%s\t%s\n' "$profile" "$built_in_id" "$external_id"
}
