#!/bin/bash
# What the media pill shows: a known source (Spotify, Podimo, YouTube or Plex) from an optional external
# reading, else what this Mac itself plays under Now Playing. Fail-closed: unknown sources,
# a reader error or nonsense show nothing. Output: one JSON object {source,label,title,meta,bundle,url} or nothing.

# media_choose SERVER_JSON LOCAL_JSON
media_choose() {
  local server="${1:-}" local_reading="${2:-}" chosen=""

  chosen="$(jq -c '
    select(type == "object" and .status == "ok" and (.active | type) == "object")
    | .active
    | select(.source == "spotify" or .source == "podimo" or .source == "youtube" or .source == "plex")
    | {source, label: (.label // .source),
       title: ((.title // "") | tostring),
       meta: ((.subtitle // .device // "") | tostring),
       device: ((.device // "") | tostring),
       url: ((.web_url // "") | tostring)}
  ' <<<"$server" 2>/dev/null | head -n 1)"

  if [[ -z "$chosen" ]]; then
    chosen="$(jq -c '
      select(type == "object" and .status == "ok" and .playing == true)
      | ([.bundle, .parent] | map(select(type == "string"))) as $ids
      | ((.page.host // "") | ascii_downcase) as $host
      | (if any($ids[]; . == "com.spotify.client") then "spotify"
         elif any($ids[]; startswith("com.podimo.")) then "podimo"
         elif any($ids[]; startswith("tv.plex.")) then "plex"
         elif any($ids[]; . == "com.google.Chrome" or . == "com.apple.Safari") then
           (if ($host == "youtube.com" or ($host | endswith(".youtube.com"))) then "youtube"
            elif ($host == "podimo.com" or ($host | endswith(".podimo.com"))) then "podimo"
            else empty end)
         else empty end) as $source
      | {source: $source,
         label: ({spotify: "Spotify", podimo: "Podimo", youtube: "YouTube", plex: "Plex"}[$source]),
         title: ((.title // "") | tostring),
         meta: ((.artist // "") | tostring),
         device: "",
         url: (if $source == "youtube" and ((.page.video_id // "") | test("^[A-Za-z0-9_-]{6,20}$"))
               then "https://www.youtube.com/watch?v=" + .page.video_id else "" end)}
    ' <<<"$local_reading" 2>/dev/null | head -n 1)"
  fi

  [[ -n "$chosen" ]] || return 0

  # Only known web addresses are opened; anything else falls back to the source's own page.
  jq -c '
    def home: {spotify: "https://open.spotify.com/", podimo: "https://podimo.com/nl",
               youtube: "https://www.youtube.com/", plex: "https://app.plex.tv/desktop/"}[.source];
    def trim: gsub("^\\s+|\\s+$"; "") | .[0:120];
    . as $item
    | ($item.url | test("^https://(open\\.spotify\\.com|(www\\.)?youtube\\.com|podimo\\.com|app\\.plex\\.tv)/")) as $known
    | {source, label,
       title: (if (.title | trim) == "" then .label else (.title | trim) end),
       meta: (if (.title | trim) == "" then (.device | trim) else (.meta | trim) end),
       bundle: {spotify: "com.spotify.client", podimo: "com.podimo.desktop", plex: "tv.plex.desktop", youtube: ""}[.source],
       url: (if $known then $item.url else ($item | home) end)}
  ' <<<"$chosen" 2>/dev/null
}

# The app font glyph for a source; Podimo has none of its own.
media_icon() {
  case "$1" in
    spotify) printf ':spotify:' ;;
    youtube) printf ':youtube:' ;;
    plex) printf ':plex:' ;;
    podimo) printf ':podcasts:' ;;
    *) printf ":default:" ;;
  esac
}
