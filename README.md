# monochrome-quickshell-custom

Personal CachyOS/Arch Hyprland dotfiles based on [`Zeibytes/monochrome-quickshell`](https://github.com/Zeibytes/monochrome-quickshell).

This is **not a fork** — it's my personal mod/tweak of the original monochrome quickshell setup for my laptop.

## What's included
- `hypr/` — Hyprland config (keybinds, env, workspace behavior)
- `quickshell/` — bar/panels (WiFi/Bluetooth menus, battery/volume icons, workspace indicator)
- `kitty/`, `rofi/`, `fastfetch/`, `swayimg/`, `Thunar/` — app configs
- `gtk-3.0/`, `gtk-4.0/`, `.gtkrc-2.0` — dark monochrome GTK theme settings
- `.local/bin/` — helper scripts (power menu, screenshot, WiFi/BT helpers)
- `.bashrc`, `.zshrc` — shell config

## Changes from the original
- Rebranded bar branding from `/qrh` to an Arch logo (``) and removed the dashboard popup click action.
- Updated fastfetch branding (Arch logo/title, `Arch Linux (Btw)`, custom device label).
- Shell prompt cleaned up to show Arch icon + directory (no `qrh@host` in prompt).
- Quickshell bar tweaks:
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
  - scratchpad moved to `SUPER+ALT+S` / `SUPER+ALT+SHIFT+S` to avoid screenshot conflict
- GTK/Thunar theming: `adw-gtk3-dark` + dark preference + monochrome `gtk.css` overrides and `DepartureMono Nerd Font`.
- Thunar thumbnails enabled (`tumbler`/thumbnail mode config) and folder default app set to Thunar.
- Default image viewer switched to `swayimg` (with EXIF auto-orientation and arrow-key next/prev + zoom bindings).

## Notes
- Built for my local machine; paths/user-specific bits may need adjustment.
- Original base project: https://github.com/Zeibytes/monochrome-quickshell
