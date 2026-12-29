# Dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/) for Linux (including Omarchy), macOS, and Windows.

## Common Commands

```sh
# Initialize and preview changes
chezmoi init <repo-url>
chezmoi diff

# Apply all managed files for the current platform
chezmoi apply

# Apply a single target (e.g. only Neovim)
chezmoi apply ~/.config/nvim

# Edit templates (e.g. ~/.ideavimrc), add new files, or capture live edits
chezmoi edit ~/.ideavimrc
chezmoi add <path>
chezmoi re-add ~/.config/nvim
```

## Layout

**Legend:** <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux"> Linux · <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS"> macOS · <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> Windows · <img src="assets/omarchy.svg" width="16" height="16" alt="Omarchy" title="Omarchy"> Omarchy

| Source Path | Target Path | Platforms |
|---|---|---|
| home/dot_config/nvim/ | ~/.config/nvim/ (%LOCALAPPDATA%\nvim\ on Windows) | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_ideavimrc.tmpl | ~/.ideavimrc | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_vsvimrc | ~/.vsvimrc | <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_config/wezterm/ | ~/.config/wezterm/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_config/starship.toml | ~/.config/starship.toml | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_config/git/config | ~/.config/git/config | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_config/zed/ | ~/.config/zed/ (%APPDATA%\Zed\ on Windows) | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_glzr/ | ~/.glzr/ | <img src="https://cdn.simpleicons.org/apple/999999" width="16" height="16" alt="macOS" title="macOS">&nbsp;<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/windows11/windows11-original.svg" width="16" height="16" alt="Windows" title="Windows"> |
| home/dot_config/hypr/ | ~/.config/hypr/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="assets/omarchy.svg" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| home/dot_config/omarchy/ | ~/.config/omarchy/ | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="assets/omarchy.svg" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| home/dot_config/xdg-terminals.list | ~/.config/xdg-terminals.list | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="assets/omarchy.svg" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| home/dot_local/bin/executable_ovim | ~/.local/bin/ovim | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="assets/omarchy.svg" width="16" height="16" alt="Omarchy" title="Omarchy"> |
| home/dot_local/share/applications/org.wezfurlong.wezterm.desktop | ~/.local/share/applications/org.wezfurlong.wezterm.desktop | <img src="https://cdn.simpleicons.org/linux/FCC624" width="16" height="16" alt="Linux" title="Linux">&nbsp;<img src="assets/omarchy.svg" width="16" height="16" alt="Omarchy" title="Omarchy"> |

## Repository Structure

```text
.
├── .chezmoiroot  Points chezmoi at home/ as the source root
├── home/         Managed dotfiles deployed to ~ (dot_config, dot_glzr, dot_local, AppData, ideavimrc, vsvimrc)
├── platforms/    Platform-specific manifests and helper scripts (omarchy/)
├── archive/      Retired configs kept for reference, never applied
├── docs/         Setup guides
├── tests/        Headless Lua test suite (nvim_test.lua, wezterm_test.lua, leetcode_test.lua)
├── assets/       README assets
└── README.md     Repository documentation
```

## Platform Detection

OS and Omarchy are detected automatically with zero prompts. On a work or shared machine, apply just the single config you want using the commands above.

## Programming Languages

See [Programming Languages](docs/programming-languages.md) to set up Python, Rust and Kotlin on a new machine.

## Omarchy Plugins

Third-party Omarchy plugins are tracked in a manifest rather than copied into git.

```sh
./platforms/omarchy/sync-plugins.sh snapshot  # update manifest from installed plugins
./platforms/omarchy/sync-plugins.sh install   # restore missing plugins on a new machine
```
