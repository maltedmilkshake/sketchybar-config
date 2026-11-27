#!/bin/bash
# Sample the existing history evenly, preserving first/last points and the
# measurement window. Only the rendered width changes, not stored samples.
sparkline_compact() {
  local line="$1" columns="$2" count="${#1}" i index
  if (( count <= columns )); then printf '%s' "$line"; return; fi
  for ((i=0; i<columns; i++)); do
    index=$(( (i * (count - 1) + (columns - 1) / 2) / (columns - 1) ))
    printf '%s' "${line:index:1}"
  done
}
