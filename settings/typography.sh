#!/bin/bash


# ==================================================
# Font families
# ==================================================

export FONT_TEXT="SF Pro Text"
export FONT_SYMBOL="SF Pro"
export FONT_MONO="SF Mono"
export FONT_APP="sketchybar-app-font"

# ==================================================
# Global font sizes
# ==================================================

export FONT_SIZE_WIDGET_NAME=12
export FONT_SIZE_VALUE=14
export FONT_SIZE_BODY=13
export FONT_SIZE_SMALL=12

export FONT_SIZE_STATUS_ICON=14
export FONT_SIZE_LARGE_STATUS_ICON=14

export FONT_SIZE_APP_ICON=13.5
export FONT_SIZE_WORKSPACE_APP_ICON=13.5
export FONT_SIZE_WORKSPACE_NUMBER=14

export FONT_SIZE_SPARKLINE=11

export FONT_SIZE_FRONT_APP=13
export FONT_SIZE_CLOCK_DATE=13.3
export FONT_SIZE_CLOCK_TIME=13.3

export FONT_SIZE_APPLE=17

# ==================================================
# Global font weights
# ==================================================

export FONT_WEIGHT_WIDGET_NAME="Medium"
export FONT_WEIGHT_VALUE="Medium"
export FONT_WEIGHT_BODY="Semibold"
export FONT_WEIGHT_SMALL="Semibold"

export FONT_WEIGHT_EMPHASIS="Semibold"

export FONT_WEIGHT_STATUS_ICON="Medium"
export FONT_WEIGHT_LARGE_STATUS_ICON="Semibold"

export FONT_WEIGHT_SPARKLINE="Medium"

export FONT_WEIGHT_WORKSPACE="Semibold"
export FONT_WEIGHT_FRONT_APP="Semibold"
export FONT_WEIGHT_CLOCK_TIME="Light"

# ==================================================
# Shared complete font strings
# ==================================================

export FONT_WIDGET_NAME="$FONT_TEXT:$FONT_WEIGHT_WIDGET_NAME:$FONT_SIZE_WIDGET_NAME"
export FONT_VALUE="$FONT_TEXT:$FONT_WEIGHT_VALUE:$FONT_SIZE_VALUE"
export FONT_BODY="$FONT_TEXT:$FONT_WEIGHT_BODY:$FONT_SIZE_BODY"
export FONT_SMALL="$FONT_TEXT:$FONT_WEIGHT_SMALL:$FONT_SIZE_SMALL"
export FONT_EMPHASIS="$FONT_TEXT:$FONT_WEIGHT_EMPHASIS:$FONT_SIZE_BODY"

export FONT_STATUS_ICON="$FONT_SYMBOL:$FONT_WEIGHT_STATUS_ICON:$FONT_SIZE_STATUS_ICON"
export FONT_LARGE_STATUS_ICON="$FONT_SYMBOL:$FONT_WEIGHT_LARGE_STATUS_ICON:$FONT_SIZE_LARGE_STATUS_ICON"

export FONT_SPARKLINE="$FONT_MONO:$FONT_WEIGHT_SPARKLINE:$FONT_SIZE_SPARKLINE"

export FONT_APP_ICON="$FONT_APP:Regular:$FONT_SIZE_APP_ICON"
export FONT_WORKSPACE_APP_ICON="$FONT_APP:Regular:$FONT_SIZE_WORKSPACE_APP_ICON"

# ==================================================
# Network widget
# ==================================================

export FONT_NETWORK_NAME="$FONT_WIDGET_NAME"
export FONT_NETWORK_LED="$FONT_LARGE_STATUS_ICON"
export FONT_NETWORK_ARROW="$FONT_TEXT:Regular:11"
export FONT_NETWORK_VALUE="$FONT_VALUE"

# ==================================================
# CPU widget
# ==================================================

export FONT_CPU_NAME="$FONT_WIDGET_NAME"
export FONT_CPU_VALUE="$FONT_VALUE"
export FONT_CPU_SPARKLINE="$FONT_SPARKLINE"

# ==================================================
# RAM widget
# ==================================================

export FONT_MEMORY_NAME="$FONT_WIDGET_NAME"
export FONT_MEMORY_VALUE="$FONT_VALUE"
export FONT_MEMORY_SPARKLINE="$FONT_SPARKLINE"

# ==================================================
# Volume widget
# ==================================================

export FONT_VOLUME_NAME="$FONT_WIDGET_NAME"
export FONT_VOLUME_ICON="$FONT_STATUS_ICON"
export FONT_AIRPODS_ICON="$FONT_TEXT:Regular:12"
export FONT_VOLUME_VALUE="$FONT_VALUE"

# ==================================================
# Battery widget
# ==================================================

export FONT_BATTERY_NAME="$FONT_WIDGET_NAME"
export FONT_BATTERY_ICON="$FONT_STATUS_ICON"
export FONT_BATTERY_VALUE="$FONT_VALUE"

# ==================================================
# Clock widget
# ==================================================

export FONT_CLOCK_DATE="$FONT_TEXT:$FONT_WEIGHT_CLOCK_TIME:$FONT_SIZE_CLOCK_DATE"
export FONT_CLOCK_TIME="$FONT_TEXT:$FONT_WEIGHT_CLOCK_TIME:$FONT_SIZE_CLOCK_TIME"

# ==================================================
# Cappuccino
# ==================================================

export FONT_CAPPUCCINO_ICON="$FONT_SYMBOL:Regular:17"
export FONT_CAPPUCCINO_VALUE="$FONT_TEXT:$FONT_WEIGHT_SMALL:11"

# ==================================================
# Weather widget
# ==================================================

export FONT_WEATHER_ICON="$FONT_STATUS_ICON"
export FONT_WEATHER_VALUE="$FONT_VALUE"

# ==================================================
# Workspaces
# ==================================================

export FONT_WORKSPACE_NUMBER="$FONT_TEXT:$FONT_WEIGHT_WORKSPACE:$FONT_SIZE_WORKSPACE_NUMBER"
export FONT_WORKSPACE_APPS="$FONT_WORKSPACE_APP_ICON"
export FONT_APPLE="Helvetica Neue:Bold:$FONT_SIZE_APPLE"

# ==================================================
# Front app
# ==================================================

export FONT_FRONT_APP_ICON="$FONT_APP:Regular:$FONT_SIZE_APP_ICON"
export FONT_FRONT_APP_LABEL="$FONT_TEXT:$FONT_WEIGHT_FRONT_APP:$FONT_SIZE_FRONT_APP"

# ==================================================
# Compatibility aliases
# ==================================================

export TEXT_SIZE="$FONT_SIZE_VALUE"
export SMALL_TEXT_SIZE="$FONT_SIZE_SMALL"
export ICON_SIZE="$FONT_SIZE_STATUS_ICON"
export APP_ICON_SIZE="$FONT_SIZE_APP_ICON"
