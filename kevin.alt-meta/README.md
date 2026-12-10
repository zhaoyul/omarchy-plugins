# kevin.alt-meta

Omarchy / Quickshell bar widget that toggles swapping the keyboard's **Alt** and **Meta** positions.

- Click the widget to toggle.
- Applies via `hyprctl eval` by setting `input:kb_options` to `omarchy:shift_caps_compose,altwin:swap_alt_win` (swapped) or `omarchy:shift_caps_compose` (normal).

## Files

- `manifest.json` — plugin manifest
- `BarWidget.qml` — bar widget implementation
