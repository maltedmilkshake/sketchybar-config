#!/bin/bash

cpu_parse_percent() {
  awk '
    /CPU usage:/ {
      for (i = 1; i <= NF; i++) {
        if ($i == "idle") {
          idle = $(i - 1)
          gsub(/%/, "", idle)
          used = 100 - idle
          if (used < 0) used = 0
          if (used > 100) used = 100
          printf "%.0f", used
          exit
        }
      }
    }
  '
}

cpu_parse_iostat_percent() {
  awk '
    # De laatste iostat-regel is het echte interval; de eerste regel is het
    # gemiddelde sinds boot en mag de live widget niet vertekenen. De laatste
    # zes kolommen zijn altijd: user, system, idle en drie load averages.
    NF >= 6 && $(NF - 3) ~ /^[0-9]+([.][0-9]+)?$/ {
      idle = $(NF - 3)
      used = 100 - idle
      if (used < 0) used = 0
      if (used > 100) used = 100
      sample = used
      found = 1
    }
    END {
      if (found) printf "%.0f", sample
    }
  '
}

cpu_sample_system() {
  local sample

  # Meet vier van de vijf seconden tussen widgetupdates. Een losse `top -l 1`
  # meet slechts een korte opstartmomentopname en neemt zijn eigen piek mee;
  # dat gaf reproduceerbaar meer dan drie procentpunten afwijking. iostat is
  # vrijwel belastingvrij en rapporteert het volledige gekozen interval.
  sample="$(LC_ALL=C iostat -c 2 -w 4 2>/dev/null | cpu_parse_iostat_percent)"
  if [[ "$sample" =~ ^[0-9]+$ ]]; then
    printf '%s' "$sample"
    return 0
  fi

  # Compatibele fallback voor een onverwachte omgeving zonder bruikbare
  # iostat-uitvoer; een mislukte meting wist nooit de bestaande historie.
  LC_ALL=C top -l 1 -n 0 2>/dev/null | cpu_parse_percent
}

cpu_append_history() {
  local file="$1" value="$2" length="$3" existing="" temporary_file
  [[ -r "$file" ]] && existing="$(cat "$file")"
  temporary_file="${file}.$$"
  printf '%s %s\n' "$existing" "$value" |
    awk -v history_length="$length" '
      {
        start = NF - history_length + 1
        if (start < 1) start = 1
        for (i = start; i <= NF; i++) {
          printf "%s%s", $i, (i < NF ? " " : "\n")
        }
      }
    ' > "$temporary_file"
  mv "$temporary_file" "$file"
}

cpu_history_average() {
  local file="$1"
  awk '
    {
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^[0-9]+([.][0-9]+)?$/) { total += $i; count += 1 }
      }
    }
    END { if (count > 0) printf "%.0f", total / count }
  ' "$file" 2>/dev/null
}
