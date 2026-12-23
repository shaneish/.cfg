# Captures on Hyprland: hyprwhspr (dictation) + HyprCapture (screenshots, recording)

- https://github.com/goodroot/hyprwhspr
- https://github.com/gfhdhytghd/HyprCapture

Written for Hyprland 0.57.2 on CachyOS (RTX 2000 Ada + Intel Arc).

HyprCapture runs inside the compositor. Its README says the code is largely
AI-generated and manually audited.

**Status (2026-12-23):** dictation and the waybar indicator are set up.
Dictation currently runs on the CPU (see step 3). The HyprCapture keys have not
been tested yet.

## 1. Link the hyprwhspr config into the repo (done)

```bash
cd ~/.config/.cfg
mkdir hyprwhspr
ln -s .cfg/hyprwhspr ~/.config/hyprwhspr
```

`"hyprwhspr"` was also added to `TO__HOME__DOT_CONFIG` in `_links.py`, which
recreates the link on a new machine.

## 2. Install

Run with no Python venv active.

```bash
sudo pacman -S --needed hyprpm base-devel cmake git cpio nlohmann-json openssl icu curl lua glib2 \
    qt6-base qt6-svg qt6-wayland layer-shell-qt pipewire libpipewire pipewire-pulse wireplumber \
    fftw libpulse ffmpeg wl-clipboard gpu-screen-recorder

hyprpm update
hyprpm add https://github.com/gfhdhytghd/HyprCapture
hyprpm enable hyprcapture
hyprpm reload

yay -S hyprwhspr
```

## 3. Set up hyprwhspr

```bash
hyprwhspr setup
```

Intended choices: NVIDIA (CUDA) backend, systemd user service, no automatic
keybinding or waybar changes.

What it actually produced on this machine:

- backend `onnx-asr`, model `nemo-parakeet-tdt-0.6b-v3`. The log shows
  `provider=CPUExecutionProvider`, so it is **not** using the NVIDIA card.
- it wrote `waybar/config.jsonc` and `waybar/hyprwhspr-module.jsonc`, which the
  Hyprland bar does not load, and added the CSS import to `waybar/style.css`.

`hyprwhspr/config.json` after setting the hotkey to be owned by Hyprland
(toggle mode is the default):

```json
{
  "$schema": "https://raw.githubusercontent.com/goodroot/hyprwhspr/main/share/config.schema.json",
  "transcription_backend": "onnx-asr",
  "audio_ducking": true,
  "external_bindings": true
}
```

```bash
systemctl --user restart hyprwhspr
```

## 4. Waybar mic indicator

In `waybar/config-hyprland`, `"custom/hyprwhspr"` is in `modules-right`, with:

```jsonc
"custom/hyprwhspr": {
    "format": "{}",
    "exec": "/usr/lib/hyprwhspr/config/hyprland/hyprwhspr-tray.sh status",
    "interval": 1,
    "return-type": "json",
    "exec-on-event": true,
    "on-click": "hyprwhspr record toggle",
    "on-click-right": "/usr/lib/hyprwhspr/config/hyprland/hyprwhspr-tray.sh restart",
    "tooltip": true
}
```

At the top of `waybar/style.css` (added by setup). The file it points to comes
with the package, so install `hyprwhspr` first on a new machine:

```css
@import "/usr/lib/hyprwhspr/config/waybar/hyprwhspr-style.css";
```

Reload waybar:

```bash
pkill -SIGUSR2 -x waybar
```

## Hyprland config (`hypr/hyprland.lua`)

| Keys | Action |
|---|---|
| `Print` | select a target, then annotate |
| `Shift+Print` | capture the full screen |
| `Alt+Print` | start / stop screen recording |
| `Super+Alt+D` | start / stop dictation |
| `Alt+Shift+3` / `Alt+Shift+4` | grim region to file / clipboard (unchanged) |

- HyprCapture saves screenshots to `~/Captures/Images/` and recordings to `~/Captures/Video/`.
- Files are named like the grim ones: `YYYY-MM-DD_HH-MM-SS.png` / `.mp4`
  (`filename_template`, `record_filename_template`).
- On start, Hyprland runs `hyprpm reload -n && hyprctl reload`, then passes its
  environment to systemd and restarts `hyprwhspr`.
- The plugin settings and keys do nothing until the plugin is loaded.

## Verify

```bash
hyprctl reload && hyprctl configerrors
hyprctl plugin list                  # hyprcapture should be listed
hyprwhspr validate
hyprwhspr test --live
systemctl --user status hyprwhspr
```

Then try each key, and log out and back in to check that both start on their own.

## Troubleshooting

- After a Hyprland upgrade: `hyprpm update && hyprpm reload`.
- Do not run `hyprpm update` or reload while a capture overlay is open.
- hyprwhspr logs: `journalctl --user -u hyprwhspr -f`
- Full status report: `hyprwhspr status --report`
