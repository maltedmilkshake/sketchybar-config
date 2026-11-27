#!/bin/bash
# What macOS shows under Now Playing, for the media pill. One JSON object on stdout:
# {status, playing, bundle, parent, title, artist, page?}. For a browser only the host and a YouTube video id
# of the tab whose title matches leave the Mac, never a full address; no match or any doubt: no page.
# Read only. Asking the browser for its tabs needs the macOS permission "Automation"; without it there is no page.
# With --artwork the cover comes along as a small base64 JPEG in "artwork".

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RAW_COMMAND="${NOW_PLAYING_RAW_COMMAND:-/usr/bin/perl $SCRIPT_DIR/now-playing.pl}"
TABS_COMMAND="${NOW_PLAYING_TABS_COMMAND:-/usr/bin/osascript -l JavaScript}"
LIMIT_SECONDS="${NOW_PLAYING_LIMIT_SECONDS:-4}"

# Runs a command with a time limit (the alarm survives exec and stops it); fails when it did not finish in time.
[[ "${1:-}" == "--artwork" ]] && export BAR_NOW_PLAYING_ARTWORK=1
KEEP='{status, playing, bundle, parent, title, artist} + (if (.artwork | type) == "string" then {artwork} else {} end)'

bounded() { /usr/bin/perl -e 'alarm shift @ARGV; exec @ARGV or exit 127' "$LIMIT_SECONDS" "$@" 2>/dev/null; }

nothing() { printf '{"status":"error"}\n'; exit 0; }

# shellcheck disable=SC2086
RAW="$(bounded $RAW_COMMAND)" || nothing
jq -e 'type == "object" and .status == "ok"' <<<"$RAW" >/dev/null 2>&1 || nothing

BROWSER="$(jq -r '[.bundle, .parent] | map(select(. == "com.google.Chrome" or . == "com.apple.Safari")) | first // empty' <<<"$RAW")"
if [[ -z "$BROWSER" || "$(jq -r '.playing == true and ((.title // "") | length > 0)' <<<"$RAW")" != "true" ]]; then
  jq -c "$KEEP" <<<"$RAW"
  exit 0
fi

# The browser plays, so it runs: asking it never starts it. Bulk reads keep this one Apple Event per field.
TABS_SCRIPT="
const id = '$BROWSER';
const app = Application(id);
const urls = app.windows.tabs.url();
const titles = id === 'com.apple.Safari' ? app.windows.tabs.name() : app.windows.tabs.title();
const tabs = [];
urls.forEach((row, w) => row.forEach((url, t) => tabs.push({ url: String(url || ''), title: String((titles[w] || [])[t] || '') })));
JSON.stringify(tabs);"
# shellcheck disable=SC2086
TABS="$(bounded $TABS_COMMAND -e "$TABS_SCRIPT")" || TABS='[]'
jq -e 'type == "array"' <<<"$TABS" >/dev/null 2>&1 || TABS='[]'

jq -c --argjson tabs "$TABS" "def keep: $KEEP; "'
  . as $raw
  | (.title | ascii_downcase) as $playing
  | [ $tabs[] | select((.title | ascii_downcase) | contains($playing))
      | (.url | capture("^https?://(?<host>[^/:?#]+)") .host | ascii_downcase) as $host
      | { host: $host,
          video_id: (if ($host | test("(^|\\.)youtube\\.com$")) then (.url | capture("[?&]v=(?<id>[A-Za-z0-9_-]{6,20})") .id) // null else null end) } ]
  | unique_by(.host) as $pages
  | $raw | keep
    + (if ($pages | length) == 1 then { page: ($pages[0] | with_entries(select(.value != null))) } else {} end)
' <<<"$RAW" 2>/dev/null || jq -c "$KEEP" <<<"$RAW"
