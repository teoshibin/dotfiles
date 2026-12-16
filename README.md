# Dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/) for Linux (including Omarchy), macOS, and Windows.

## Common Commands

```sh
# Initialize from this branch and preview changes
chezmoi init --branch chezmoi <repo-url>
chezmoi diff

# Apply all managed files for the active profile
chezmoi apply

# Apply a single target (e.g. only Neovim)
chezmoi apply ~/.config/nvim

# Capture live edits back into the source tree
chezmoi re-add ~/.config/nvim
```

## Layout

**Legend:** <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> Linux · <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> macOS · <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> Windows · <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> Omarchy · <img src="https://cdn.simpleicons.org/lenovo/E2231A" width="16" height="16" alt="ThinkPad" title="ThinkPad"> ThinkPad · <img src="https://img.shields.io/badge/work-555?style=flat-square" height="16" alt="Work" title="Work"> Work

| Source Path | Target Path | Scope |
|---|---|---|
| dot_config/nvim/ | ~/.config/nvim/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> <img src="https://img.shields.io/badge/work-555?style=flat-square" height="16" alt="Work" title="Work"> |
| dot_ideavimrc.tmpl | ~/.ideavimrc | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> <img src="https://img.shields.io/badge/work-555?style=flat-square" height="16" alt="Work" title="Work"> |
| dot_vsvimrc | ~/.vsvimrc | <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> <img src="https://img.shields.io/badge/work-555?style=flat-square" height="16" alt="Work" title="Work"> |
| dot_config/wezterm/ | ~/.config/wezterm/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| dot_config/starship.toml | ~/.config/starship.toml | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| dot_config/zed/ | ~/.config/zed/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| dot_config/aerospace/ | ~/.config/aerospace/ | <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> |
| dot_glzr/ | ~/.glzr/ | <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| dot_config/hypr/ | ~/.config/hypr/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| dot_config/hypr/private_monitors.lua | ~/.config/hypr/monitors.lua | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> <img src="https://cdn.simpleicons.org/lenovo/E2231A" width="16" height="16" alt="ThinkPad" title="ThinkPad"> |
| dot_config/omarchy/ | ~/.config/omarchy/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| dot_config/xdg-terminals.list | ~/.config/xdg-terminals.list | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| dot_local/bin/executable_ovim | ~/.local/bin/ovim | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| dot_local/share/applications/org.wezfurlong.wezterm.desktop | ~/.local/share/applications/org.wezfurlong.wezterm.desktop | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> <img src="https://cdn.simpleicons.org/hyprland/58E1FF" width="16" height="16" alt="Omarchy" title="Omarchy"> |

## Repository Structure

```text
.
├── dot_config/   Managed ~/.config files (nvim, wezterm, hypr, omarchy, zed, aerospace, starship)
├── dot_glzr/     Managed ~/.glzr files (GlazeWM and Zebar on Windows)
├── dot_local/    Managed ~/.local files (ovim launcher and WezTerm desktop entry)
├── archive/      Retired configs kept for reference, never applied
├── inventory/    Omarchy third-party plugin manifest (not deployed)
├── scripts/      Helper scripts (not deployed)
└── tests/        Headless Lua test suite (not deployed)
```

## Profiles

Machine-local flags are prompted once on `chezmoi init` (via `.chezmoi.toml.tmpl`) and read by `.chezmoiignore` to decide what gets applied.

| Flag | Values | What it controls |
|---|---|---|
| `profile` | `personal` (default), `work` | `personal` applies all configs for the current OS; `work` limits deployment to editor configs (Neovim, IdeaVim, and VsVim on Windows). |
| `omarchyDesktop` | `false` (default), `true` | Prompted only on Linux with `personal`. Enables Hyprland, Omarchy shell/settings, `ovim`, and WezTerm desktop integration. |
| `thinkpadDisplay` | `false` (default), `true` | Prompted only when `omarchyDesktop` is enabled. Enables `~/.config/hypr/monitors.lua` for this ThinkPad panel's resolution, scale, and VRR. |

## Omarchy Plugins

`inventory/omarchy-plugins.json` tracks installed third-party Omarchy plugins (git repository URLs pinned to HEAD commits, plus system-packaged symlinks like `superwhisper-panel` and `io.voxtype.settings`). It is a reference manifest and is not deployed by chezmoi.
