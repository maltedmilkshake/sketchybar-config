#!/bin/bash

CONFIG_DIR="$HOME/.config/sketchybar"

source "$CONFIG_DIR/settings/init.sh"

WORKSPACE_IDS=(1 2 3 4 5 6 7)

# Custom event waarmee AeroSpace alle workspacecomponenten ververst.
sketchybar --add event aerospace_workspace_change

# --------------------------------------------------
# Apple-logo
# --------------------------------------------------

sketchybar --add item apple left \
  --set apple \
    width="$APPLE_ITEM_WIDTH" \
    icon="" \
    icon.font="$FONT_APPLE" \
    icon.color="$APPLE_ICON_COLOR" \
    icon.align=center \
    icon.padding_left="$APPLE_PADDING_LEFT" \
    icon.padding_right="$APPLE_PADDING_RIGHT" \
    label.drawing=off \
    background.drawing=off \
    popup.align=left \
    popup.background.color="$WIDGET_BG_COLOR" \
    popup.background.border_width=1 \
    popup.background.border_color="$WIDGET_BORDER_COLOR" \
    popup.background.corner_radius=10 \
    padding_left=0 \
    padding_right=0 \
    click_script="$SKETCHYBAR_PLUGINS_DIR/apple_menu.sh toggle"

sketchybar --add item apple.settings popup.apple \
  --set apple.settings \
    icon="􀍟" \
    icon.color="$MUTED_COLOR" \
    label="System Settings" \
    background.height=34 \
    click_script="$SKETCHYBAR_PLUGINS_DIR/apple_menu.sh settings"

sketchybar --add item apple.activity popup.apple \
  --set apple.activity \
    icon="􀒓" \
    icon.color="$CYAN" \
    label="Activity Monitor" \
    background.height=34 \
    click_script="$SKETCHYBAR_PLUGINS_DIR/apple_menu.sh activity"

sketchybar --add item apple.sleep popup.apple \
  --set apple.sleep \
    icon="􀆺" \
    icon.color="$PURPLE" \
    label="Sleep display" \
    background.height=34 \
    click_script="$SKETCHYBAR_PLUGINS_DIR/apple_menu.sh sleep"

# --------------------------------------------------
# Workspaces
# --------------------------------------------------

for sid in "${WORKSPACE_IDS[@]}"; do
  # Vast workspacecijfer.
  sketchybar --add item "workspace.number.$sid" left \
    --set "workspace.number.$sid" \
      width="$WORKSPACE_NUMBER_WIDTH" \
      icon.drawing=off \
      label="$sid" \
      label.font="$FONT_WORKSPACE_NUMBER" \
      label.color="$WORKSPACE_TEXT_COLOR" \
      label.width="$WORKSPACE_NUMBER_WIDTH" \
      label.align=center \
      label.y_offset=0 \
      label.padding_left=0 \
      label.padding_right=0 \
      background.drawing=off \
      padding_left=0 \
      padding_right=0 \
      click_script="/bin/bash $SKETCHYBAR_PLUGINS_DIR/workspace_click.sh $sid"

  # Dynamische app-iconen.
  sketchybar --add item "workspace.apps.$sid" left \
    --set "workspace.apps.$sid" \
      icon.drawing=off \
      label="" \
      label.font="$FONT_WORKSPACE_APPS" \
      label.color="$WORKSPACE_APP_COLOR" \
      label.y_offset=-1 \
      label.padding_left="$WORKSPACE_APPS_PADDING_LEFT" \
      label.padding_right="$WORKSPACE_APPS_PADDING_RIGHT" \
      background.drawing=off \
      padding_left=0 \
      padding_right=0 \
      drawing=off \
      click_script="/bin/bash $SKETCHYBAR_PLUGINS_DIR/workspace_click.sh $sid"

  # Gezamenlijke capsule rond cijfer en app-iconen.
  sketchybar --add bracket "workspace.$sid" \
      "workspace.number.$sid" \
      "workspace.apps.$sid" \
    --set "workspace.$sid" \
      background.drawing=on \
      background.color="$WORKSPACE_BG_COLOR" \
      background.height="$WORKSPACE_PILL_HEIGHT" \
      background.corner_radius="$WORKSPACE_PILL_RADIUS" \
      background.border_width="$WORKSPACE_BORDER_WIDTH" \
      background.border_color="$WORKSPACE_BORDER_COLOR" \
      padding_left=0 \
      padding_right=0 \
      click_script="/bin/bash $SKETCHYBAR_PLUGINS_DIR/workspace_click.sh $sid"

  # Per-display selection overlay: pair tint remains shared on all displays.
  sketchybar --add bracket "workspace.visible.$sid" \
      "workspace.number.$sid" "workspace.apps.$sid" \
    --set "workspace.visible.$sid" drawing=off ignore_association=off \
      background.drawing=on background.color=0x00000000 \
      background.height="$WORKSPACE_PILL_HEIGHT" background.corner_radius="$WORKSPACE_PILL_RADIUS" \
      background.border_width=1 background.border_color=0xccffffff \
      click_script="/bin/bash $SKETCHYBAR_PLUGINS_DIR/workspace_click.sh $sid"

  # Eén updater per workspace.
  sketchybar --set "workspace.number.$sid" \
      script="$SKETCHYBAR_PLUGINS_DIR/workspaces.sh $sid" \
    --subscribe "workspace.number.$sid" \
      aerospace_workspace_change

  # Expliciete ruimte tussen workspace-pills.
  # Na workspace 7 is geen extra gap nodig.
  if [[ "$sid" != "7" ]]; then
    sketchybar --add item "gap.workspace.$sid" left \
      --set "gap.workspace.$sid" \
        width="$WORKSPACE_GAP" \
        icon.drawing=off \
        label.drawing=off \
        background.drawing=off \
        padding_left=0 \
        padding_right=0
  fi
done

# --------------------------------------------------
# Fallback refresher
# --------------------------------------------------

# Vangt wijzigingen op waarvoor AeroSpace niet altijd direct
# een event geeft, zoals het sluiten van een niet-gefocusd venster.
sketchybar --add item workspace.refresher left \
  --set workspace.refresher \
    drawing=off \
    update_freq="$WORKSPACE_UPDATE_INTERVAL" \
    script="$SKETCHYBAR_PLUGINS_DIR/workspaces.sh --all"
