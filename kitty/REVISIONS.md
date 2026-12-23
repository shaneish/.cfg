# kitty.conf revisions: match wezterm (2026-12-23)

Source of truth: `~/.config/.cfg/wezterm/wezterm.lua` (+ `colors/theme.toml` -> `colors/themes/lightscale/wezterm.toml`).
Backup of the previous config: `kitty.conf.bak-20261223` (byte-identical copy; restore with `cp kitty.conf.bak-20261223 kitty.conf`).
Edits were made in place; every changed line is tagged by its key below. The result loads cleanly in kitty 0.51.1.
Two harmless warnings predate this change: `url_excluded_characters` (empty value) and `resize_draw_strategy` (removed key).

I applied the **Linux** branch of the wezterm config (this machine). See "macOS / Windows" at the bottom.

## 1. Changed to match wezterm

| kitty setting | old -> new | wezterm source |
|---|---|---|
| `font_family` / `bold_font` / `bold_italic_font` | D2CodingLigature Nerd Font Mono -> `JetBrains Mono` / `JetBrains Mono Bold` / `JetBrains Mono Bold Italic` | `config.font`, `font_rules` (bold + bold-italic) |
| `italic_font` | D2Coding Regular -> `auto` | no italic rule in wezterm (default italic) |
| `font_size` | 10.0 (already matched) | `font_size = 10` |
| `background_opacity` | 0.98 -> 0.99 | `window_background_opacity` |
| `hide_window_decorations` | no -> yes | `window_decorations = "NONE"` (Linux) |
| `window_padding_width` | 0 -> `5 10 15 10` (top right bottom left) | `window_padding` (Linux) |
| `cursor_blink_interval` | -1 -> `0.3 step-start` | `cursor_blink_rate = 300`, ease in/out `Constant` |
| `cursor_beam_thickness` | 1.5 -> 2.0 | `cursor_thickness = 2` |
| `repaint_delay` | 10 -> 7 (ms, ~144 fps) | `max_fps = 144` |
| `inactive_text_alpha` | 1.0 -> 0.8 | `inactive_pane_hsb.brightness = 0.8` |
| `enabled_layouts` | `*` -> `splits,stack` | wezterm panes are free splits; `stack` is used for "zoom" |
| `tab_bar_style` | fade -> `separator` | `use_fancy_tab_bar = false` (closest to wezterm's retro bar) |
| `tab_title_template` | `{title}` -> `{index} {title}` + a zoom marker | `format-tab-title` ("index title [zoom emoji]"); the marker shows when the tab is in the stack layout |
| `active_tab_*` | #000 on #eee, bold-italic -> #000000 on #b1b1b1, `bold` | tab colours computed in `init_config_with_theme` (light background branch) |
| `inactive_tab_*` | #444 on #999 -> #000000 on #808080 | same |
| `scrollbar` | (unset) -> `never` | `enable_scroll_bar = false` |
| `confirm_os_window_close`, `tab_bar_edge`, `tab_switch_strategy` | already matched (0 / bottom / previous) | `NeverPrompt`, `tab_bar_at_bottom`, `switch_to_last_active_tab_when_closing_tab` |
| `foreground`, `background`, `cursor`, `cursor_text_color`, `selection_*`, `color0`-`color15` | Batman-ish brown/dark palette -> **lightscale** | `color_scheme` (`colors/theme.toml`) |
| `include theme.conf` | **commented out** | it pulled in the dark Batman theme, which would override the lightscale colours inlined above |
| `clear_all_shortcuts` | no -> yes | `disable_default_key_bindings = true` |

### Key bindings

All wezterm bindings are in one block at the end of the file ("key bindings ported from wezterm.lua"). Leader (`CTRL+Space`) becomes the kitty key sequence `ctrl+space>…`, and the wezterm key tables `pane_adjust` (leader `1`) and `scroll_mode` (leader `2`) became kitty keyboard modes with the same name and keys.

Existing maps removed because wezterm binds the same combo to something else (or the same action was redefined in the new block):
`kitty_mod+c, v, o, k, j, f, enter, ], [, r, l, h, t, q, 9, 0, =, -, u, d, g, ',', '.'`
(`f` was the nvim scrollback, `g` the kitty-scrollback.nvim last-command-output map, `u` unicode input, `d` reload, `o` pass_selection_to_program.)

Existing maps left untouched (wezterm has no binding for them, and with defaults disabled it simply has nothing there):
`kitty_mod+s, up, down, page_up/down, home, end, left, n, w, \`, 1-8, backspace, right, e, p>…, f2/f6/f10/f11, escape, z, a>…, delete, b, alt+t, shift+cmd+w` and all `mouse_map` lines.

Approximations (no exact kitty equivalent):

| wezterm | kitty |
|---|---|
| `ScrollByPage(±0.5)` (ctrl+shift+U/D, scroll_mode ctrl+j/k) | full-page `scroll_page_up/down` |
| `CopyTo ClipboardAndPrimarySelection` | `copy_to_clipboard` only (no primary) |
| `ActivateCopyMode`, `Search` (leader c, leader /, scroll_mode y, /) | `show_scrollback` (pager with search) |
| `ShowDebugOverlay` (leader d) | `debug_config` |
| `ShowTabNavigator` (leader t) | `select_tab` |
| `QuickSelect` (ctrl+shift+f/g, leader f) | `kitten hints --type regex … --program @` (copies to clipboard). The `g` regex is wezterm's, translated as-is |
| `trigger-vim-with-scrollback` (leader e) | opens scrollback in a new tab with `nvim + -c 'set nowrap' -` (stdin); no tab-title/hash and no tab placement |
| `AdjustPaneSize Up/Down` | `resize_window taller/shorter` |
| `RotatePanes` (pane_adjust space) | `layout_action rotate` |
| `ScrollByLine(±5)` (shift+arrows / K/J) | five chained `scroll_line_*` |
| `ALT+L/K/J/H` (uppercase key + ALT) | `alt+shift+l/k/j/h` |
| `SplitVertical` / `SplitHorizontal` | `hsplit` (new pane below) / `vsplit` (side by side) |

## 2. Wezterm bindings with no kitty equivalent (skipped)

Workspaces don't exist in kitty: leader `s` (shell chooser), `M`/`m`-as-workspace (leader `m` is a plain "move pane to new tab" -> `detach_window new-tab`), `R`, `w`/`W`, `g` (temp-dir workspace), `ctrl+shift+N/B`. Also skipped: wezterm's right-status workspace display, `text_blink_rate`, `animation_fps`, `status_update_interval`, `show_new_tab_button_in_tab_bar`, `window_frame.font_size` (tab bar font size), `enable_kitty_keyboard`/`enable_csi_u_key_encoding` (kitty speaks its own protocol natively), `alt+c`/`alt+v` (copy/paste on `ALT` is just `ctrl+shift+c/v` per `wezterm/app.conf`, which are bound).
Key sequences have no timeout in kitty (wezterm leader: 1000 ms).

## 3. Significant kitty settings I did NOT change (no explicit wezterm setting)

Worth a look:

- **`cursor_stop_blinking_after 15.0`**: the cursor stops blinking after 15 s; wezterm never does. Set `0` to match.
- **`cursor_shape block`**, and the new blink interval: wezterm's default cursor is a *steady* block unless the shell requests otherwise; kitty with `cursor_blink_interval > 0` now blinks the default shape too. Set `cursor_blink_interval 0` if you don't want that.
- **`tab_separator " ┇"`** and the `tab_powerline_style` / `tab_fade` settings: stale from the old `fade`/`powerline` look; with `separator` style the `┇` shows between tabs.
- **`tab_bar_min_tabs 2`**: tab bar hidden with a single tab (wezterm default is the same, but it's not explicit there).
- **`shell fish`**, `editor nvim`: wezterm uses `$SHELL`.
- **`scrollback_lines 2000`** (wezterm default is 3500), `scrollback_pager` (less).
- **`window_border_width`, `window_margin_width 3`, `draw_minimal_borders`, `active/inactive_border_color` (#00ff00 / #cccccc)**: bright green active border looks off against the light theme; wezterm has none set.
- **`url_color #0087bd`, `mark1-3_*`, `bell_border_color`**: not themed by wezterm.
- **`enable_audio_bell yes`, `bell_on_tab`, `window_alert_on_bell`**: wezterm bell not set.
- **`disable_ligatures never`** (JetBrains Mono has ligatures; D2Coding too), `adjust_*` metrics (all 0), `box_drawing_scale`.
- **`remember_window_size yes`, `initial_window_*`** (640x400), `wheel_scroll_multiplier 5.0`, `copy_on_select no`, `confirm` etc.
- **`term xterm-kitty`**, `allow_remote_control yes`, `listen_on unix:/tmp/kitty`: kitty-only features.
- **Stale path:** `action_alias kitty_scrollback_nvim` points at `/home/oatish/.local/share/nvim/plugged/…` (not this user/machine); `kitty_mod+b` and the `ctrl+shift+right` mouse map depend on it and won't work until fixed.
- **`macos_option_as_alt no`**: wezterm on macOS swaps `ALT`->`OPT` and `META`->`CMD`; kitty needs `macos_option_as_alt yes` for the same `alt+…` binds to fire on macOS.
- Fonts: kitty ships its own Nerd Font symbols fallback, so D2Coding's built-in glyphs are no longer needed; the `JetBrains Mono` installed here is the plain one.

## 4. macOS / Windows (not applied)

`kitty.conf` has no OS conditionals, so only the Linux values were used. Wezterm differs as follows:

- **macOS:** `window_decorations = "RESIZE"` -> kitty `hide_window_decorations titlebar-only`; padding bottom is 2 (not 15); `ALT` binds become `OPT`/`CMD` (`alt+tab` -> `cmd+tab`, `alt+shift+hjkl` -> `cmd+shift+hjkl`).
- **Windows:** `RESIZE` decorations, `window_padding_width 5 10 5 10`; kitty doesn't run natively on Windows.

## Follow-up revisions
- `cursor_stop_blinking_after 15.0` -> `0` (wezterm blinks forever)
- `active_border_color #00ff00` -> `#ffc300` (hyprland `active_border`)
- `tab_separator " ┇"` -> `" |"`
- `kitty_scrollback_nvim` alias path `/home/oatish/...` -> `~/.local/share/nvim/plugged/...` (kitty expands `~` for kitten paths)
- Removed the two load warnings: `url_excluded_characters` (empty value, commented out) and `resize_draw_strategy` (option no longer exists, commented out)
