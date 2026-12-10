# Omarchy Plugins

Personal [Omarchy](https://omarchy.org/) / Quickshell bar-widget plugins.

## Plugins

- [`kevin.alt-meta`](./kevin.alt-meta) — Toggle swapping the keyboard's Alt and Meta positions (Hyprland `kb_options`).
- [`kevin.sysmon`](./kevin.sysmon) — CPU / memory / disk bar widget with popup, per-core and process details.

## Install

Clone the repo and symlink the plugin(s) you want into your Omarchy plugins directory:

```bash
git clone https://github.com/zhaoyul/omarchy-plugins.git ~/Work/omarchy-plugins

mkdir -p ~/.config/omarchy/plugins
ln -sfn ~/Work/omarchy-plugins/kevin.alt-meta ~/.config/omarchy/plugins/kevin.alt-meta
ln -sfn ~/Work/omarchy-plugins/kevin.sysmon   ~/.config/omarchy/plugins/kevin.sysmon
```

Then enable the widget in Omarchy's bar settings.

> `superwhisper-panel` is installed separately (third-party) and is not part of this repo.
