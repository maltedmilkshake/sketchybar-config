#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"

STATE_FILE="${BAR_NETWORK_STATE_FILE:-/tmp/sketchybar_network_state}"
# Laatste richting:niveau; een puls alleen als die verandert.
LEVEL_FILE="${BAR_NETWORK_LEVEL_FILE:-/tmp/sketchybar_network_level_${UID}}"

# Praktische maxima van de verbinding, in bytes per seconde.
MAX_DOWNLOAD_BPS="$NETWORK_MAX_DOWNLOAD_BPS"
MAX_UPLOAD_BPS="$NETWORK_MAX_UPLOAD_BPS"

# --------------------------------------------------
# Actieve netwerkinterface
# --------------------------------------------------

INTERFACE="$(
  route -n get default 2>/dev/null |
    awk '/interface:/ {
      print $2
      exit
    }'
)"

if [[ -z "$INTERFACE" ]]; then
  sketchybar --set network.led \
      icon="○" \
      icon.color="$NETWORK_OFFLINE_COLOR" \
    --set network.mini \
      icon="○" \
      icon.color="$NETWORK_OFFLINE_COLOR" \
    --set network.download \
      label="Off" \
    --set network.upload \
      label=""

  rm -f "$STATE_FILE"
  exit 0
fi

# --------------------------------------------------
# Cumulatieve netwerkcounters
# --------------------------------------------------

STATS="$(
  netstat -bI "$INTERFACE" 2>/dev/null |
    awk 'NR == 2 {
      print $7, $10
      exit
    }'
)"

RX_BYTES="${STATS%% *}"
TX_BYTES="${STATS##* }"
NOW="$(date +%s)"

if [[ -z "$RX_BYTES" || -z "$TX_BYTES" ]]; then
  rm -f "$STATE_FILE"
  exit 0
fi

# Eerste meting is alleen het referentiepunt.
if [[ ! -f "$STATE_FILE" ]]; then
  printf '%s %s %s %s\n' \
    "$INTERFACE" "$RX_BYTES" "$TX_BYTES" "$NOW" > "$STATE_FILE"

  sketchybar --set network.led \
      icon="●" \
      icon.color="$NETWORK_IDLE_COLOR" \
    --set network.mini \
      icon="●" \
      icon.color="$NETWORK_IDLE_COLOR" \
    --set network.download \
      label="–" \
    --set network.upload \
      label="–"

  exit 0
fi

read -r OLD_INTERFACE OLD_RX OLD_TX OLD_TIME < "$STATE_FILE"

# Reset na wisselen tussen wifi, ethernet of VPN.
if [[ "$INTERFACE" != "$OLD_INTERFACE" ]]; then
  printf '%s %s %s %s\n' \
    "$INTERFACE" "$RX_BYTES" "$TX_BYTES" "$NOW" > "$STATE_FILE"

  sketchybar --set network.led \
      icon="●" \
      icon.color="$NETWORK_IDLE_COLOR" \
    --set network.mini \
      icon="●" \
      icon.color="$NETWORK_IDLE_COLOR" \
    --set network.download \
      label="–" \
    --set network.upload \
      label="–"

  exit 0
fi

# --------------------------------------------------
# Actuele snelheden
# --------------------------------------------------

ELAPSED=$((NOW - OLD_TIME))
(( ELAPSED < 1 )) && ELAPSED=1

RX_RATE=$(((RX_BYTES - OLD_RX) / ELAPSED))
TX_RATE=$(((TX_BYTES - OLD_TX) / ELAPSED))

(( RX_RATE < 0 )) && RX_RATE=0
(( TX_RATE < 0 )) && TX_RATE=0

TOTAL_RATE=$((RX_RATE + TX_RATE))

# --------------------------------------------------
# Compacte formattering
# --------------------------------------------------

format_rate() {
  local bytes="$1"

  if (( bytes >= 10485760 )); then
    awk -v value="$bytes" \
      'BEGIN { printf "%.0fM", value / 1048576 }'

  elif (( bytes >= 1048576 )); then
    awk -v value="$bytes" \
      'BEGIN { printf "%.1fM", value / 1048576 }'

  elif (( bytes >= 1024 )); then
    awk -v value="$bytes" \
      'BEGIN { printf "%.0fK", value / 1024 }'

  else
    printf '–'
  fi
}

DOWNLOAD="$(format_rate "$RX_RATE")"
UPLOAD="$(format_rate "$TX_RATE")"

# --------------------------------------------------
# Richting bepalen
#
# Een richting moet minstens 50% sterker zijn om als
# dominant te gelden. Anders is het bidirectioneel.
# --------------------------------------------------

if (( TOTAL_RATE < NETWORK_IDLE_THRESHOLD_BPS )); then
  DIRECTION="idle"

elif (( RX_RATE * 2 > TX_RATE * 3 )); then
  DIRECTION="download"

elif (( TX_RATE * 2 > RX_RATE * 3 )); then
  DIRECTION="upload"

else
  DIRECTION="both"
fi

# --------------------------------------------------
# Relatieve hoeveelheid verkeer
# --------------------------------------------------

INTENSITY="$(
  awk \
    -v rx="$RX_RATE" \
    -v tx="$TX_RATE" \
    -v max_rx="$MAX_DOWNLOAD_BPS" \
    -v max_tx="$MAX_UPLOAD_BPS" '
      BEGIN {
        rx_ratio = rx / max_rx
        tx_ratio = tx / max_tx

        intensity = rx_ratio
        if (tx_ratio > intensity) intensity = tx_ratio

        if (intensity < 0) intensity = 0
        if (intensity > 1) intensity = 1

        printf "%.3f", intensity
      }
    '
)"

INTENSITY_LEVEL="$(
  awk -v intensity="$INTENSITY" '
    BEGIN {
      if (intensity >= 0.50) {
        print "high"
      } else if (intensity >= 0.10) {
        print "medium"
      } else {
        print "low"
      }
    }
  '
)"

# --------------------------------------------------
# Richting + intensiteit naar kleur vertalen
# --------------------------------------------------

case "$DIRECTION:$INTENSITY_LEVEL" in
  idle:*)
    DOT_COLOR="$NETWORK_IDLE_COLOR"
    PULSE_COLOR="$NETWORK_IDLE_COLOR"
    ;;

  download:low)
    DOT_COLOR="$NETWORK_DOWNLOAD_LOW"
    PULSE_COLOR="$NETWORK_DOWNLOAD_MEDIUM"
    ;;

  download:medium)
    DOT_COLOR="$NETWORK_DOWNLOAD_MEDIUM"
    PULSE_COLOR="$NETWORK_DOWNLOAD_HIGH"
    ;;

  download:high)
    DOT_COLOR="$NETWORK_DOWNLOAD_HIGH"
    PULSE_COLOR="$NETWORK_DOWNLOAD_PULSE"
    ;;

  upload:low)
    DOT_COLOR="$NETWORK_UPLOAD_LOW"
    PULSE_COLOR="$NETWORK_UPLOAD_MEDIUM"
    ;;

  upload:medium)
    DOT_COLOR="$NETWORK_UPLOAD_MEDIUM"
    PULSE_COLOR="$NETWORK_UPLOAD_HIGH"
    ;;

  upload:high)
    DOT_COLOR="$NETWORK_UPLOAD_HIGH"
    PULSE_COLOR="$NETWORK_UPLOAD_PULSE"
    ;;

  both:low)
    DOT_COLOR="$NETWORK_BOTH_LOW"
    PULSE_COLOR="$NETWORK_BOTH_MEDIUM"
    ;;

  both:medium)
    DOT_COLOR="$NETWORK_BOTH_MEDIUM"
    PULSE_COLOR="$NETWORK_BOTH_HIGH"
    ;;

  both:high)
    DOT_COLOR="$NETWORK_BOTH_HIGH"
    PULSE_COLOR="$NETWORK_BOTH_PULSE"
    ;;

  *)
    DOT_COLOR="$NETWORK_IDLE_COLOR"
    PULSE_COLOR="$NETWORK_IDLE_COLOR"
    ;;
esac

# --------------------------------------------------
# Widget bijwerken
# --------------------------------------------------

sketchybar --set network.download \
    label="$DOWNLOAD" \
  --set network.upload \
    label="$UPLOAD"

LEVEL_KEY="$DIRECTION:$INTENSITY_LEVEL"
PREVIOUS_LEVEL_KEY=""
[[ -r "$LEVEL_FILE" ]] && read -r PREVIOUS_LEVEL_KEY < "$LEVEL_FILE"
printf '%s\n' "$LEVEL_KEY" > "$LEVEL_FILE"

# Idle of gelijk gebleven: rustig de kleur zetten, zonder overgang. Een puls
# bij elke ronde las als knipperen.
if [[ "$DIRECTION" == "idle" || "$LEVEL_KEY" == "$PREVIOUS_LEVEL_KEY" ]]; then
  sketchybar \
    --set network.led icon="●" icon.color="$DOT_COLOR" \
    --set network.mini icon="●" icon.color="$DOT_COLOR"
else
  sketchybar --animate \
      "$ANIMATION_CURVE_DEFAULT" \
      "$NETWORK_PULSE_UP_DURATION" \
    --set network.led \
      icon="●" \
      icon.color="$PULSE_COLOR" \
    --set network.mini \
      icon="●" \
      icon.color="$PULSE_COLOR"

  sleep "$NETWORK_PULSE_PAUSE"

  sketchybar --animate \
      "$ANIMATION_CURVE_DEFAULT" \
      "$NETWORK_PULSE_DOWN_DURATION" \
    --set network.led \
      icon="●" \
      icon.color="$DOT_COLOR" \
    --set network.mini \
      icon="●" \
      icon.color="$DOT_COLOR"
fi

# Nieuwe referentiewaarden bewaren.
printf '%s %s %s %s\n' \
  "$INTERFACE" "$RX_BYTES" "$TX_BYTES" "$NOW" > "$STATE_FILE"
