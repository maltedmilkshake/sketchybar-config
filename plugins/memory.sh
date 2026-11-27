#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"

HISTORY_FILE="/tmp/sketchybar_memory_history"
LOCK_DIR="/tmp/sketchybar_memory_update.lock"
HISTORY_LENGTH="$MEMORY_HISTORY_LENGTH"

# Sla een update over wanneer de vorige meting nog bezig is.
source "$SKETCHYBAR_HELPERS_DIR/slot.sh"
bar_slot_take "$LOCK_DIR" 360 || exit 0
trap 'rmdir "$LOCK_DIR" 2>/dev/null' EXIT

PAGE_SIZE="$(sysctl -n hw.pagesize 2>/dev/null)"
TOTAL_BYTES="$(sysctl -n hw.memsize 2>/dev/null)"

[[ -z "$PAGE_SIZE" ]] && PAGE_SIZE=16384
[[ -z "$TOTAL_BYTES" || "$TOTAL_BYTES" -le 0 ]] && exit 0

VM_STAT="$(vm_stat 2>/dev/null)"

get_pages() {
  local pattern="$1"
  local field="$2"

  printf '%s\n' "$VM_STAT" |
    awk -v pattern="$pattern" -v field="$field" '
      $0 ~ pattern {
        value = $field
        gsub(/\./, "", value)
        print value
        exit
      }
    '
}

ACTIVE_PAGES="$(get_pages '^Pages active:' 3)"
WIRED_PAGES="$(get_pages '^Pages wired down:' 4)"
COMPRESSED_PAGES="$(get_pages '^Pages occupied by compressor:' 5)"

ACTIVE_PAGES="${ACTIVE_PAGES:-0}"
WIRED_PAGES="${WIRED_PAGES:-0}"
COMPRESSED_PAGES="${COMPRESSED_PAGES:-0}"

USED_PAGES=$((ACTIVE_PAGES + WIRED_PAGES + COMPRESSED_PAGES))
USED_BYTES=$((USED_PAGES * PAGE_SIZE))

USED_GB="$(
  awk -v used="$USED_BYTES" '
    BEGIN {
      printf "%.1f", used / 1073741824
    }
  '
)"

# Bewaar extra precisie voor de sparkline.
USED_PERCENT_PRECISE="$(
  awk -v used="$USED_BYTES" -v total="$TOTAL_BYTES" '
    BEGIN {
      value = used / total * 100

      if (value < 0) value = 0
      if (value > 100) value = 100

      printf "%.2f", value
    }
  '
)"

USED_PERCENT_ROUNDED="$(
  awk -v value="$USED_PERCENT_PRECISE" '
    BEGIN {
      printf "%.0f", value
    }
  '
)"

# --------------------------------------------------
# Historie van echte percentagewaarden bewaren
# --------------------------------------------------

HISTORY=""

if [[ -f "$HISTORY_FILE" ]]; then
  HISTORY="$(cat "$HISTORY_FILE")"
fi

HISTORY="${HISTORY} ${USED_PERCENT_PRECISE}"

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
# Dynamisch zoomen op de laatste metingen
#
# Minimaal bereik: 2 procentpunt.
# Daardoor blijven kleine veranderingen zichtbaar,
# zonder dat vrijwel identieke waarden extreem springen.
# --------------------------------------------------

MIN_VALUE="$(
  printf '%s\n' "$HISTORY" |
    awk '{
      min = $1
      for (i = 2; i <= NF; i++) {
        if ($i < min) min = $i
      }
      printf "%.2f", min
    }'
)"

MAX_VALUE="$(
  printf '%s\n' "$HISTORY" |
    awk '{
      max = $1
      for (i = 2; i <= NF; i++) {
        if ($i > max) max = $i
      }
      printf "%.2f", max
    }'
)"

RANGE_INFO="$(
  awk \
    -v min="$MIN_VALUE" \
    -v max="$MAX_VALUE" \
    -v minimum_range="$MEMORY_SPARKLINE_MIN_RANGE" '
    BEGIN {
      midpoint = (min + max) / 2
      range = max - min

      if (range < minimum_range) {
        min = midpoint - (minimum_range / 2)
        max = midpoint + (minimum_range / 2)
      }

      printf "%.2f %.2f", min, max
    }
  '
)"

GRAPH_MIN="${RANGE_INFO%% *}"
GRAPH_MAX="${RANGE_INFO##* }"

# --------------------------------------------------
# Historie omzetten naar Unicode-sparkline
# --------------------------------------------------

SPARKLINE=""

for value in $HISTORY; do
  LEVEL="$(
    awk \
      -v value="$value" \
      -v minimum="$GRAPH_MIN" \
      -v maximum="$GRAPH_MAX" '
        BEGIN {
          normalized = (value - minimum) / (maximum - minimum)

          if (normalized < 0) normalized = 0
          if (normalized > 1) normalized = 1

          printf "%.0f", normalized * 7
        }
      '
  )"

  case "$LEVEL" in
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

while (( ${#SPARKLINE} < HISTORY_LENGTH )); do
  SPARKLINE="▁${SPARKLINE}"
done
source "$SKETCHYBAR_HELPERS_DIR/sparkline_compact.sh"
SPARKLINE="$(sparkline_compact "$SPARKLINE" "$SPARKLINE_COLUMNS")"

# --------------------------------------------------
# Statuskleur
# --------------------------------------------------

if (( USED_PERCENT_ROUNDED >= 90 )); then
  VALUE_COLOR="$MEMORY_CRITICAL_COLOR"
  SPARKLINE_COLOR="$MEMORY_CRITICAL_COLOR"

elif (( USED_PERCENT_ROUNDED >= 80 )); then
  VALUE_COLOR="$MEMORY_WARNING_COLOR"
  SPARKLINE_COLOR="$MEMORY_WARNING_COLOR"

else
  VALUE_COLOR="$TEXT_COLOR"
  SPARKLINE_COLOR="$MEMORY_GRAPH_COLOR"
fi

sketchybar --set memory.value \
    label="${USED_GB} GB" \
    label.color="$VALUE_COLOR" \
  --set memory.sparkline \
    label="$SPARKLINE" \
    label.color="$SPARKLINE_COLOR" \
  --set memory.mini label="${USED_GB}G" label.color="$VALUE_COLOR"
