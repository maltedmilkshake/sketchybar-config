#!/bin/bash


# ==================================================
# Curves
# linear, quadratic, tanh, sin, exp, circ
# ==================================================

export ANIMATION_CURVE_DEFAULT="tanh"
export ANIMATION_CURVE_PULSE="sin"
export ANIMATION_CURVE_WORKSPACE="sin"

# Duration is in frames; ongeveer duration / 60 seconden.
export ANIMATION_DURATION_FAST=6
export ANIMATION_DURATION_DEFAULT=10
export ANIMATION_DURATION_SLOW=14

export NETWORK_PULSE_UP_DURATION=6
export NETWORK_PULSE_DOWN_DURATION=8
export NETWORK_PULSE_PAUSE=0.10

# ==================================================
# Dynamische widgets
# ==================================================

# Opties: macos, subtle, slide of off. Alle dynamische widgets gebruiken
# hetzelfde profiel, zodat ze als één macOS-systeem voelen.
export WIDGET_ANIMATION_STYLE="macos"

case "$WIDGET_ANIMATION_STYLE" in
  macos)
    export WIDGET_ANIMATION_CURVE="tanh"
    export WIDGET_ANIMATION_DURATION=20
    export WIDGET_ANIMATION_STATUS_DURATION=10
    export WIDGET_ANIMATION_Y_OFFSET=0
    ;;

  subtle)
    export WIDGET_ANIMATION_CURVE="tanh"
    export WIDGET_ANIMATION_DURATION=9
    export WIDGET_ANIMATION_STATUS_DURATION=6
    export WIDGET_ANIMATION_Y_OFFSET=0
    ;;

  slide)
    export WIDGET_ANIMATION_CURVE="sin"
    export WIDGET_ANIMATION_DURATION=16
    export WIDGET_ANIMATION_STATUS_DURATION=10
    export WIDGET_ANIMATION_Y_OFFSET=-5
    ;;

  off)
    export WIDGET_ANIMATION_CURVE="linear"
    export WIDGET_ANIMATION_DURATION=0
    export WIDGET_ANIMATION_STATUS_DURATION=0
    export WIDGET_ANIMATION_Y_OFFSET=0
    ;;

  *)
    echo "Onbekende WIDGET_ANIMATION_STYLE: $WIDGET_ANIMATION_STYLE" >&2
    return 1
    ;;
esac

