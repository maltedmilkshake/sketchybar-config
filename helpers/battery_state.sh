#!/bin/bash
# Pure parser: power source and charging are distinct states (charged, or
# charging paused, on AC must not display the charging bolt).
battery_parse_state() {
  local info="$1"
  PERCENTAGE="$(printf '%s\n' "$info" | grep -Eo '[0-9]+%' | head -n 1 | tr -d '%')"
  [[ "$PERCENTAGE" =~ ^[0-9]+$ ]] || return 1
  ON_AC_POWER=false
  IS_CHARGING=false
  [[ "${info%%$'\n'*}" == *"AC Power"* ]] && ON_AC_POWER=true
  if [[ "$ON_AC_POWER" == true && "$info" == *'; charging;'* ]]; then
    IS_CHARGING=true
  fi
  VALUE_DRAWING=off
  if (( PERCENTAGE < 20 )); then
    VALUE_DRAWING=on
  fi
  return 0
}
