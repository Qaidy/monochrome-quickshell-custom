# monochrome-quickshell-custom

Personal CachyOS/Arch Hyprland dotfiles based on [`Zeibytes/monochrome-quickshell`](https://github.com/Zeibytes/monochrome-quickshell).

## What's included
- `hypr/` — Hyprland config (keybinds, env, workspace behavior)
- `quickshell/` — bar/panels (WiFi/Bluetooth menus, battery/volume icons, workspace indicator)
- `kitty/`, `rofi/`, `fastfetch/`, `swayimg/`, `Thunar/` — app configs (`rofi/emoji.rasi` is the monochrome emoji picker theme)
- `gtk-3.0/`, `gtk-4.0/`, `.gtkrc-2.0` — dark monochrome GTK theme settings
- `.local/bin/` — helper scripts (power menu, screenshot, emoji picker, WiFi/BT helpers)
- `.bashrc`, `.zshrc` — shell config

## Changes from the original
- Rebranded bar branding from `/zei` to an Arch logo (``) and removed the dashboard popup click action.
- Updated fastfetch branding (Arch logo/title, `Arch Linux (Btw)`, custom device label).
- Quickshell bar tweaks:
  - Bluetooth popup shows connected devices' battery percentage (BlueZ `Battery1`, with UPower fallback) and refreshes every 15s while open; low battery (<=15%) is highlighted
  - Bluetooth popup has a `[disconnect]` button on each connected device (`.local/bin/qs-bt-disconnect`) so a device can be disconnected without turning Bluetooth off
  - WiFi icon reflects signal strength (and shows disconnected/muted state)
  - volume/battery use icons (muted/0% volume is clearly indicated)
  - workspace indicator defaults to 5 and expands dynamically when higher workspaces are used
  - bar sizing/spacing tweaks
- Hyprland keybinds/workflow tweaks:
  - `SUPER+Q` close window
  - `SUPER+T` terminal (kitty), `SUPER+E` file manager (Thunar)
  - `SUPER+SHIFT+W` toggle floating
  - `SUPER+CTRL+Arrow` resize focused window (20px steps)
  - `SUPER+SHIFT+M` power menu
  - `SUPER+SHIFT+S` full screenshot, `SUPER+CTRL+S` area screenshot
  - `SUPER+SHIFT+E` monochrome emoji picker (see below)
  - `SUPER+SHIFT+C` launch `guvcview` (local webcam app, V4L2)
  - `SUPER+SHIFT+F` toggle fullscreen for the focused window
  - scratchpad moved to `SUPER+ALT+S` / `SUPER+ALT+SHIFT+S` to avoid screenshot conflict
- GTK/Thunar theming: `adw-gtk3-dark` + dark preference + monochrome `gtk.css` overrides and `DepartureMono Nerd Font`.
- Monochrome icon theme `Monochrome` (GTK3/GTK4/GTK2 + dconf `icon-theme`): generated from system Adwaita by `.local/bin/monochrome-icons` — non-symbolic SVGs and PNGs are desaturated to grayscale (alpha preserved, `symbolic/` left untouched for GTK recoloring), then `index.theme` inherits only `hicolor`.
- Thunar thumbnails enabled (`tumbler`/thumbnail mode config) and folder default app set to Thunar.
- Default image viewer switched to `swayimg` (with EXIF auto-orientation and arrow-key next/prev + zoom bindings).

## Emoji picker
- `SUPER+SHIFT+E` launches `rofi-emoji` with the monochrome `.config/rofi/emoji.rasi` theme via `.local/bin/qs-emoji`.
- **Enter** puts the selected emoji on the clipboard (`wl-copy`) and sends `Ctrl+V` (`wtype`) to the focused window, so it pastes directly.
- **Ctrl+C** copies to clipboard only (no paste); **Esc** cancels.
- Dependencies: `rofi-emoji`, `wl-clipboard`, `wtype`.
- Rofi 2.x note: uses `-modes "window,drun,run,ssh,emoji"` (not `-modi`) and clears `-kb-secondary-copy` so `Ctrl+C` works for copy-only.

## Notes
- Built for my local machine; paths/user-specific bits may need adjustment.
- Original base project: https://github.com/Zeibytes/monochrome-quickshell
