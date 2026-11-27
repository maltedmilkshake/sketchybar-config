#!/bin/bash
# Locks with an age limit. A lock is a directory: mkdir is atomic. After a hard stop (kill -9, crash, sleep
# mid-round) a stale directory used to make the plugin skip every round silently. Now a lock older than the
# limit (a few rounds) is taken over.
# bar_slot_take <map> <grens_s>: 0 = slot genomen, 1 = een ander heeft het (vers).
bar_slot_take() {
  local dir="$1" max_age="$2" changed age
  mkdir "$dir" 2>/dev/null && return 0
  changed="$(/usr/bin/stat -f %m "$dir" 2>/dev/null)" || return 1
  [[ "$changed" =~ ^[0-9]+$ && "$max_age" =~ ^[0-9]+$ ]] || return 1
  age=$(( $(date +%s) - changed ))
  (( age > max_age || age < -max_age )) || return 1
  rmdir "$dir" 2>/dev/null || return 1
  mkdir "$dir" 2>/dev/null
}
