#!/bin/bash
# Copy to settings/local.sh (ignored by git) and fill in your own values.

# Fallback weather location when CoreLocationCLI is not installed or allowed.
export WEATHER_LATITUDE=""
export WEATHER_LONGITUDE=""
export WEATHER_TIMEZONE="auto"

# Optional: your speaker setup for the estimated listening level in the volume widget.
# export DUET_LISTENING_DISTANCE_M="1.3"
