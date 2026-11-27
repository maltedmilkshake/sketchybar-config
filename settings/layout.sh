#!/bin/bash

# ==================================================
# Bar geometry
# ==================================================

export BAR_HEIGHT=30

# Aparte hoogte op het ingebouwde laptopscherm, afgestemd op de notch-menubalk.
export BAR_NOTCH_DISPLAY_HEIGHT=38

export BAR_POSITION="top"
export BAR_PADDING_LEFT=14
export BAR_PADDING_RIGHT=14
export BAR_MARGIN=0
export BAR_Y_OFFSET=0
export BAR_BLUR_RADIUS=0

export BAR_BORDER_WIDTH=0
export BAR_STICKY="on"
export BAR_SHADOW="off"
export BAR_TOPMOST="window"
export BAR_FONT_SMOOTHING="on"

# Alleen de uiterste bovenrand activeert het native menu. De ruime debounce
# voorkomt dat klikken op een SketchyBar-widget per ongeluk omschakelt.
export BAR_TOGGLE_TRIGGER_ZONE=2
export BAR_TOGGLE_MENU_BAR_HEIGHT=50
export BAR_TOGGLE_DEBOUNCE_MS=450
export BAR_TOGGLE_SHOW_OFFSET=-50

# ==================================================
# Native bar gradient
# ==================================================

# Hoofdschakelaar.
# "on"  = helper starten en configuratie toepassen
# "off" = helper stoppen
export BAR_GRADIENT_ENABLED="on"

# Wissel naar "classic" en herlaad SketchyBar om exact terug te keren naar
# de afstelling van vóór de adaptieve materiaaltest.
export BAR_GRADIENT_PROFILE="adaptive"

case "$BAR_GRADIENT_PROFILE" in
  classic)
    # Vastgelegd rollback-profiel: jouw bestaande afstelling.
    export BAR_GRADIENT_HEIGHT_MULTIPLIER="2.8"

    export BAR_GRADIENT_MATERIAL="menu"
    export BAR_GRADIENT_MATERIAL_EMPHASIZED="off"
    export BAR_GRADIENT_MATERIAL_TOP_ALPHA="0.50"
    export BAR_GRADIENT_MATERIAL_MIDDLE_ALPHA="0.225"
    export BAR_GRADIENT_MATERIAL_BOTTOM_ALPHA="0.00"
    export BAR_GRADIENT_MATERIAL_TOP_LOCATION="0.00"
    export BAR_GRADIENT_MATERIAL_MIDDLE_LOCATION="0.60"
    export BAR_GRADIENT_MATERIAL_BOTTOM_LOCATION="1.00"

    export BAR_GRADIENT_SATURATION="1.00"
    export BAR_GRADIENT_CONTRAST="1.00"
    export BAR_GRADIENT_BRIGHTNESS="0.00"
    export BAR_GRADIENT_HIGHLIGHT_COMPRESSION="0.00"

    export BAR_GRADIENT_COLOR="000000"
    export BAR_GRADIENT_TOP_ALPHA="0.09"
    export BAR_GRADIENT_MIDDLE_ALPHA="0.08"
    export BAR_GRADIENT_BOTTOM_ALPHA="0.00"
    export BAR_GRADIENT_TOP_LOCATION="0.00"
    export BAR_GRADIENT_MIDDLE_LOCATION="0.60"
    export BAR_GRADIENT_BOTTOM_LOCATION="1.00"
    ;;

  adaptive)
    # Testprofiel: materiaal en toonregeling zonder uniforme zwarte sluier.
    export BAR_GRADIENT_HEIGHT_MULTIPLIER="2.8"

    # Materialen: menu, header, hud, popover, sidebar, under-window,
    # window of fullscreen.
    export BAR_GRADIENT_MATERIAL="menu"
    export BAR_GRADIENT_MATERIAL_EMPHASIZED="on"

    # Onafhankelijke transparantie en posities van het materiaal/blur-masker.
    export BAR_GRADIENT_MATERIAL_TOP_ALPHA="0.20"
    export BAR_GRADIENT_MATERIAL_MIDDLE_ALPHA="0.15"
    export BAR_GRADIENT_MATERIAL_BOTTOM_ALPHA="0.00"
    export BAR_GRADIENT_MATERIAL_TOP_LOCATION="0.00"
    export BAR_GRADIENT_MATERIAL_MIDDLE_LOCATION="0.60"
    export BAR_GRADIENT_MATERIAL_BOTTOM_LOCATION="1.00"

    # Beeldregeling van het materiaal. Neutrale waarden zijn 1, 1, 0 en 0.
    # Highlight-compressie loopt van 0.0 tot 1.0 en spaart lage tonen.
    export BAR_GRADIENT_SATURATION="3"
    export BAR_GRADIENT_CONTRAST="1"
    export BAR_GRADIENT_BRIGHTNESS="0"
    export BAR_GRADIENT_HIGHLIGHT_COMPRESSION="1"

    # Optionele kleurtint boven het materiaal. Op 0.00 is deze volledig uit.
    export BAR_GRADIENT_COLOR="000000"
    export BAR_GRADIENT_TOP_ALPHA="0.05"
    export BAR_GRADIENT_MIDDLE_ALPHA="0.04"
    export BAR_GRADIENT_BOTTOM_ALPHA="0.00"
    export BAR_GRADIENT_TOP_LOCATION="0.00"
    export BAR_GRADIENT_MIDDLE_LOCATION="0.15"
    export BAR_GRADIENT_BOTTOM_LOCATION="0.30"
    ;;

  *)
    echo "Onbekend BAR_GRADIENT_PROFILE: $BAR_GRADIENT_PROFILE" >&2
    return 1
    ;;
esac

# Plaats de fade één laag onder Finder-desktopiconen. Daardoor blijft hij
# boven de wallpaper, maar achter bestanden, appvensters en SketchyBar.
export BAR_GRADIENT_WINDOW_LEVEL_OFFSET="-1"

# De fade schuift en vervaagt tegelijk met de menubalk.
export BAR_GRADIENT_ANIMATION_DURATION_MS="180"

# Debuglogging is standaard uit.
export BAR_GRADIENT_DEBUG="off"

# ==================================================
# Global system-widget geometry
# ==================================================

export PILL_HEIGHT=26
export PILL_RADIUS=13
export PILL_BORDER_WIDTH=0

# Ruimte tussen volledige widget-pills.
export WIDGET_GAP=8
export WIDGET_GROUP_GAP=14

# Ruimte tussen de buitenrand van een pill en de inhoud.
export PILL_EDGE_PADDING=10

# Ruimte tussen onderdelen binnen één pill.
export COLUMN_GAP=3

# Meters staan standaard rechts; het solo-laptopprofiel verplaatst ze naar
# de vrije linkerkant zodat dynamische controls nooit onder de notch vallen.
export SYSTEM_METERS_POSITION="right"

# ==================================================
# Workspace geometry
# ==================================================

export WORKSPACE_PILL_HEIGHT="$PILL_HEIGHT"
export WORKSPACE_PILL_RADIUS="$PILL_RADIUS"
export WORKSPACE_BORDER_WIDTH="$PILL_BORDER_WIDTH"

# Ruimte tussen afzonderlijke workspace-pills.
export WORKSPACE_GAP=6

# Binnenruimte langs de randen van een workspace-pill.
export WORKSPACE_EDGE_PADDING="$PILL_EDGE_PADDING"

# Ruimte tussen workspacenummer en app-iconen.
export WORKSPACE_COLUMN_GAP="$COLUMN_GAP"

# Vaste breedte van een leeg workspacenummer.
# Gelijk aan de hoogte houdt een lege workspace rond.
export WORKSPACE_NUMBER_WIDTH="$WORKSPACE_PILL_HEIGHT"

# Ruimte die app-iconen intern krijgen.
export WORKSPACE_APPS_PADDING_LEFT="$COLUMN_GAP"
export WORKSPACE_APPS_PADDING_RIGHT="$PILL_EDGE_PADDING"

# Extra binnenruimte voor een actieve workspace met apps.
export WORKSPACE_CONTENT_PADDING_LEFT=4
export WORKSPACE_CONTENT_PADDING_RIGHT=4

# ==================================================
# Shared widget dimensions
# ==================================================

# Drieletterlabels passen hierin zonder de volgende kolom te raken.
export NAME_COLUMN_WIDTH=38

# Veel widgets gebruiken dezelfde breedte voor een statusicoon.
export STATUS_ICON_WIDTH=20

# Gedeelde sparkline-instellingen.
export SPARKLINE_ITEM_WIDTH=dynamic
export SPARKLINE_TEXT_WIDTH=dynamic
export SPARKLINE_EDGE_PADDING=8
export SPARKLINE_LENGTH=8
export SPARKLINE_COLUMNS=5

# ==================================================
# Network widget
# ==================================================

export NETWORK_NAME_WIDTH="$NAME_COLUMN_WIDTH"
export NETWORK_LED_WIDTH=18

export NETWORK_DOWNLOAD_WIDTH=52
export NETWORK_DOWNLOAD_ICON_WIDTH=12
export NETWORK_DOWNLOAD_VALUE_WIDTH=40
export NETWORK_TRANSFER_GAP=4

export NETWORK_UPLOAD_WIDTH=dynamic
export NETWORK_UPLOAD_ICON_WIDTH=12
export NETWORK_UPLOAD_VALUE_WIDTH=dynamic

export NETWORK_DETAILS_DRAWING="on"
export NETWORK_FULL_DRAWING="on"
export NETWORK_MINI_DRAWING="on"
export NETWORK_MINI_WIDTH=28

export NETWORK_UPDATE_INTERVAL=5

# Praktische maxima in bytes per seconde.
# 400 Mbps download ≈ 50 MiB/s.
# 60 Mbps upload ≈ 7,5 MiB/s.
export NETWORK_MAX_DOWNLOAD_BPS=52428800
export NETWORK_MAX_UPLOAD_BPS=7864320

# Onder deze totale snelheid behandelen we de verbinding als idle.
export NETWORK_IDLE_THRESHOLD_BPS=51200

# ==================================================
# CPU widget
# ==================================================

export CPU_NAME_WIDTH="$NAME_COLUMN_WIDTH"
export CPU_VALUE_WIDTH=dynamic

export CPU_SPARKLINE_ITEM_WIDTH="$SPARKLINE_ITEM_WIDTH"
export CPU_SPARKLINE_TEXT_WIDTH="$SPARKLINE_TEXT_WIDTH"
export CPU_SPARKLINE_EDGE_PADDING="$SPARKLINE_EDGE_PADDING"
export CPU_SPARKLINE_DRAWING="on"

export CPU_HISTORY_LENGTH="$SPARKLINE_LENGTH"
# De sparkline is een expliciete 0–50%-zoom; het getal gebruikt 12 samples
# van vijf seconden en representeert dus een zestigsecondenvenster.
export CPU_GRAPH_MAX=50
export CPU_UPDATE_INTERVAL=5
export CPU_AVERAGE_SAMPLES=12
export CPU_GRAPH_SCALE="zoom_0_50"

# ==================================================
# RAM widget
# ==================================================

export MEMORY_NAME_WIDTH="$NAME_COLUMN_WIDTH"
# De langere tekst (bijv. 24.8 GB) krijgt dezelfde optische binnenruimte als
# het kortere CPU-percentage.
export MEMORY_VALUE_WIDTH=dynamic

export MEMORY_SPARKLINE_ITEM_WIDTH="$SPARKLINE_ITEM_WIDTH"
export MEMORY_SPARKLINE_TEXT_WIDTH="$SPARKLINE_TEXT_WIDTH"
export MEMORY_SPARKLINE_EDGE_PADDING="$SPARKLINE_EDGE_PADDING"
export MEMORY_SPARKLINE_DRAWING="on"

export MEMORY_HISTORY_LENGTH="$SPARKLINE_LENGTH"
export MEMORY_UPDATE_INTERVAL=5

# Minimaal dynamisch bereik van de RAM-sparkline,
# uitgedrukt in procentpunten.
export MEMORY_SPARKLINE_MIN_RANGE=2

# Media: refresh interval and how long title and artist may get.
export MEDIA_UPDATE_INTERVAL=5
export MEDIA_TITLE_MAX_CHARS=28
export MEDIA_META_MAX_CHARS=22

# ==================================================
# Volume widget
# ==================================================

export VOLUME_NAME_WIDTH="$NAME_COLUMN_WIDTH"
export VOLUME_ICON_WIDTH=32
export VOLUME_VALUE_WIDTH=dynamic
# Volume komt direct via volume_change binnen. Nul schakelt alleen de polling uit.
export VOLUME_UPDATE_INTERVAL=0
export VOLUME_COLLAPSE_WHEN_MUTED="off"
export VOLUME_STATE_FILE="/tmp/sketchybar_volume_state_${UID}"
export AUDIO_STATUS_PROJECT_DIR="$CONFIG_DIR/native/AudioStatusReader"
export AUDIO_STATUS_READER="$AUDIO_STATUS_PROJECT_DIR/bin/audio-status-reader"
# Waargenomen geluidsdrukschatting voor AirPods Pro 3. Dit zijn bewust losse
# controls, zodat een persoonlijke referentiemeting later eenvoudig als
# offset of aangepaste curve kan worden verwerkt.
export AIRPODS_MODEL="airpods_pro_3"
export AIRPODS_HIERARCHICAL_IMAGE="$HOME/.config/sketchybar/assets/airpods-pro-hierarchical.png"
export AIRPODS_HIERARCHICAL_IMAGE_SCALE="0.19"
export DUET_INTERFACE_IMAGE="$HOME/.config/sketchybar/assets/duet-audio-interface.png"
export DUET_INTERFACE_IMAGE_SCALE="0.18"
export DUET_MONITOR_MAX_SPL_DB=119
export DUET_MONITOR_TRIM_DB=-10
export DUET_LISTENING_DISTANCE_M=1.30
export AIRPODS_PRO_3_SPL_FLOOR_DB=45
export AIRPODS_PRO_3_SPL_CEILING_DB=100
export AIRPODS_PRO_3_SPL_CURVE=0.85
export VOLUME_LEVEL_ELEVATED_DB=80
export VOLUME_LEVEL_HIGH_DB=85
export VOLUME_LEVEL_CRITICAL_DB=90
export AIRPODS_PRO_3_SPL_OFFSET_DB=0

# ==================================================
# Battery widget
# ==================================================

export BATTERY_NAME_WIDTH="$NAME_COLUMN_WIDTH"
export BATTERY_ICON_WIDTH=36
export BATTERY_VALUE_WIDTH=48
export BATTERY_VALUE_DRAWING="on"
export BATTERY_WIDGET_DRAWING="on"
export BATTERY_UPDATE_INTERVAL=60

# ==================================================
# Clock widget
# ==================================================

export CLOCK_DATE_WIDTH=90
export CLOCK_TIME_WIDTH=60

# Datum/tijd staat iets dichter tegen het weer aan dan de overige widgets.
export CLOCK_WEATHER_GAP="$WIDGET_GAP"
export CLOCK_UPDATE_INTERVAL=10

# ==================================================
# Weather widget
# ==================================================

# Set your own fallback location in settings/local.sh.
export WEATHER_LATITUDE="${WEATHER_LATITUDE:-}"
export WEATHER_LONGITUDE="${WEATHER_LONGITUDE:-}"
export WEATHER_TIMEZONE="auto"
export WEATHER_ICON_WIDTH=38
export WEATHER_VALUE_WIDTH=44
export WEATHER_UPDATE_INTERVAL=900
export WEATHER_CACHE_FILE="/tmp/sketchybar_weather_cache"

# ==================================================
# Resource- en energieprofielen
# ==================================================

# De normale fallback voor workspace-events hoeft slechts af en toe te lopen.
export WORKSPACE_UPDATE_INTERVAL=30

# Energieprofiel: uitsluitend actief onder 20% terwijl Battery Power actief is.
export ENERGY_PROFILE_BATTERY_THRESHOLD=20
export ENERGY_CPU_UPDATE_INTERVAL=15
export ENERGY_MEMORY_UPDATE_INTERVAL=15
export ENERGY_NETWORK_UPDATE_INTERVAL=15
export ENERGY_WORKSPACE_UPDATE_INTERVAL=120
export ENERGY_VOLUME_UPDATE_INTERVAL=0
export ENERGY_BATTERY_UPDATE_INTERVAL=30
export ENERGY_CLOCK_UPDATE_INTERVAL=20
export CAPPUCCINO_UPDATE_INTERVAL=30
export CAPPUCCINO_PADDING_LEFT=7
export CAPPUCCINO_PADDING_RIGHT=7
export ENERGY_WEATHER_UPDATE_INTERVAL=1800

# Permanente slimme regels. Alleen langdurige systeembrede belasting telt.
export CPU_PRESSURE_REDUCED_PERCENT=50
export CPU_PRESSURE_REDUCED_SECONDS=60
export CPU_PRESSURE_CRITICAL_PERCENT=75
export CPU_PRESSURE_CRITICAL_SECONDS=30
export CPU_PRESSURE_RECOVERY_PERCENT=30
export CPU_PRESSURE_RECOVERY_SECONDS=180

export PRESSURE_MEMORY_UPDATE_INTERVAL=60
export PRESSURE_NETWORK_UPDATE_INTERVAL=15
export PRESSURE_WORKSPACE_UPDATE_INTERVAL=120
export PRESSURE_WEATHER_UPDATE_INTERVAL=1800

# In critical mode blijven CPU, batterij, klok en volume actief. De zware
# workspace-, weer- en andere pollers pauzeren tot het systeem hersteld is.
export CRITICAL_MEMORY_UPDATE_INTERVAL=120
export CRITICAL_NETWORK_UPDATE_INTERVAL=30

# ==================================================
# Front-app widget
# ==================================================

export FRONT_APP_ICON_WIDTH=24

export FRONT_APP_ICON_PADDING_LEFT=6
export FRONT_APP_ICON_PADDING_RIGHT=3
export FRONT_APP_LABEL_PADDING_LEFT=2
export FRONT_APP_LABEL_PADDING_RIGHT=7

# ==================================================
# Apple/menu area
# ==================================================

export APPLE_ITEM_WIDTH=32
export APPLE_PADDING_LEFT=8
export APPLE_PADDING_RIGHT=8

# ==================================================
# Solo MacBook profile
# ==================================================

if [[ "$SKETCHYBAR_DISPLAY_PROFILE" == "solo_builtin" ]]; then
  # Onafhankelijke buitenmarges voor het ingebouwde scherm.
  export BAR_PADDING_LEFT=12
  export BAR_PADDING_RIGHT=14

  # Behoud NET + status-led, maar verberg de twee brede snelheidskolommen.
  # Daardoor begint de rechtergroep ruim rechts van de notch.
  export NETWORK_DETAILS_DRAWING="off"
  export NETWORK_FULL_DRAWING="off"

  # Op het ingebouwde scherm communiceert alleen het dynamische icoon de
  # batterijstatus; het exacte percentage blijft voor het externe profiel.
  export BATTERY_VALUE_DRAWING="off"

  export CLOCK_DATE_WIDTH=90
  export VOLUME_COLLAPSE_WHEN_MUTED="on"
  export CPU_SPARKLINE_DRAWING="off"
  export MEMORY_SPARKLINE_DRAWING="off"
fi

# Desktop Mac (mini/Studio) with one display: no notch and no battery.
if [[ "$SKETCHYBAR_DISPLAY_PROFILE" == "mini_virtual" ]]; then
  export BAR_NOTCH_DISPLAY_HEIGHT="$BAR_HEIGHT"
  export BAR_PADDING_LEFT=12
  export BAR_PADDING_RIGHT=12
  export BATTERY_WIDGET_DRAWING="off"
fi

# With an external display stacked above the laptop, y=-50 of the built-in bar
# lands inside the external one. Show the bar in place instead of sliding in.
if [[ "$SKETCHYBAR_DISPLAY_PROFILE" == "macbook_multi" ]]; then
  export BAR_TOGGLE_SHOW_OFFSET=0
fi


# The built-in bar always gets the compact network and meter variants. The
# volledige varianten blijven voor het externe scherm; in solomodus zijn ze uit.
export METERS_FULL_DRAWING=on
export METERS_MINI_DRAWING=on
if [[ "$BUILTIN_DISPLAY_ID" == "0" ]]; then
  export METERS_MINI_DRAWING=off
  export NETWORK_MINI_DRAWING="off"
fi

if [[ "$EXTERNAL_DISPLAY_ID" == "0" ]]; then
  export METERS_FULL_DRAWING=off
  export CPU_SPARKLINE_DRAWING="off"
  export MEMORY_SPARKLINE_DRAWING="off"
  export NETWORK_FULL_DRAWING="off"
fi
