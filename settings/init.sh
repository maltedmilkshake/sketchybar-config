#!/bin/bash

SETTINGS_DIR="$HOME/.config/sketchybar/settings"

export SKETCHYBAR_DISPLAY_PROFILE_FILE="${SKETCHYBAR_DISPLAY_PROFILE_FILE:-/tmp/sketchybar_display_profile_${UID}}"
export SKETCHYBAR_DISPLAY_TARGETS_FILE="${SKETCHYBAR_DISPLAY_TARGETS_FILE:-/tmp/sketchybar_display_targets_${UID}}"
if [[ -z "${SKETCHYBAR_DISPLAY_PROFILE:-}" ]]; then
  if [[ -r "$SKETCHYBAR_DISPLAY_PROFILE_FILE" ]]; then
    SKETCHYBAR_DISPLAY_PROFILE="$(cat "$SKETCHYBAR_DISPLAY_PROFILE_FILE")"
  else
    SKETCHYBAR_DISPLAY_PROFILE="standard"
  fi
fi
export SKETCHYBAR_DISPLAY_PROFILE

export BUILTIN_DISPLAY_ID=0
export EXTERNAL_DISPLAY_ID=0
if [[ -r "$SKETCHYBAR_DISPLAY_TARGETS_FILE" ]]; then
  source "$SKETCHYBAR_DISPLAY_TARGETS_FILE"
  export BUILTIN_DISPLAY_ID="$builtin_display_id"
  export EXTERNAL_DISPLAY_ID="$external_display_id"
fi

source "$SETTINGS_DIR/theme.sh"
source "$SETTINGS_DIR/layout.sh"
source "$SETTINGS_DIR/typography.sh"
source "$SETTINGS_DIR/animations.sh"
source "$SETTINGS_DIR/charts.sh"

# Your own values (location, overrides) live in settings/local.sh, which git ignores.
if [[ -r "$SETTINGS_DIR/local.sh" ]]; then
  source "$SETTINGS_DIR/local.sh"
fi

# Algemene locatievariabelen
export SKETCHYBAR_CONFIG_DIR="$HOME/.config/sketchybar"
export SKETCHYBAR_ITEMS_DIR="$SKETCHYBAR_CONFIG_DIR/items"
export SKETCHYBAR_PLUGINS_DIR="$SKETCHYBAR_CONFIG_DIR/plugins"
export SKETCHYBAR_HELPERS_DIR="$SKETCHYBAR_CONFIG_DIR/helpers"
