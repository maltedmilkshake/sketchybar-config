#!/bin/bash
# The media pill: what plays now on this Mac (macOS Now Playing).
# `media.sh` refreshes; `media.sh open` opens the source app or web page.

CONFIG_DIR="${SKETCHYBAR_CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/settings/init.sh"
source "$CONFIG_DIR/helpers/media_logic.sh"
# Tests pin the screens; init.sh otherwise derives them from this Mac.
EXTERNAL_DISPLAY_ID="${MEDIA_EXTERNAL_DISPLAY_ID:-${EXTERNAL_DISPLAY_ID:-1}}"
BUILTIN_DISPLAY_ID="${MEDIA_BUILTIN_DISPLAY_ID:-${BUILTIN_DISPLAY_ID:-0}}"

MEDIA_STATE_FILE="${MEDIA_STATE_FILE:-/tmp/sketchybar_media_${UID}.json}"
MEDIA_SKETCHYBAR="${MEDIA_SKETCHYBAR:-sketchybar}"
MEDIA_OPEN="${MEDIA_OPEN:-/usr/bin/open}"
MEDIA_READER="${MEDIA_READER:-$CONFIG_DIR/native/NowPlayingReader/read.sh}"

media_local_reading() {
  [[ -n "${MEDIA_LOCAL_COMMAND:-}" ]] && { $MEDIA_LOCAL_COMMAND 2>/dev/null; return; }
  [[ -x "$MEDIA_READER" && -f "$(dirname "$MEDIA_READER")/bin/now_playing.dylib" ]] || return 0
  "$MEDIA_READER" 2>/dev/null
}

media_render() {
  local chosen="$1" previous="" previous_displays="" icon title meta full_drawing=off mini_drawing=off
  local displays="$EXTERNAL_DISPLAY_ID:$BUILTIN_DISPLAY_ID"
  [[ -r "$MEDIA_STATE_FILE" ]] && previous="$(cat "$MEDIA_STATE_FILE")"
  [[ -r "$MEDIA_STATE_FILE.displays" ]] && previous_displays="$(cat "$MEDIA_STATE_FILE.displays")"
  # Only a change redraws: the pill never blinks on a refresh. A screen
  # plugged in or out also counts, so the right variant shows on each screen.
  [[ "$chosen" == "$previous" && "$displays" == "$previous_displays" && "${MEDIA_FORCE:-0}" != 1 ]] && return 0
  printf '%s' "$chosen" > "$MEDIA_STATE_FILE"
  printf '%s' "$displays" > "$MEDIA_STATE_FILE.displays"

  if [[ -z "$chosen" ]]; then
    "$MEDIA_SKETCHYBAR" --set media.icon drawing=off --set media.title drawing=off --set media.meta drawing=off \
      --set gap.media drawing=off --set media.mini.icon drawing=off --set gap.media.builtin drawing=off
    return 0
  fi

  icon="$(media_icon "$(jq -r .source <<<"$chosen")")"
  title="$(jq -r .title <<<"$chosen")"
  meta="$(jq -r .meta <<<"$chosen")"
  [[ "$EXTERNAL_DISPLAY_ID" != 0 ]] && full_drawing=on
  [[ "$BUILTIN_DISPLAY_ID" != 0 ]] && mini_drawing=on
  local meta_drawing="$full_drawing"
  [[ -z "$meta" ]] && meta_drawing=off

  "$MEDIA_SKETCHYBAR" \
    --set media.icon drawing="$full_drawing" icon="$icon" \
    --set media.title drawing="$full_drawing" label="$title" \
    --set media.meta drawing="$meta_drawing" label="$meta" \
    --set gap.media drawing="$full_drawing" \
    --set media.mini.icon drawing="$mini_drawing" icon="$icon" \
    --set gap.media.builtin drawing="$mini_drawing"
}

media_refresh() {
  local local_reading chosen
  local_reading="$(media_local_reading)"
  chosen="$(media_choose "" "$local_reading")"
  media_render "$chosen"
}

media_open() {
  local chosen bundle url
  [[ -r "$MEDIA_STATE_FILE" ]] && chosen="$(cat "$MEDIA_STATE_FILE")"
  [[ -n "${chosen:-}" ]] || return 0
  bundle="$(jq -r '.bundle // empty' <<<"$chosen")"
  url="$(jq -r '.url // empty' <<<"$chosen")"
  # The app when it is on this Mac (a YouTube video opens on its own page), else the source's web page.
  if [[ -n "$bundle" && "$(jq -r .source <<<"$chosen")" != youtube ]] && "$MEDIA_OPEN" -b "$bundle" 2>/dev/null; then
    return 0
  fi
  [[ "$url" == https://* ]] && "$MEDIA_OPEN" "$url"
}

case "${1:-}" in
  open) media_open ;;
  *) media_refresh ;;
esac
