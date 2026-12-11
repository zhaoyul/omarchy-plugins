# Omarchy Plugins

Personal [Omarchy](https://omarchy.org/) / Quickshell bar-widget plugins.

Each plugin lives in its own repository so it can be installed and updated with
the built-in `omarchy plugin` commands. This repo is the index, and links every
plugin back in as a git submodule.

## Plugins

| Plugin | Repository | What it does |
| --- | --- | --- |
| `kevin.sysmon` | [omarchy-sysmon](https://github.com/zhaoyul/omarchy-sysmon) | CPU / fan / disk / memory bar widget with tooltips |
| `kevin.alt-meta` | [omarchy-alt-meta](https://github.com/zhaoyul/omarchy-alt-meta) | Toggle swapping the keyboard's Alt and Meta positions |
| `kevin.maki-watch` | [omarchy-maki-watch](https://github.com/zhaoyul/omarchy-maki-watch) | `maki` agent sessions in tmux, click to open their windows |

`superwhisper-panel` is installed separately (third-party) and is not part of
this repo.

## Install

```sh
omarchy plugin add https://github.com/zhaoyul/omarchy-sysmon.git --enable
omarchy plugin add https://github.com/zhaoyul/omarchy-alt-meta.git --enable
omarchy plugin add https://github.com/zhaoyul/omarchy-maki-watch.git --enable
```

Then place the widgets where you like, for example:

```sh
omarchy bar put kevin.alt-meta  --section right --after omarchy.keyboard-layout
omarchy bar put kevin.maki-watch --section right --after omarchy.agents
omarchy bar put kevin.sysmon    --section right --after omarchy.monitor
```

## Update

```sh
omarchy plugin update            # every git-managed plugin
omarchy plugin update kevin.sysmon
```

## Development

Clone with submodules to get every plugin's source in one tree:

```sh
git clone --recurse-submodules https://github.com/zhaoyul/omarchy-plugins.git
```

Edit inside a plugin's submodule, commit and push in that repository, then
`git add <plugin>` here to bump the recorded commit.
