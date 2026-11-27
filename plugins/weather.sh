#!/bin/bash
# Current temperature and condition from Open-Meteo (no API key needed).
# Uses the Mac's location when CoreLocationCLI is installed and allowed;
# otherwise WEATHER_LATITUDE/WEATHER_LONGITUDE from settings/local.sh.

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"

CORE_LOCATION_CLI="/Applications/CoreLocationCLI.app/Contents/MacOS/CoreLocationCLI"
LATITUDE="$WEATHER_LATITUDE"
LONGITUDE="$WEATHER_LONGITUDE"

if [[ -x "$CORE_LOCATION_CLI" ]]; then
  read -r DETECTED_LATITUDE DETECTED_LONGITUDE <<< "$(
    perl -e 'alarm shift; exec @ARGV' 3 \
      "$CORE_LOCATION_CLI" --format '%latitude %longitude' 2>/dev/null
  )"
  if [[ "$DETECTED_LATITUDE" =~ ^-?[0-9]+([.][0-9]+)?$ ]] &&
     [[ "$DETECTED_LONGITUDE" =~ ^-?[0-9]+([.][0-9]+)?$ ]]; then
    LATITUDE="$DETECTED_LATITUDE"
    LONGITUDE="$DETECTED_LONGITUDE"
  fi
fi

# No location configured and none detected: hide nothing, just show a dash.
if [[ -z "$LATITUDE" || -z "$LONGITUDE" ]]; then
  sketchybar --set weather.value label="–" label.color="$WEATHER_VALUE_COLOR"
  exit 0
fi

URL="https://api.open-meteo.com/v1/forecast?latitude=${LATITUDE}&longitude=${LONGITUDE}&current=temperature_2m,weather_code,is_day&timezone=${WEATHER_TIMEZONE:-auto}"
JSON="$(curl --fail --silent --show-error --max-time 8 "$URL" 2>/dev/null)"

if printf '%s' "$JSON" | jq -e '.current.temperature_2m | type == "number"' >/dev/null 2>&1; then
  printf '%s' "$JSON" > "$WEATHER_CACHE_FILE"
elif [[ -r "$WEATHER_CACHE_FILE" ]]; then
  # Offline: keep the last reading instead of blanking the widget.
  JSON="$(cat "$WEATHER_CACHE_FILE")"
else
  exit 0
fi

TEMPERATURE="$(printf '%s' "$JSON" | jq -r '.current.temperature_2m | round')"
CODE="$(printf '%s' "$JSON" | jq -r '.current.weather_code')"
IS_DAY="$(printf '%s' "$JSON" | jq -r '.current.is_day // 1')"

case "$CODE" in
  0) if [[ "$IS_DAY" == "1" ]]; then ICON="􀆭"; else ICON="􀆹"; fi ;;
  1|2) ICON="􀇕" ;;
  3) ICON="􀇃" ;;
  45|48) ICON="􀇋" ;;
  51|53|55|56|57) ICON="􀇗" ;;
  61|63|65|66|67|80|81|82) ICON="􀇉" ;;
  71|73|75|77|85|86) ICON="􀇏" ;;
  95|96|99) ICON="􀇟" ;;
  *) ICON="􀇔" ;;
esac

sketchybar --set weather.icon icon="$ICON" icon.color="$WEATHER_ICON_COLOR" \
  --set weather.value label="${TEMPERATURE}°" label.color="$WEATHER_VALUE_COLOR"
