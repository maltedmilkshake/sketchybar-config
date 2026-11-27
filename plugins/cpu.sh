#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"
source "$SKETCHYBAR_HELPERS_DIR/resource_profile.sh"
source "$SKETCHYBAR_HELPERS_DIR/cpu_metrics.sh"

HISTORY_FILE="/tmp/sketchybar_cpu_history_${UID}"
SAMPLE_HISTORY_FILE="/tmp/sketchybar_cpu_samples_${UID}"
LATEST_SAMPLE_FILE="/tmp/sketchybar_cpu_latest_${UID}"
LOCK_DIR="/tmp/sketchybar_cpu_update_lock_${UID}"
HISTORY_LENGTH="$CPU_HISTORY_LENGTH"
GRAPH_MAX="$CPU_GRAPH_MAX"

# Sla een update over wanneer de vorige meting nog bezig is.
source "$SKETCHYBAR_HELPERS_DIR/slot.sh"
bar_slot_take "$LOCK_DIR" 60 || exit 0
trap 'rmdir "$LOCK_DIR" 2>/dev/null' EXIT

# --------------------------------------------------
# CPU-gebruik uitlezen
# --------------------------------------------------

CPU_PERCENT="$(cpu_sample_system)"

[[ -z "$CPU_PERCENT" ]] && exit 0

# Het getal is het voortschrijdende gemiddelde over zestig seconden. De
# sparkline bewaart ruwe vijfsecondenmetingen en blijft bewust ingezoomd op
# 0–50%; waarden daarboven worden alleen in de grafiek afgekapt.
cpu_append_history "$SAMPLE_HISTORY_FILE" "$CPU_PERCENT" "$CPU_AVERAGE_SAMPLES"
DISPLAY_PERCENT="$(cpu_history_average "$SAMPLE_HISTORY_FILE")"
[[ -n "$DISPLAY_PERCENT" ]] || DISPLAY_PERCENT="$CPU_PERCENT"
printf '%s %s\n' "$(date +%s)" "$DISPLAY_PERCENT" > "${LATEST_SAMPLE_FILE}.$$"
mv "${LATEST_SAMPLE_FILE}.$$" "$LATEST_SAMPLE_FILE"

# --------------------------------------------------
# CPU-percentage omzetten naar één van acht hoogtes
#
# De sparkline zoomt in op 0–50%:
# 0%  = ▁
# 50% = █
# Boven 50% blijft de hoogste balk zichtbaar.
# --------------------------------------------------

LEVEL="$(
  awk -v cpu="$CPU_PERCENT" -v maximum="$GRAPH_MAX" '
    BEGIN {
      value = cpu / maximum

      if (value < 0) value = 0
      if (value > 1) value = 1

      level = int(value * 7 + 0.5)
      print level
    }
  '
)"

# --------------------------------------------------
# Historie bijhouden
# --------------------------------------------------

HISTORY=""

if [[ -f "$HISTORY_FILE" ]]; then
  HISTORY="$(cat "$HISTORY_FILE")"
fi

HISTORY="${HISTORY} ${LEVEL}"

HISTORY="$(
  printf '%s\n' "$HISTORY" |
    awk -v history_length="$HISTORY_LENGTH" '
      {
        start = NF - history_length + 1
        if (start < 1) start = 1

        for (i = start; i <= NF; i++) {
          printf "%s", $i

          if (i < NF) {
            printf " "
          }
        }
      }
    '
)"

printf '%s\n' "$HISTORY" > "$HISTORY_FILE"

# --------------------------------------------------
# Niveaus omzetten naar Unicode-balkjes
# --------------------------------------------------

SPARKLINE=""

for level in $HISTORY; do
  case "$level" in
    0) SPARKLINE="${SPARKLINE}▁" ;;
    1) SPARKLINE="${SPARKLINE}▂" ;;
    2) SPARKLINE="${SPARKLINE}▃" ;;
    3) SPARKLINE="${SPARKLINE}▄" ;;
    4) SPARKLINE="${SPARKLINE}▅" ;;
    5) SPARKLINE="${SPARKLINE}▆" ;;
    6) SPARKLINE="${SPARKLINE}▇" ;;
    7) SPARKLINE="${SPARKLINE}█" ;;
  esac
done

# Vul de eerste minuten links aan met lage balkjes,
# zodat de widget altijd dezelfde breedte houdt.
while (( ${#SPARKLINE} < HISTORY_LENGTH )); do
  SPARKLINE="▁${SPARKLINE}"
done
source "$SKETCHYBAR_HELPERS_DIR/sparkline_compact.sh"
SPARKLINE="$(sparkline_compact "$SPARKLINE" "$SPARKLINE_COLUMNS")"

# --------------------------------------------------
# Statuskleur
# --------------------------------------------------

if (( DISPLAY_PERCENT >= 85 )); then
  VALUE_COLOR="$CPU_CRITICAL_COLOR"
  SPARKLINE_COLOR="$CPU_CRITICAL_COLOR"

elif (( DISPLAY_PERCENT >= 65 )); then
  VALUE_COLOR="$CPU_WARNING_COLOR"
  SPARKLINE_COLOR="$CPU_WARNING_COLOR"

else
  VALUE_COLOR="$TEXT_COLOR"
  SPARKLINE_COLOR="$CPU_GRAPH_COLOR"
fi

# --------------------------------------------------
# Widget bijwerken
# --------------------------------------------------

sketchybar --set cpu.value \
    label="${DISPLAY_PERCENT}%" \
    label.color="$VALUE_COLOR" \
  --set cpu.sparkline \
    label="$SPARKLINE" \
    label.color="$SPARKLINE_COLOR" \
  --set cpu.mini label="${DISPLAY_PERCENT}%" label.color="$VALUE_COLOR"

# Langdurige hoge belasting vertraagt niet-essentiële widgets. Het CPU-item
# blijft zelf actief om herstel te kunnen vaststellen.
resource_profile_observe_cpu "$DISPLAY_PERCENT"
