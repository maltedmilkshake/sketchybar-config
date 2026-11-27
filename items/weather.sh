CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/settings/init.sh"

# Clicking opens the macOS Weather app.
WEATHER_COMMAND="open -a Weather"

sketchybar --add item weather.icon right \
  --set weather.icon \
    width=dynamic \
    icon="􀇔" \
    icon.font="$FONT_WEATHER_ICON" \
    icon.color="$WEATHER_ICON_COLOR" \
    icon.width=dynamic \
    icon.align=center \
    icon.padding_left="$PILL_EDGE_PADDING" \
    icon.padding_right=8 \
    label.drawing=off \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    click_script="$WEATHER_COMMAND"

sketchybar --add item weather.value right \
  --set weather.value \
    width=dynamic \
    icon.drawing=off \
    label="--°" \
    label.font="$FONT_WEATHER_VALUE" \
    label.color="$WEATHER_VALUE_COLOR" \
    label.width=dynamic \
    label.align=center \
    label.padding_left=3 \
    label.padding_right="$PILL_EDGE_PADDING" \
    background.drawing=off \
    padding_left=0 \
    padding_right=0 \
    update_freq="$WEATHER_UPDATE_INTERVAL" \
    updates=when_shown \
    script="$SKETCHYBAR_PLUGINS_DIR/weather.sh" \
    click_script="$WEATHER_COMMAND" \
  --subscribe weather.value \
    bar_wake_refresh

widget_add_pill weather \
  weather.icon \
  weather.value

widget_add_gap weather right
