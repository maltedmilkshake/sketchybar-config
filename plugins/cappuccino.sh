#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"
source "$CONFIG_DIR/helpers/cappuccino_motion.sh"
CAPPUCCINO_APPEARANCE_FILE="/tmp/sketchybar_cappuccino_appearance_${UID}"

STATE_FILE="/tmp/sketchybar_cappuccino_${UID}.state"
NOW="$(date +%s)"
STATE_HOURS=0
STATE_PID=0
STATE_EXPIRES=0

is_caffeinate_pid() {
  local pid="$1" process_name
  (( pid > 0 )) || return 1
  kill -0 "$pid" 2>/dev/null || return 1
  process_name="$(ps -p "$pid" -o comm= 2>/dev/null)"
  [[ "$process_name" == "caffeinate" || "$process_name" == */caffeinate ]]
}

read_state() {
  if [[ -r "$STATE_FILE" ]]; then
    read -r STATE_HOURS STATE_PID STATE_EXPIRES < "$STATE_FILE"
  fi

  [[ "$STATE_HOURS" =~ ^(2|4)$ ]] || STATE_HOURS=0
  [[ "$STATE_PID" =~ ^[0-9]+$ ]] || STATE_PID=0
  [[ "$STATE_EXPIRES" =~ ^[0-9]+$ ]] || STATE_EXPIRES=0

  if (( STATE_HOURS == 0 || STATE_PID == 0 || STATE_EXPIRES <= NOW )) ||
     ! is_caffeinate_pid "$STATE_PID"; then
    STATE_HOURS=0
    STATE_PID=0
    STATE_EXPIRES=0
    rm -f "$STATE_FILE"
  fi
}

stop_cappuccino() {
  if is_caffeinate_pid "$STATE_PID"; then
    kill "$STATE_PID" 2>/dev/null || true
  fi
  rm -f "$STATE_FILE"
  STATE_HOURS=0
  STATE_PID=0
  STATE_EXPIRES=0
}

start_cappuccino() {
  local hours="$1" seconds temporary_file

  stop_cappuccino
  seconds="$((hours * 3600))"
  # Keep the display, system and user session active for the selected period.
  # `-i` alone only prevents idle system sleep; `-d` and `-u` also prevent
  # display idle and the screen saver from taking over.
  /usr/bin/caffeinate -d -i -u -t "$seconds" >/dev/null 2>&1 &
  STATE_PID="$!"
  STATE_HOURS="$hours"
  STATE_EXPIRES="$((NOW + seconds))"
  temporary_file="${STATE_FILE}.$$"
  printf '%s %s %s\n' "$STATE_HOURS" "$STATE_PID" "$STATE_EXPIRES" > "$temporary_file"
  mv "$temporary_file" "$STATE_FILE"
}

render_state() {
  cappuccino_render "$STATE_HOURS"
}

read_state

if [[ "${1:-}" == "toggle" ]]; then
  case "$STATE_HOURS" in
    0) start_cappuccino 2 ;;
    2) start_cappuccino 4 ;;
    4) stop_cappuccino ;;
  esac
fi

render_state
