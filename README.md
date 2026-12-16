# Dotfiles (chezmoi)

Unified cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/) for Linux (including Omarchy desktop), macOS, and Windows.

## Layout

| Source Path | Target Path | Scope |
|---|---|---|
| `dot_config/nvim/` | `~/.config/nvim/` | All OSes, `personal` & `work` |
| `dot_ideavimrc.tmpl` | `~/.ideavimrc` | All OSes (`darwin` vs non-`darwin` mappings), `personal` & `work` |
| `dot_vsvimrc` | `~/.vsvimrc` | Windows only, `personal` & `work` |
| `dot_config/wezterm/` | `~/.config/wezterm/` | All OSes, `personal` |
| `dot_config/starship.toml` | `~/.config/starship.toml` | All OSes, `personal` |
| `dot_config/zed/` | `~/.config/zed/` | All OSes, `personal` |
| `dot_config/aerospace/` | `~/.config/aerospace/` | macOS only, `personal` |
| `dot_glzr/` | `~/.glzr/` | Windows only, `personal` |
| `dot_config/hypr/` | `~/.config/hypr/` | Linux + `personal` + `omarchyDesktop` (`monitors.lua` also requires `thinkpadDisplay`) |
| `dot_config/omarchy/` | `~/.config/omarchy/` | Linux + `personal` + `omarchyDesktop` |
| `dot_config/xdg-terminals.list` | `~/.config/xdg-terminals.list` | Linux + `personal` + `omarchyDesktop` |
| `dot_local/bin/executable_ovim` | `~/.local/bin/ovim` | Linux + `personal` + `omarchyDesktop` |
| `dot_local/share/applications/org.wezfurlong.wezterm.desktop` | `~/.local/share/applications/org.wezfurlong.wezterm.desktop` | Linux + `personal` + `omarchyDesktop` |

Non-deployed directories (excluded via `.chezmoiignore`):

- `archive/` — Retired configs (old bash/fish/PowerShell profiles, NvChad, Ghostty, Kanata, Oh My Posh, old Catppuccin Starship theme, legacy scripts) kept for reference and never applied.
- `inventory/` — Omarchy third-party plugin inventory (`inventory/omarchy-plugins.json`).
- `scripts/` — Helper scripts (`scripts/sync-omarchy-plugins.sh`).
- `tests/` — Headless Neovim and WezTerm Lua tests.

## Profiles (`personal` vs `work`)

On `chezmoi init`, `.chezmoi.toml.tmpl` prompts once for machine-local data:

- `profile` (`"personal"` or `"work"`, default `"personal"`):
  - **`personal`**: Deploys all configs matching the current OS (plus optional Omarchy desktop configs on Linux).
  - **`work`**: Deploys only editor configs — `~/.config/nvim`, `~/.ideavimrc`, and (on Windows) `~/.vsvimrc`.
- `omarchyDesktop` (`bool`, default `false`): Prompted only on Linux with `profile = "personal"`. Enables Hyprland, Omarchy shell/settings, `ovim`, and WezTerm desktop integration.
- `thinkpadDisplay` (`bool`, default `false`): Prompted only when `omarchyDesktop = true`. Enables `~/.config/hypr/monitors.lua`.

## Common Commands

```sh
# Initialize from this branch and preview changes
chezmoi init --branch chezmoi <repo-url>
chezmoi diff

# Apply all managed files for the active profile
chezmoi apply

# Apply a single target (for example, only Neovim)
chezmoi apply ~/.config/nvim

# Capture intentional live edits back into the source tree
chezmoi re-add ~/.config/nvim
```

## Omarchy Plugin Inventory

`inventory/omarchy-plugins.json` records installed Omarchy plugins (git repository URL + pinned HEAD commit, or system package symlinks such as `superwhisper-panel` and `io.voxtype.settings`).

Use `scripts/sync-omarchy-plugins.sh` to refresh or restore plugins:

```sh
# Refresh inventory/omarchy-plugins.json from ~/.config/omarchy/plugins
./scripts/sync-omarchy-plugins.sh snapshot

# Install missing plugins from inventory/omarchy-plugins.json
./scripts/sync-omarchy-plugins.sh install
```

## Verification

Run the Lua test suite headlessly with Neovim:

```sh
nvim --headless '+luafile tests/editor-smoke.lua' '+qa!'
nvim --headless --clean '+luafile tests/wezterm-modifiers.lua' '+qa!'
nvim --headless --clean '+luafile tests/wezterm-platforms.lua' '+qa!'
nvim --headless --clean '+luafile tests/wezterm-theme.lua' '+qa!'
nvim -l dot_config/nvim/tests/leetcode_spec.lua
```
