#!/bin/bash


# ==================================================
# Base colors
# ARGB: 0xAARRGGBB
# ==================================================

export TRANSPARENT=0x00000000

# Menubalk
export BAR_COLOR="$TRANSPARENT"

# Subtiele macOS-achtige menubalkgroepen.
export WIDGET_BG_COLOR=0x501c1c1e
export WIDGET_BG_ACTIVE=0x36FFFFFF
export WIDGET_BORDER_COLOR="$TRANSPARENT"

# Shared menu surface: translucent, blurred, with a restrained native-like rim.
export MENU_BG_COLOR=0xd0222226
export MENU_BORDER_COLOR=0x55ffffff
export MENU_SELECTION_COLOR=0xff1859bc

# Tekst
export TEXT_COLOR=0xffffffff
export MUTED_COLOR=0xffd1d1d6
export DIMMED_COLOR=0x99ffffff

# Primaire accentkleur
export ACCENT_COLOR=0xbb0a84ff
export ACCENT_COLOR_MEDIUM=0xbb0a84ff
export ACCENT_COLOR_LOW=0x770a84ff

# Normale items: geen zichtbare achtergrond.
export ITEM_BACKGROUND_COLOR=0x00000000
export ITEM_BORDER_COLOR=0x00000000

# Subtiele glaslaag voor informatieve widgets.
export GLASS_BACKGROUND_COLOR=0x10FFFFFF
export GLASS_BORDER_COLOR=0x14FFFFFF

# Sterkere glaslaag voor actieve of belangrijke onderdelen.
export ACTIVE_BACKGROUND_COLOR=0x30FFFFFF
export ACTIVE_BORDER_COLOR=0x38FFFFFF

# ==================================================
# Status colors
# ==================================================

export RED=0xffff453a
export ORANGE=0xffff9f0a
export YELLOW=0xffffd60a
export GREEN=0xff30d158
export MINT=0xff63e6e2
export CYAN=0xff64d2ff
export BLUE="$ACCENT_COLOR"
export INDIGO=0xff5e5ce6
export PURPLE=0xffbf5af2
export PINK=0xffff375f

# Gedempte versies
export RED_LOW=0x77ff453a
export ORANGE_LOW=0x77ff9f0a
export GREEN_LOW=0x7730d158
export CYAN_LOW=0x7764d2ff
export PURPLE_LOW=0x77bf5af2

# ==================================================
# Shared graph colors
# ==================================================

export GRAPH_COLOR="$ACCENT_COLOR"
export GRAPH_WARNING_COLOR="$ORANGE"
export GRAPH_CRITICAL_COLOR="$RED"

# ==================================================
# Workspace colors
# ==================================================

export WORKSPACE_BG_COLOR="$WIDGET_BG_COLOR"
export WORKSPACE_BG_ACTIVE="$WIDGET_BG_ACTIVE"

export WORKSPACE_BORDER_COLOR="$WIDGET_BORDER_COLOR"
export WORKSPACE_BORDER_ACTIVE="$TRANSPARENT"

export WORKSPACE_TEXT_COLOR="$MUTED_COLOR"
export WORKSPACE_TEXT_ACTIVE="$TEXT_COLOR"

export WORKSPACE_APP_COLOR="$MUTED_COLOR"
export WORKSPACE_APP_ACTIVE="$TEXT_COLOR"

export APPLE_ICON_COLOR="$TEXT_COLOR"
# ==================================================
# Front app
# ==================================================

export FRONT_APP_BG_COLOR="$WIDGET_BG_COLOR"
export FRONT_APP_BORDER_COLOR="$WIDGET_BORDER_COLOR"

export FRONT_APP_ICON_COLOR="$TEXT_COLOR"
export FRONT_APP_TEXT_COLOR="$TEXT_COLOR"

# ==================================================
# CPU widget
# ==================================================

export CPU_GRAPH_COLOR="$ACCENT_COLOR"
export CPU_WARNING_COLOR="$ORANGE"
export CPU_CRITICAL_COLOR="$RED"

export CPU_NAME_COLOR="$MUTED_COLOR"
export CPU_VALUE_COLOR="$TEXT_COLOR"

# ==================================================
# RAM widget
# ==================================================

export MEMORY_GRAPH_COLOR="$ACCENT_COLOR"
export MEMORY_WARNING_COLOR="$ORANGE"
export MEMORY_CRITICAL_COLOR="$RED"

export MEMORY_NAME_COLOR="$MUTED_COLOR"
export MEMORY_VALUE_COLOR="$TEXT_COLOR"

# ==================================================
# Network direction + intensity
# ==================================================

# Download: paars
export NETWORK_DOWNLOAD_LOW=0x77bf5af2
export NETWORK_DOWNLOAD_MEDIUM=0xbbbf5af2
export NETWORK_DOWNLOAD_HIGH=0xffbf5af2
export NETWORK_DOWNLOAD_PULSE=0xffd8a8ff

# Upload: oranje
export NETWORK_UPLOAD_LOW=0x77ff9f0a
export NETWORK_UPLOAD_MEDIUM=0xbbff9f0a
export NETWORK_UPLOAD_HIGH=0xffff9f0a
export NETWORK_UPLOAD_PULSE=0xffffc866

# Download + upload tegelijk: cyaan
export NETWORK_BOTH_LOW=0x7764d2ff
export NETWORK_BOTH_MEDIUM=0xbb64d2ff
export NETWORK_BOTH_HIGH=0xff64d2ff
export NETWORK_BOTH_PULSE=0xffb5f3ff

export NETWORK_IDLE_COLOR="$MUTED_COLOR"
export NETWORK_OFFLINE_COLOR="$RED"

export NETWORK_NAME_COLOR="$MUTED_COLOR"
export NETWORK_VALUE_COLOR="$TEXT_COLOR"
export NETWORK_ARROW_COLOR="$MUTED_COLOR"

# ==================================================
# Media widget
# ==================================================

export MEDIA_ICON_COLOR="$TEXT_COLOR"
export MEDIA_TITLE_COLOR="$TEXT_COLOR"
export MEDIA_META_COLOR="$MUTED_COLOR"

# ==================================================
# Volume widget
# ==================================================

export VOLUME_NAME_COLOR="$MUTED_COLOR"
export VOLUME_ICON_COLOR="$TEXT_COLOR"
export VOLUME_VALUE_COLOR="$TEXT_COLOR"
export VOLUME_MUTED_COLOR="$MUTED_COLOR"

# ==================================================
# Battery widget
# ==================================================

export BATTERY_NAME_COLOR="$MUTED_COLOR"
export BATTERY_ICON_COLOR="$TEXT_COLOR"
export BATTERY_VALUE_COLOR="$TEXT_COLOR"

export BATTERY_CHARGING_COLOR="$GREEN"
export BATTERY_WARNING_COLOR="$ORANGE"
export BATTERY_CRITICAL_COLOR="$RED"
export BATTERY_WARNING_BACKGROUND=0x40ff9f0a
export BATTERY_CRITICAL_BACKGROUND=0x48ff453a

# ==================================================
# Clock widget
# ==================================================

export CLOCK_DATE_COLOR="$TEXT_COLOR"
export CLOCK_TIME_COLOR="$TEXT_COLOR"

# ==================================================
# Cappuccino / tijdelijk wakker blijven
# ==================================================

export CAPPUCCINO_OFF_COLOR="$DIMMED_COLOR"
export CAPPUCCINO_ACTIVE_COLOR="$TEXT_COLOR"
export CAPPUCCINO_OFF_BACKGROUND="$WIDGET_BG_COLOR"
export CAPPUCCINO_2H_BACKGROUND=0x6630d158
export CAPPUCCINO_4H_BACKGROUND=0x665e5ce6

# ==================================================
# Weather widget
# ==================================================

export WEATHER_ICON_COLOR="$MUTED_COLOR"
export WEATHER_VALUE_COLOR="$TEXT_COLOR"

# AirPods hearing-level indicatie. De alpha wordt door de volumeplugin live
# berekend; deze waarden zijn alleen de RGB-kleuren van veilig naar luid.
export VOLUME_LEVEL_SAFE_RGB="30d158"
export VOLUME_LEVEL_ELEVATED_RGB="ffd60a"
export VOLUME_LEVEL_HIGH_RGB="ff9f0a"
export VOLUME_LEVEL_CRITICAL_RGB="ff453a"

# ==================================================
# Apple/menu item
# ==================================================

export APPLE_ICON_COLOR="$TEXT_COLOR"

# ==================================================
# Compatibility aliases
#
# Tijdelijk behouden totdat alle oude bestanden zijn
# gemigreerd naar de nieuwe variabelen.
# ==================================================

export ITEM_BG_COLOR="$WIDGET_BG_COLOR"
export ITEM_BG_ACTIVE="$WIDGET_BG_ACTIVE"
export BORDER_COLOR="$WIDGET_BORDER_COLOR"

export NETWORK_DOWNLOAD="$NETWORK_DOWNLOAD_HIGH"
export NETWORK_UPLOAD="$NETWORK_UPLOAD_HIGH"

export NETWORK_BIDIRECTIONAL="$NETWORK_BOTH_HIGH"
export NETWORK_BIDIRECTIONAL_LOW="$NETWORK_BOTH_LOW"
export NETWORK_BIDIRECTIONAL_MEDIUM="$NETWORK_BOTH_MEDIUM"
