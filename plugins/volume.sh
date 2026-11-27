#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"
source "$CONFIG_DIR/icons.sh"
source "$SKETCHYBAR_HELPERS_DIR/slot.sh"
LOCK_DIR="/tmp/sketchybar_volume_update_${UID}.lock"
LOCKED=off
for attempt in {1..50}; do
  if bar_slot_take "$LOCK_DIR" 60; then LOCKED=on; break; fi
  sleep 0.02
done
[[ "$LOCKED" == on ]] || exit 0
trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT

# CoreAudio geeft naast de actieve uitgang ook de digitale output-gain. Die
# gain is voor AirPods en de Duet nauwkeuriger dan een zelfbedachte curve.
AUDIO_JSON='{}'
if [[ -x "$AUDIO_STATUS_READER" ]]; then
  AUDIO_JSON="$("$AUDIO_STATUS_READER" 2>/dev/null)"
fi

OUTPUT_DEVICE="$(printf '%s' "$AUDIO_JSON" | jq -r '.name // empty' 2>/dev/null)"
DEVICE_VOLUME="$(printf '%s' "$AUDIO_JSON" | jq -r '.volume // empty' 2>/dev/null)"
DEVICE_DECIBELS="$(printf '%s' "$AUDIO_JSON" | jq -r '.decibels // empty' 2>/dev/null)"

# Fallback voor het geval de native lezer tijdelijk niet beschikbaar is.
if [[ -z "$OUTPUT_DEVICE" ]]; then
  OUTPUT_DEVICE="$(
    system_profiler SPAudioDataType 2>/dev/null |
    awk '
      /^[[:space:]]{8}[^:]+:$/ {
        device=$0
        sub(/^[[:space:]]+/, "", device)
        sub(/:$/, "", device)
      }

      /Default Output Device: Yes/ {
        print device
        exit
      }
    '
  )"
fi

[[ -z "$OUTPUT_DEVICE" ]] && OUTPUT_DEVICE="Audio"

# macOS-volume uitlezen
if [[ -n "$DEVICE_VOLUME" ]]; then
  VOLUME="$(awk -v scalar="$DEVICE_VOLUME" 'BEGIN { printf "%.0f", scalar * 100 }')"
elif [[ "${SENDER:-}" == "volume_change" && -n "${INFO:-}" ]]; then
  VOLUME="${INFO%.*}"
else
  VOLUME="$(
    osascript -e 'output volume of (get volume settings)' 2>/dev/null
  )"
fi

MUTED="$(
  osascript -e 'output muted of (get volume settings)' 2>/dev/null
)"

[[ -z "$VOLUME" ]] && VOLUME=0
[[ -z "$MUTED" ]] && MUTED=false

OUTPUT_DEVICE_LOWER="$(printf '%s' "$OUTPUT_DEVICE" | tr '[:upper:]' '[:lower:]')"
ICON_FONT="$FONT_VOLUME_ICON"
ICON_DRAWING="on"
ICON_IMAGE_DRAWING="off"
ICON_IMAGE_SOURCE="$AIRPODS_HIERARCHICAL_IMAGE"
ICON_IMAGE_SCALE="$AIRPODS_HIERARCHICAL_IMAGE_SCALE"
HEARING_LEVEL=""

estimate_airpods_pro_3_spl() {
  awk \
    -v volume="$1" \
    -v floor="$AIRPODS_PRO_3_SPL_FLOOR_DB" \
    -v ceiling="$AIRPODS_PRO_3_SPL_CEILING_DB" \
    -v curve="$AIRPODS_PRO_3_SPL_CURVE" \
    -v offset="$AIRPODS_PRO_3_SPL_OFFSET_DB" '
      BEGIN {
        if (volume <= 0) {
          print 0
          exit
        }

        normalized = volume / 100
        if (normalized < 0) normalized = 0
        if (normalized > 1) normalized = 1

        spl = floor + (ceiling - floor) * (normalized ^ curve) + offset
        if (spl < 0) spl = 0
        if (spl > ceiling + offset) spl = ceiling + offset
        printf "%.0f", spl
      }
    '
}

# AirPods: vast hardware-icoon en een voor dit model gekalibreerde vertaling
# van macOS' outputvolume. Dit blijft een uitvoerindicatie; de audiocontent
# zelf wordt niet door macOS' publieke CoreAudio-API als hearing level gedeeld.
if [[ "$OUTPUT_DEVICE_LOWER" == *"airpods"* ]]; then
  if [[ "$MUTED" == "true" ]]; then
    ICON="$ICON_VOLUME_MUTED"
    LABEL="Mute"
  elif [[ "$OUTPUT_DEVICE_LOWER" == *"airpods pro"* ]]; then
    # Gebruik een klein glyph als terugval; normaal rendert de native
    # hiërarchische AirPods Pro-afbeelding hieronder.
    ICON="$ICON_AIRPODS"
  elif [[ "$OUTPUT_DEVICE_LOWER" == *"airpods max"* ]]; then
    ICON="$ICON_AIRPODS_MAX"
  else
    ICON="$ICON_AIRPODS"
  fi

  if [[ "$MUTED" != "true" ]]; then
    if [[ "$AIRPODS_MODEL" == "airpods_pro_3" ]]; then
      # Gekalibreerde AirPods-uitvoer. macOS publiceert zijn contentgestuurde
      # Headphone Level-meter niet via CoreAudio, dus dit volgt outputvolume.
      HEARING_LEVEL="$(estimate_airpods_pro_3_spl "$VOLUME")"
      LABEL="${HEARING_LEVEL} dB"
    elif [[ -n "$DEVICE_DECIBELS" ]]; then
      LABEL="$(awk -v db="$DEVICE_DECIBELS" 'BEGIN { printf "%.0f dB", db }')"
    else
      # AirPods bieden via CoreAudio vaak geen dB-converter aan. Gebruik dan
      # dezelfde vloeiende digitale gaincurve als macOS' volumeregeling in
      # plaats van terug te vallen op procenten.
      LABEL="$(
        awk -v volume="$VOLUME" '
          BEGIN {
            if (volume <= 0) printf "< -64 dB"
            else printf "%.0f dB", 64 * sqrt(volume / 100) - 64
          }
        '
      )"
    fi
  fi
  ICON_FONT="$FONT_AIRPODS_ICON"
  if [[ -r "$AIRPODS_HIERARCHICAL_IMAGE" && "$MUTED" != "true" ]]; then
    ICON_DRAWING="off"
    ICON_IMAGE_DRAWING="on"
  fi
  ICON_COLOR="$TEXT_COLOR"

# Apogee Duet: één herkenbare control-dial in plaats van volume-speakers.
elif [[ "$OUTPUT_DEVICE_LOWER" == *"apogee"* ||
        "$OUTPUT_DEVICE_LOWER" == *"duet"* ]]; then

  ICON="$ICON_AUDIO_INTERFACE"
  ICON_COLOR="$TEXT_COLOR"
  if [[ -r "$DUET_INTERFACE_IMAGE" ]]; then
    ICON_DRAWING="off"
    ICON_IMAGE_DRAWING="on"
    ICON_IMAGE_SOURCE="$DUET_INTERFACE_IMAGE"
    ICON_IMAGE_SCALE="$DUET_INTERFACE_IMAGE_SCALE"
  fi

  # De Duet geeft zijn echte mute-status niet betrouwbaar door aan macOS.
  # CoreAudio's device-gain heeft daarom voorrang op de mute-flag.
  if [[ -n "$DEVICE_DECIBELS" ]]; then
    DB="$DEVICE_DECIBELS"
  elif (( VOLUME == 0 )); then
    DB=-64
  else
    DB="$(awk -v volume="$VOLUME" 'BEGIN { printf "%.1f", 64 * sqrt(volume / 100) - 64 }')"
  fi

  # Indicatieve luisterpositie-SPL: Dynaudio specificeert 119 dB voor het
  # paar op 1 m. Hierop passen we Duet-gain, de -10 dB rear trim en de
  # afstandsafname naar je luisterpunt (DUET_LISTENING_DISTANCE_M) toe.
  HEARING_LEVEL="$(awk -v maximum="$DUET_MONITOR_MAX_SPL_DB" -v gain="$DB" -v trim="$DUET_MONITOR_TRIM_DB" -v distance="$DUET_LISTENING_DISTANCE_M" 'BEGIN { spl=maximum+gain+trim-(20*log(distance)/log(10)); if(spl<0)spl=0; printf "%.0f",spl }')"
  LABEL="~${HEARING_LEVEL} dB"


# Gewone macOS-audioapparaten
else
  if [[ "$MUTED" == "true" ]]; then
    ICON="$ICON_VOLUME_MUTED"
    LABEL="Mute"
    # Houd de slash net zo helder als de overige macOS-statusiconen.
    ICON_COLOR="$TEXT_COLOR"

  elif (( VOLUME <= 10 )); then
    ICON="$ICON_VOLUME_LOW"
    LABEL="${VOLUME}%"
    ICON_COLOR="$TEXT_COLOR"

  elif (( VOLUME <= 60 )); then
    ICON="􀊦"
    LABEL="${VOLUME}%"
    ICON_COLOR="$TEXT_COLOR"

  else
    ICON="$ICON_VOLUME_HIGH"
    LABEL="${VOLUME}%"
    ICON_COLOR="$TEXT_COLOR"
  fi
fi

# Laat de gezamenlijke capsule met het AirPods-uitvoerniveau meekleuren.
# De tint volgt Apple's veilige/luid-logica; de alpha loopt binnen iedere
# tint verder op zodat ook kleine volumewijzigingen zichtbaar blijven.
VOLUME_BACKGROUND_COLOR="$WIDGET_BG_COLOR"
VOLUME_BORDER_COLOR="$WIDGET_BORDER_COLOR"
if [[ "$HEARING_LEVEL" =~ ^[0-9]+$ && "$MUTED" != "true" ]]; then
  if (( HEARING_LEVEL >= VOLUME_LEVEL_CRITICAL_DB )); then
    LEVEL_RGB="$VOLUME_LEVEL_CRITICAL_RGB"
  elif (( HEARING_LEVEL >= VOLUME_LEVEL_HIGH_DB )); then
    LEVEL_RGB="$VOLUME_LEVEL_HIGH_RGB"
  elif (( HEARING_LEVEL >= VOLUME_LEVEL_ELEVATED_DB )); then
    LEVEL_RGB="$VOLUME_LEVEL_ELEVATED_RGB"
  else
    LEVEL_RGB="$VOLUME_LEVEL_SAFE_RGB"
  fi

  LEVEL_ALPHA="$(( 34 + (HEARING_LEVEL - 45) * 2 ))"
  (( LEVEL_ALPHA < 34 )) && LEVEL_ALPHA=34
  (( LEVEL_ALPHA > 144 )) && LEVEL_ALPHA=144
  printf -v LEVEL_ALPHA_HEX '%02x' "$LEVEL_ALPHA"
  VOLUME_BACKGROUND_COLOR="0x${LEVEL_ALPHA_HEX}${LEVEL_RGB}"
  VOLUME_BORDER_COLOR="0xaa${LEVEL_RGB}"
fi

sketchybar --animate "$WIDGET_ANIMATION_CURVE" "$WIDGET_ANIMATION_STATUS_DURATION" \
  --set volume \
    background.color="$VOLUME_BACKGROUND_COLOR" \
    background.border_color="$VOLUME_BORDER_COLOR"

# Widget bijwerken. In solomodus wordt mute een compacte icon-only control;
source "$SKETCHYBAR_HELPERS_DIR/volume_motion.sh"
volume_render
