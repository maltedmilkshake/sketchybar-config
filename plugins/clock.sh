#!/bin/bash

LC_TIME=en_US.UTF-8
export LC_TIME

DATE_LABEL="$(date '+%b %-d')"
TIME_LABEL="$(date '+%H:%M')"

sketchybar --set clock.date \
    icon="$(date '+%a')" icon.width=dynamic label="$DATE_LABEL" label.width=dynamic width=dynamic \
  --set clock.time \
    label="$TIME_LABEL"
