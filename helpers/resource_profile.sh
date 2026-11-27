#!/bin/bash

# Vereist:
# source "$CONFIG_DIR/settings/init.sh"

source "$(dirname "${BASH_SOURCE[0]}")/slot.sh"

RESOURCE_PROFILE_STATE_FILE="/tmp/sketchybar_resource_profile_${UID}"
RESOURCE_PROFILE_LOCK_DIR="/tmp/sketchybar_resource_profile_${UID}.lock"

resource_profile_read_state() {
  ENERGY_MODE="off"
  PRESSURE_MODE="normal"
  HIGH_SINCE=0
  CRITICAL_SINCE=0
  LOW_SINCE=0
  APPLIED_SIGNATURE=""

  [[ -r "$RESOURCE_PROFILE_STATE_FILE" ]] || return 0

  while IFS='=' read -r key value; do
    case "$key" in
      energy_mode) ENERGY_MODE="$value" ;;
      pressure_mode) PRESSURE_MODE="$value" ;;
      high_since) HIGH_SINCE="$value" ;;
      critical_since) CRITICAL_SINCE="$value" ;;
      low_since) LOW_SINCE="$value" ;;
      applied_signature) APPLIED_SIGNATURE="$value" ;;
    esac
  done < "$RESOURCE_PROFILE_STATE_FILE"

  [[ "$ENERGY_MODE" == "on" ]] || ENERGY_MODE="off"
  case "$PRESSURE_MODE" in
    normal|reduced|critical) ;;
    *) PRESSURE_MODE="normal" ;;
  esac

  [[ "$HIGH_SINCE" =~ ^[0-9]+$ ]] || HIGH_SINCE=0
  [[ "$CRITICAL_SINCE" =~ ^[0-9]+$ ]] || CRITICAL_SINCE=0
  [[ "$LOW_SINCE" =~ ^[0-9]+$ ]] || LOW_SINCE=0
}

resource_profile_write_state() {
  local temporary_file="${RESOURCE_PROFILE_STATE_FILE}.$$"

  printf '%s\n' \
    "energy_mode=$ENERGY_MODE" \
    "pressure_mode=$PRESSURE_MODE" \
    "high_since=$HIGH_SINCE" \
    "critical_since=$CRITICAL_SINCE" \
    "low_since=$LOW_SINCE" \
    "applied_signature=$APPLIED_SIGNATURE" > "$temporary_file"

  mv "$temporary_file" "$RESOURCE_PROFILE_STATE_FILE"
}

resource_profile_max() {
  if (( $1 > $2 )); then
    printf '%s' "$1"
  else
    printf '%s' "$2"
  fi
}

resource_profile_apply() {
  local cpu_interval="$CPU_UPDATE_INTERVAL"
  local memory_interval="$MEMORY_UPDATE_INTERVAL"
  local network_interval="$NETWORK_UPDATE_INTERVAL"
  local workspace_interval="$WORKSPACE_UPDATE_INTERVAL"
  local volume_interval="$VOLUME_UPDATE_INTERVAL"
  local battery_interval="$BATTERY_UPDATE_INTERVAL"
  local clock_interval="$CLOCK_UPDATE_INTERVAL"
  local weather_interval="$WEATHER_UPDATE_INTERVAL"
  local memory_updates="when_shown"
  local network_updates="when_shown"
  local workspace_updates="when_shown"
  local weather_updates="when_shown"
  local signature

  if [[ "$ENERGY_MODE" == "on" ]]; then
    cpu_interval="$ENERGY_CPU_UPDATE_INTERVAL"
    memory_interval="$ENERGY_MEMORY_UPDATE_INTERVAL"
    network_interval="$ENERGY_NETWORK_UPDATE_INTERVAL"
    workspace_interval="$ENERGY_WORKSPACE_UPDATE_INTERVAL"
    volume_interval="$ENERGY_VOLUME_UPDATE_INTERVAL"
    battery_interval="$ENERGY_BATTERY_UPDATE_INTERVAL"
    clock_interval="$ENERGY_CLOCK_UPDATE_INTERVAL"
    weather_interval="$ENERGY_WEATHER_UPDATE_INTERVAL"
  fi

  case "$PRESSURE_MODE" in
    reduced)
      memory_interval="$(resource_profile_max "$memory_interval" "$PRESSURE_MEMORY_UPDATE_INTERVAL")"
      network_interval="$(resource_profile_max "$network_interval" "$PRESSURE_NETWORK_UPDATE_INTERVAL")"
      workspace_interval="$(resource_profile_max "$workspace_interval" "$PRESSURE_WORKSPACE_UPDATE_INTERVAL")"
      weather_interval="$(resource_profile_max "$weather_interval" "$PRESSURE_WEATHER_UPDATE_INTERVAL")"
      ;;

    critical)
      memory_interval="$(resource_profile_max "$memory_interval" "$CRITICAL_MEMORY_UPDATE_INTERVAL")"
      network_interval="$(resource_profile_max "$network_interval" "$CRITICAL_NETWORK_UPDATE_INTERVAL")"
      workspace_updates="off"
      weather_updates="off"
      ;;
  esac

  signature="${ENERGY_MODE}:${PRESSURE_MODE}:${cpu_interval}:${memory_interval}:${network_interval}:${workspace_interval}:${volume_interval}:${battery_interval}:${clock_interval}:${weather_interval}:${workspace_updates}:${weather_updates}"
  if [[ "$signature" == "$APPLIED_SIGNATURE" ]]; then
    return 0
  fi

  if [[ "${RESOURCE_PROFILE_DRY_RUN:-off}" != "on" ]]; then
    sketchybar \
      --set cpu.value update_freq="$cpu_interval" updates=on \
      --set memory.value update_freq="$memory_interval" updates=on \
      --set network.refresher update_freq="$network_interval" updates=on \
      --set workspace.refresher update_freq="$workspace_interval" updates="$workspace_updates" \
      --set volume.icon update_freq="$volume_interval" updates=on \
      --set battery.icon update_freq="$battery_interval" updates=when_shown \
      --set clock.time update_freq="$clock_interval" updates=when_shown \
      --set weather.value update_freq="$weather_interval" updates="$weather_updates"
  fi

  APPLIED_SIGNATURE="$signature"
  resource_profile_write_state
}

resource_profile_detect_energy_mode() {
  local battery_info="$1"
  local percentage=""

  if [[ "$battery_info" =~ ([0-9]+)% ]]; then
    percentage="${BASH_REMATCH[1]}"
  fi

  if [[ "$battery_info" == *"Battery Power"* ]] &&
     [[ -n "$percentage" ]] &&
     (( percentage < ENERGY_PROFILE_BATTERY_THRESHOLD )); then
    printf 'on'
  else
    printf 'off'
  fi
}

resource_profile_refresh_energy() (
  local battery_info="${1:-}"
  local force_apply="${2:-off}"
  local detected_mode

  bar_slot_take "$RESOURCE_PROFILE_LOCK_DIR" 60 || exit 0
  trap 'rmdir "$RESOURCE_PROFILE_LOCK_DIR" 2>/dev/null' EXIT

  resource_profile_read_state
  if [[ "$force_apply" == "force" ]]; then
    APPLIED_SIGNATURE=""
  fi
  [[ -n "$battery_info" ]] || battery_info="$(pmset -g batt 2>/dev/null)"
  detected_mode="$(resource_profile_detect_energy_mode "$battery_info")"

  if [[ "$detected_mode" != "$ENERGY_MODE" ]]; then
    ENERGY_MODE="$detected_mode"
    APPLIED_SIGNATURE=""
  fi

  resource_profile_apply
)

resource_profile_observe_cpu() (
  local cpu_percent="$1"
  local now

  [[ "$cpu_percent" =~ ^[0-9]+$ ]] || exit 0

  bar_slot_take "$RESOURCE_PROFILE_LOCK_DIR" 60 || exit 0
  trap 'rmdir "$RESOURCE_PROFILE_LOCK_DIR" 2>/dev/null' EXIT

  resource_profile_read_state
  now="$(date +%s)"

  if (( cpu_percent >= CPU_PRESSURE_CRITICAL_PERCENT )); then
    (( HIGH_SINCE > 0 )) || HIGH_SINCE="$now"
    (( CRITICAL_SINCE > 0 )) || CRITICAL_SINCE="$now"
    LOW_SINCE=0

    if (( now - CRITICAL_SINCE >= CPU_PRESSURE_CRITICAL_SECONDS )); then
      PRESSURE_MODE="critical"
    elif (( now - HIGH_SINCE >= CPU_PRESSURE_REDUCED_SECONDS )) &&
         [[ "$PRESSURE_MODE" == "normal" ]]; then
      PRESSURE_MODE="reduced"
    fi

  elif (( cpu_percent >= CPU_PRESSURE_REDUCED_PERCENT )); then
    (( HIGH_SINCE > 0 )) || HIGH_SINCE="$now"
    CRITICAL_SINCE=0
    LOW_SINCE=0

    if (( now - HIGH_SINCE >= CPU_PRESSURE_REDUCED_SECONDS )) &&
       [[ "$PRESSURE_MODE" == "normal" ]]; then
      PRESSURE_MODE="reduced"
    fi

  elif (( cpu_percent < CPU_PRESSURE_RECOVERY_PERCENT )); then
    HIGH_SINCE=0
    CRITICAL_SINCE=0
    (( LOW_SINCE > 0 )) || LOW_SINCE="$now"

    if [[ "$PRESSURE_MODE" != "normal" ]] &&
       (( now - LOW_SINCE >= CPU_PRESSURE_RECOVERY_SECONDS )); then
      PRESSURE_MODE="normal"
    fi

  else
    HIGH_SINCE=0
    CRITICAL_SINCE=0
    LOW_SINCE=0
  fi

  resource_profile_apply
)
