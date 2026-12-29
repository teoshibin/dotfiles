# Programming Languages

chezmoi applies the Neovim config. The language toolchains are installed once per machine, with the steps below.

| Language | Toolchain | Language server | Neovim plugin |
|---|---|---|---|
| Python | [uv](https://docs.astral.sh/uv/) | [ty](https://docs.astral.sh/ty/) and [Ruff](https://docs.astral.sh/ruff/), from Mason | None |
| Rust | [rustup](https://rustup.rs/) | rust-analyzer, from the toolchain | [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) |
| Kotlin | A JDK | kotlin-lsp, from Mason | [kotlin.nvim](https://github.com/AlexandrosAlexiou/kotlin.nvim) |

Neovim installs its plugins, the Mason servers and the syntax parsers when it first opens. Mason needs Python to install ty, and the parsers need a C compiler and the `tree-sitter` command.

## Linux

[mise](https://mise.jdx.dev/) installs the toolchains. Omarchy includes it.

### Python

```sh
mise use -g uv
```

### Rust

```sh
# Follow the version in a project's rust-toolchain.toml
mise settings add idiomatic_version_file_enable_tools rust

# Install Rust, then its language server and standard library source
mise use -g rust
mise exec -- rustup component add rust-analyzer rust-src
```

### Everyday commands

```sh
mise ls             # installed tools and versions
mise use rust@1.99  # pin a version for the current project
mise upgrade rust   # update Rust
```

After an update, run the `rustup component add` line again if Neovim cannot start rust-analyzer.

## macOS and Windows

Install uv and rustup from their own sites, then add the Rust language server:

```sh
rustup component add rust-analyzer rust-src
```
