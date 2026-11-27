#!/bin/bash

# SketchyBar gebruikt de compacte periodieke variant; uitgebreide area-lines horen
# bij de native/web dashboards waar vloeiende paden beschikbaar zijn.

export CHART_SPARK_SAMPLES=24
export CHART_SPARK_HEIGHT=27
export CHART_SPARK_PRIMARY="$CYAN"
export CHART_SPARK_SECONDARY="$PURPLE"
export CHART_BAR_PRIMARY="$BLUE"
export CHART_BAR_SECONDARY="$GREEN"

# Betekeniskleuren blijven overal gelijk.
export CHART_HEALTHY="$GREEN"
export CHART_INFO="$BLUE"
export CHART_WARNING="$ORANGE"
export CHART_CRITICAL="$RED"
