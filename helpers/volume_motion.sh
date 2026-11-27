#!/bin/bash
# Rendering only; never changes audio routing, gain or mute.
volume_render() {
  local state=active previous="" signature changed=off value_width icon_width drawing=on image_inset=0
  [[ "$MUTED" == true && "$VOLUME_COLLAPSE_WHEN_MUTED" == on ]] && state=muted
  signature="$OUTPUT_DEVICE|$ICON|$ICON_FONT|$ICON_IMAGE_DRAWING|$ICON_IMAGE_SOURCE|$state"
  [[ -r "$VOLUME_STATE_FILE" ]] && previous="$(cat "$VOLUME_STATE_FILE")"
  [[ -n "$previous" && "$previous" != "$signature" ]] && changed=on
  local text_color="$TEXT_COLOR" icon_color="$ICON_COLOR"
  # Keep content visible across volume thresholds and device changes.
  sketchybar --set volume.icon icon="$ICON" icon.font="$ICON_FONT" icon.padding_left=2 icon.width=dynamic \
    icon.color="$icon_color" icon.drawing="$ICON_DRAWING" \
    background.drawing="$ICON_IMAGE_DRAWING" background.color="$TRANSPARENT" \
    background.image="$ICON_IMAGE_SOURCE" background.image.drawing="$ICON_IMAGE_DRAWING" \
    background.image.scale="$ICON_IMAGE_SCALE" \
    --set volume.value label="$LABEL" label.width=dynamic label.color="$text_color"

  # The dynamic width query already includes both text paddings.
  value_width="$(sketchybar --query volume.value | jq -r '.label.width')"
  [[ "$value_width" =~ ^[0-9]+$ ]] || value_width=68
  if [[ "$ICON_IMAGE_DRAWING" == on ]]; then
    # Calibrated image cell for the supplied AirPods/Duet artwork.
    icon_width="$VOLUME_ICON_WIDTH"
    if [[ "${ICON_IMAGE_SOURCE##*/}" == airpods-pro-hierarchical.png ]]; then
      # Visible alpha bounds are x=18..109 in the 128px artwork at 0.19x.
      # Offset 7 gives ~10px leading space; 36px cell leaves ~8px trailing
      # space, plus the value's 3px: the same 11px gap as day -> date.
      image_inset=7
      icon_width=36
    fi
  else
    icon_width="$(sketchybar --query volume.icon | jq -r '.icon.width + 16')"
    [[ "$icon_width" =~ ^[0-9]+$ ]] || icon_width="$VOLUME_ICON_WIDTH"
  fi
  sketchybar --set volume.icon background.image.padding_left="$image_inset"
  if [[ "$state" == muted ]]; then drawing=off; value_width=1; fi
  # Keep a collapsing item present until its width morph finishes.
  [[ "$drawing" == on ]] && sketchybar --set volume.value drawing=on
  local args=()
  [[ "$WIDGET_ANIMATION_STYLE" != off ]] && args+=(--animate "$WIDGET_ANIMATION_CURVE" "$WIDGET_ANIMATION_DURATION")
  sketchybar "${args[@]}" --set volume.icon width="$icon_width" \
    --set volume.value width="$value_width"
  sketchybar --set volume.value drawing="$drawing"
  args=()
  [[ "$WIDGET_ANIMATION_STYLE" != off ]] && args+=(--animate "$WIDGET_ANIMATION_CURVE" "$WIDGET_ANIMATION_STATUS_DURATION")
  sketchybar "${args[@]}" --set volume.icon icon.color="$ICON_COLOR" \
    --set volume.value label.color="$TEXT_COLOR"
  printf '%s\n' "$signature" > "$VOLUME_STATE_FILE"
}
