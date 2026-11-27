#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

# Eén richting voor lifecycle-events: system_woke wordt gededupliceerd en
# vertaald naar een gericht refresh-event. Widgets publiceren dit event niet.
sketchybar --add event bar_wake_refresh
sketchybar --add event bar_session_unlocked com.apple.screenIsUnlocked
sketchybar --add event bar_screensaver_stopped com.apple.screensaver.didstop

# ==================================================
# Load system widgets
# ==================================================

source "$CONFIG_DIR/items/media.sh"
source "$CONFIG_DIR/items/network.sh"
source "$CONFIG_DIR/items/cpu.sh"
source "$CONFIG_DIR/items/memory.sh"
source "$CONFIG_DIR/items/volume.sh"
source "$CONFIG_DIR/items/battery.sh"
source "$CONFIG_DIR/items/weather.sh"
source "$CONFIG_DIR/items/cappuccino.sh"
source "$CONFIG_DIR/items/clock.sh"

sketchybar --add item bar.lifecycle.recovery right \
  --set bar.lifecycle.recovery \
    drawing=off \
    updates=on \
    script="$CONFIG_DIR/plugins/lifecycle.sh" \
  --subscribe bar.lifecycle.recovery system_woke bar_session_unlocked bar_screensaver_stopped

# Herstel een ontbrekende fade/menu-helper ook na opnieuw verbinden.
sketchybar --add item bar.bar.health right \
  --set bar.bar.health \
    drawing=off \
    update_freq=15 \
    updates=on \
    script="$CONFIG_DIR/plugins/bar_health.sh" \
  --subscribe bar.bar.health bar_wake_refresh

# ==================================================
# Definitieve rechtervolgorde
#
# Rechts gepositioneerde items worden visueel omgekeerd geplaatst.
# Default: MEDIA · NET · CPU · RAM · VOL · BAT · COFFEE · WEATHER · CLOCK
# ==================================================

source "$CONFIG_DIR/helpers/order_widgets.sh"
