#!/bin/bash
# One order for full and compact variants; display associations pick the
# visible member. Right-side items are listed in reverse visual order.
sketchybar --reorder \
  clock.time gap.clock.internal clock.date gap.clock gap.clock.builtin \
  weather.value weather.icon gap.weather gap.weather.builtin \
  cappuccino gap.cappuccino gap.cappuccino.builtin \
  battery.value battery.icon gap.battery gap.battery.builtin \
  volume.value volume.icon gap.volume gap.volume.builtin \
  memory.sparkline memory.value memory.name memory.mini gap.memory gap.resources.compact \
  cpu.sparkline cpu.value cpu.name cpu.mini gap.cpu gap.resources.leading \
  network.upload network.transfer_gap network.download network.led network.name network.mini network.mini.name \
  gap.media media.meta media.title media.icon \
  gap.media.builtin media.mini.icon
