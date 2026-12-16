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

**Legend:** 🐧 Linux · 🍎 macOS · 🪟 Windows · 🖥️ Omarchy · 💻 ThinkPad · 💼 Work

| Source Path | Target Path | Scope |
|---|---|---|
| dot_config/nvim/ | ~/.config/nvim/ | 🐧 🍎 🪟 💼 |
| dot_ideavimrc.tmpl | ~/.ideavimrc | 🐧 🍎 🪟 💼 |
| dot_vsvimrc | ~/.vsvimrc | 🪟 💼 |
| dot_config/wezterm/ | ~/.config/wezterm/ | 🐧 🍎 🪟 |
| dot_config/starship.toml | ~/.config/starship.toml | 🐧 🍎 🪟 |
| dot_config/zed/ | ~/.config/zed/ | 🐧 🍎 🪟 |
| dot_config/aerospace/ | ~/.config/aerospace/ | 🍎 |
| dot_glzr/ | ~/.glzr/ | 🪟 |
| dot_config/hypr/ | ~/.config/hypr/ | 🐧 🖥️ |
| dot_config/hypr/private_monitors.lua | ~/.config/hypr/monitors.lua | 🐧 🖥️ 💻 |
| dot_config/omarchy/ | ~/.config/omarchy/ | 🐧 🖥️ |
| dot_config/xdg-terminals.list | ~/.config/xdg-terminals.list | 🐧 🖥️ |
| dot_local/bin/executable_ovim | ~/.local/bin/ovim | 🐧 🖥️ |
| dot_local/share/applications/org.wezfurlong.wezterm.desktop | ~/.local/share/applications/org.wezfurlong.wezterm.desktop | 🐧 🖥️ |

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
| `thinkpadDisplay` | `false` (default), `true` | Prompted only when `omarchyDesktop` is enabled. Enables `~/.config/hypr/monitors.lua`. |

## Omarchy Plugins

`inventory/omarchy-plugins.json` tracks installed third-party Omarchy plugins (git repository URLs pinned to HEAD commits, plus system-packaged symlinks like `superwhisper-panel` and `io.voxtype.settings`). It is a reference manifest and is not deployed by chezmoi.
