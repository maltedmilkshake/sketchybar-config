#!/bin/bash

# Vereist:
# source "$CONFIG_DIR/settings/init.sh"

widget_add_pill_with_material() {
  local material="$1"
  local bracket_name="$2"
  shift 2

  if [[ -z "$material" || -z "$bracket_name" || "$#" -eq 0 ]]; then
    echo "widget_add_pill_with_material: materiaal, naam en members vereist" >&2
    return 1
  fi

  local background_drawing="on"
  local background_color="$WIDGET_BG_COLOR"
  local border_color="$WIDGET_BORDER_COLOR"
  local border_width="$PILL_BORDER_WIDTH"

  case "$material" in
    clear)
      background_drawing="off"
      background_color="$ITEM_BACKGROUND_COLOR"
      border_color="$ITEM_BORDER_COLOR"
      border_width=0
      ;;

    glass)
      background_color="$GLASS_BACKGROUND_COLOR"
      border_color="$GLASS_BORDER_COLOR"
      ;;

    active)
      background_color="$ACTIVE_BACKGROUND_COLOR"
      border_color="$ACTIVE_BORDER_COLOR"
      ;;

    default)
      ;;

    *)
      echo "widget_add_pill_with_material: onbekend materiaal '$material'" >&2
      return 1
      ;;
  esac

  # Fixed item widths already include their spacing budget. External padding
  # extends bracket bounds without reserving width and therefore overlaps.
  local member
  for member in "$@"; do
    sketchybar --set "$member" padding_left=0 padding_right=0 align=center
    case "$member" in
      cpu.name|memory.name|network.name|network.mini.name)
        # Reserve actual glyph width plus explicit optical insets; a fixed
        # centered column gave uneven left-edge spacing.
        sketchybar --set "$member" width=dynamic label.width=dynamic \
          label.align=left label.padding_left="$PILL_EDGE_PADDING" label.padding_right=4
        ;;
      network.mini)
        sketchybar --set "$member" icon.padding_right=2
        ;;
    esac
  done

  sketchybar --add bracket "$bracket_name" "$@" \
    --set "$bracket_name" \
      background.drawing="$background_drawing" \
      background.color="$background_color" \
      background.height="$PILL_HEIGHT" \
      background.corner_radius="$PILL_RADIUS" \
      background.border_width="$border_width" \
      background.border_color="$border_color"
}

widget_add_pill() {
  local bracket_name="$1"
  shift

  widget_add_pill_with_material default "$bracket_name" "$@"
}

widget_add_gap() {
  local gap_id="$1"
  local position="${2:-right}"
  local gap_width="${3:-$WIDGET_GAP}"
  case "$gap_id" in
    cpu|battery) gap_width="$WIDGET_GROUP_GAP" ;;
  esac
  local item_name="gap.${gap_id}"

  if [[ -z "$gap_id" ]]; then
    echo "widget_add_gap: gap-id vereist" >&2
    return 1
  fi

  sketchybar --add item "$item_name" "$position" \
    --set "$item_name" \
      drawing=on \
      width="$gap_width" \
      icon="·" \
      icon.drawing=on \
      icon.color=0x00000000 \
      icon.width="$gap_width" \
      icon.padding_left=0 \
      icon.padding_right=0 \
      label.drawing=off \
      background.drawing=off \
      padding_left=0 \
      padding_right=0 \
      updates=off

  case "$gap_id" in
    volume|battery|weather|cappuccino|clock)
      # Keep generous desktop spacing, but reserve the built-in right lane
      # for the battery percentage without crossing the notch.
      local compact_width=6 full_drawing=on mini_drawing=on
      case "$gap_id" in battery) compact_width=8 ;; esac
      [[ "$EXTERNAL_DISPLAY_ID" == 0 ]] && full_drawing=off
      [[ "$BUILTIN_DISPLAY_ID" == 0 ]] && mini_drawing=off
      sketchybar --set "$item_name" associated_display="$EXTERNAL_DISPLAY_ID" drawing="$full_drawing" \
        --add item "$item_name.builtin" right --set "$item_name.builtin" \
        associated_display="$BUILTIN_DISPLAY_ID" drawing="$mini_drawing" \
        width="$compact_width" icon.drawing=off label.drawing=off \
        padding_left=0 padding_right=0 background.drawing=off updates=off
      ;;
  esac
}
