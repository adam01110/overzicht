<div align="center">

  # overzicht

  A personal-use fork of `quickshell-overview`, a Quickshell workspace overview for Hyprland.

  [![Repo Size](https://img.shields.io/github/repo-size/adam01110/overzicht?style=flat-square&labelColor=504945&label=repo%20size&color=3c3836)](https://github.com/adam01110/overzicht)
  <br />
  [![Nix](https://img.shields.io/badge/Nix-flakes-8ec07c?style=flat-square&labelColor=504945&logo=nixos&logoColor=ebdbb2)](https://nixos.wiki/wiki/Flakes)
  [![Hyprland](https://img.shields.io/badge/Hyprland-supported-83a598?style=flat-square&labelColor=504945&logo=hyprland&logoColor=ebdbb2)](https://hypr.land)
  [![Quickshell](https://img.shields.io/badge/Quickshell-QML-d3869b?style=flat-square&labelColor=504945)](https://quickshell.outfoxxed.me/)
  [![Qt](https://img.shields.io/badge/Qt-6-b8bb26?style=flat-square&labelColor=504945&logo=qt&logoColor=ebdbb2)](https://www.qt.io/)

  [Overview](#overview) - [Usage](#usage) - [Installation](#installation) - [Configuration](#configuration) - [Development](#development)
</div>

This fork keeps the parts I wanted from `quickshell-overview`, and removes the things i do not.

It is built to fit with the rest of my Nix-based desktop tooling.

<div align="center">
  <img src="./assets/screenshot.png" alt="Overzicht preview" width="640" />
</div>

## Overview

`overzicht` opens a full-screen workspace switcher for Hyprland. It shows the current workspace group as a grid, draws window previews, and can switch workspaces, focus windows, close windows, or move windows through Hyprland IPC.

What it does:

- Shows a grid of Hyprland workspaces with scaled window previews.
- Opens as a full-screen overlay on every monitor.
- Switches workspaces, focuses windows, closes windows, and moves windows through Hyprland IPC.
- Supports mouse actions, drag-and-drop window moves, and keyboard navigation.
- Reads simple JSON config from `~/.config/overzicht/`.
- Ships as a Nix flake package, overlay, Home Manager module, and NixOS module.
- Uses the Quickshell IPC target `overview` and layer-shell namespace `overzicht`.

A Hyprland release with Lua dispatcher support (`hl.dsp`) is required.

What I removed from upstream:

- Matugen and Caelestia color-source handling.
- Dynamic color template generation.
- Glass mode and the related tint/border/shine settings.

## Usage

Run it directly:

```bash
nix run github:adam01110/overzicht
```

The wrapper exposes Quickshell IPC:

```bash
# Toggle the overview
overzicht ipc call overview toggle

# Open it
overzicht ipc call overview open

# Close it
overzicht ipc call overview close

# Open it, or cycle forward when already open
overzicht ipc call overview cycle

# Open it, or cycle backward when already open
overzicht ipc call overview cycleBackwards
```

For switcher-style behavior, bind `Super`+`Tab` to `cycle` instead of `toggle`:

```ini
bind = Super, Tab, exec, overzicht ipc call overview cycle
bind = Super Shift, Tab, exec, overzicht ipc call overview cycleBackwards
```

The first press opens the overview. While it is open, `Tab` cycles forward and
`Shift`+`Tab` cycles backward. Close the overview with `Escape` or `Return`.

When running from the flake directly, pass IPC arguments after `--`:

```bash
nix run .#overzicht -- ipc call overview toggle
```

Keyboard controls while the overview is open:

| Key | Action |
| --- | --- |
| `Left` / `Right` / `Up` / `Down` | Move across the workspace grid |
| `Tab` / `Shift`+`Tab` | Cycle workspaces forward/backward |
| `h` / `j` / `k` / `l` | Vim-style workspace movement |
| `Return` | Enter window selection mode on the active workspace |
| Direction keys in selection mode | Select a tiled window |
| `Return` in selection mode | Pick up the selected window |
| Direction keys while moving | Swap with the nearest tiled window |
| `Shift`+direction while moving | Send the window to the adjacent workspace |
| `Shift`+`1` to `9` while moving | Send the window to that workspace position |
| `Shift`+`0` while moving | Send the window to position 10 when available |
| `Return` while moving | Drop the window and return to workspace navigation |
| `Escape` | Step back one mode, or close the overview |
| `1` to `9` | Jump to that workspace position |
| `0` | Jump to position 10 when available |

Mouse controls:

- Click a workspace to switch to it.
- Click a window preview to focus it.
- Middle-click a window preview to close it.
- Drag a window preview onto another workspace to move it there.

## Installation

Nix is the only supported installation path.

Available flake outputs:

| Output | Purpose |
| --- | --- |
| `packages.<system>.overzicht` | Main package |
| `packages.<system>.default` | Same package as the default output |
| `overlays.default` | Nixpkgs overlay |
| `homeModules.default` | Home Manager module |
| `nixosModules.default` | NixOS module |

### Home Manager

```nix
{
  imports = [ inputs.overzicht.homeModules.default ];

  programs.overzicht = {
    enable = true;
    systemd.enable = true;

    settings = {
      overview.rows = 2;
      overview.columns = 4;
    };

    colors = {
      primary = "#fb4934";
      secondary = "#b8bb26";
      background = "#3c3836";
    };
  };
}
```

### NixOS

```nix
{
  imports = [ inputs.overzicht.nixosModules.default ];

  services.overzicht.enable = true;
}
```

## Configuration

Config lives here:

| File | Purpose |
| --- | --- |
| `~/.config/overzicht/settings.json` | Layout, previews, behavior, animation timings |
| `~/.config/overzicht/colors.json` | Palette consumed by `common/Appearance.qml` |

The Home Manager module can generate both files. Full examples are in [`EXAMPLE.md`](./EXAMPLE.md).

Useful settings:

- `overview.rows` and `overview.columns` set the workspace grid shape.
- `overview.hideEmptyRows` keeps the grid compact when a row has no windows.
- `overview.closeOnFocusLoss` closes the overlay after outside clicks or focus loss.
- `overview.cycleEmptyWorkspaces` limits `Tab` and IPC cycling to the last workspace with windows plus that many empty ones; `-1` (default) cycles every workspace in the group.
- `overview.workspaceMap` lets different monitors start at different workspace offsets.
- `overview.romanNumerals` renders the workspace index labels as roman numerals.
- `overview.previewMode` can be `live` or event-driven values like `event` / `snapshot`.
- `appearance.rounding.screenRounding` and `appearance.rounding.windowRounding` control overview corner radius. Set them to `0` for a square UI.
- `windowPreview.showIcons` controls centered app icons on previews.
- `windowPreview.cropToFill` controls whether full-screen previews crop into the tile.
- `windowPreview.smoothTooltipMovement` animates the bordered tooltip between hovered windows; set it to `false` for the original per-window popups.
- `windowPreview.tooltipAnimations.expandCollapse.enable` controls tooltip expansion and collapse.
- `windowPreview.tooltipAnimations.fade` controls tooltip fading with `enable` and `duration`.

## Credits

- [Original project (`Shanu-Kumawat/quickshell-overview`)](https://github.com/Shanu-Kumawat/quickshell-overview)
