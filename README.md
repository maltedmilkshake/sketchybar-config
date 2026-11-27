# sketchybar-config

A calm, macOS-native status bar for [SketchyBar](https://github.com/FelixKratz/SketchyBar)
and [AeroSpace](https://github.com/nikitabobko/AeroSpace). Pills that look like
system controls, small motion when something changes, and nothing that blinks
on a refresh.

## What is in the bar

Left: Apple menu · AeroSpace workspaces 1–7 with app icons · front app

Right: now playing · network speed · CPU and RAM with sparklines · volume
(with the active output device) · battery · keep-awake (coffee) · weather ·
date and time

Behaviour worth knowing:

- **One layout per display role.** The built-in (notch) display gets compact
  widgets, an external display gets the full ones with graphs. The role comes
  from CoreGraphics (`CGDisplayIsBuiltin`), not from display names, so it
  survives rearranging displays. Plugging in or out switches without a reload.
- **Quiet updates.** A widget only redraws when its value changes. Sleep, wake,
  lock and screensaver are de-duplicated into one refresh event
  (`bar_wake_refresh`); nothing reloads the whole bar.
- **Gets lighter under load.** On battery below 20 %, or under sustained CPU
  pressure, polling intervals go up and heavy pollers pause until the Mac
  recovers (`helpers/resource_profile.sh`).
- **Native menu bar on demand.** The macOS menu bar stays auto-hidden; resting
  the pointer at the very top edge for 450 ms fades SketchyBar out and the
  native bar in, so they never overlap.
- **Bar gradient.** A small Swift helper (`native/BarGradient`) draws a soft
  fade behind the bar, below desktop icons and windows.
- **Now Playing on macOS 15.4+.** MediaRemote only answers Apple-signed
  processes since 15.4; `native/NowPlayingReader` loads a tiny dylib into
  `/usr/bin/perl` to read it anyway.

## Requirements

- macOS 14 or later on Apple Silicon (Homebrew in `/opt/homebrew`)
- Xcode Command Line Tools (`xcode-select --install`): the native helpers are
  built on first load
- [SketchyBar](https://github.com/FelixKratz/SketchyBar), [AeroSpace](https://github.com/nikitabobko/AeroSpace), `jq`
- Fonts: SF Pro (and SF Symbols for the icons) from Apple, and
  [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font)
- Optional: [CoreLocationCLI](https://github.com/fulldecent/corelocationcli)
  for weather at your current location

```bash
brew install --cask font-sf-pro sf-symbols font-sketchybar-app-font
brew install jq
brew tap FelixKratz/formulae && brew install sketchybar
brew install --cask nikitabobko/tap/aerospace
```

## Install

```bash
# 1. Back up an existing config
[ -e ~/.config/sketchybar ] && mv ~/.config/sketchybar ~/.config/sketchybar.backup

# 2. Put this repo in place
git clone https://github.com/maltedmilkshake/sketchybar-config ~/.config/sketchybar

# 3. Your own settings (ignored by git)
cp ~/.config/sketchybar/settings/local.example.sh ~/.config/sketchybar/settings/local.sh
#    then set WEATHER_LATITUDE / WEATHER_LONGITUDE

# 4. Render the two device images used by the volume widget
~/.config/sketchybar/native/SymbolRenderer/render.sh

# 5. Start
brew services start sketchybar
```

Tell AeroSpace to notify the bar on a workspace change, in
`~/.aerospace.toml`:

```toml
exec-on-workspace-change = ['/bin/bash', '-c',
  'sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE'
]
```

The first load builds the native helpers (a few seconds). After that a reload
is `sketchybar --reload`.

> Note: on load the config turns on "Automatically hide and show the menu bar"
> (System Settings › Control Center). Remove that line from `sketchybarrc` if
> you prefer to keep the native menu bar visible.

## Customise

| What | Where |
|---|---|
| Colours | `settings/theme.sh` (ARGB, `0xAARRGGBB`) |
| Sizes, spacing, update intervals | `settings/layout.sh` |
| Fonts | `settings/typography.sh` |
| Motion | `settings/animations.sh` (`macos`, `subtle`, `slide` or `off`) |
| Which widgets load | `items/system.sh` and `sketchybarrc` |
| Workspace pairs (tint two workspaces alike) | `settings/workspace-pairs.json`, e.g. `[[1,2],[3,4]]` |
| Your location and overrides | `settings/local.sh` |

Clicks: a workspace switches on left click and takes the focused window along
on right click; right-click an app icon to move that window to another
workspace. The weather opens the Weather app, the coffee cup toggles
`caffeinate`.

## Credits

- `icon_map.sh` comes from [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font) (CC0-1.0).
- Built on SketchyBar by Felix Kratz and AeroSpace by Nikita Bobko.

## License

MIT, see [LICENSE](LICENSE).
