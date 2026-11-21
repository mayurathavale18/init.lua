# Neovim config

A personal Neovim configuration for macOS. Native `vim.pack` installs the plugins, and `nvim-pack-lock.json` records their revisions. Language servers, linters, and debug adapters use the tools installed on the Mac or in the project.

## Install on a Mac

Install Apple's Command Line Tools if needed with `xcode-select --install`, then install the core tools through Homebrew:

```sh
brew install neovim git ripgrep tree-sitter-cli
# Optional Git UI
brew install lazygit
```

Use Neovim 0.12 or newer and Tree-sitter CLI 0.26.1 or newer. Once you have the repo URL, clone it into `~/.config/nvim`. If that directory already exists, move your existing config somewhere safe before cloning. Launch `nvim` and allow `vim.pack` to install the plugins. Missing Tree-sitter parsers are installed in the background. Reopen any file you opened before its parser finished installing.

Start Neovim from a shell that exposes the tools you use on `PATH`. Ghostty and a Nerd Font are optional. TokyoNight uses the terminal's background, so configure opacity in the terminal if you want translucency.

## Language tools

| Language | Dependencies |
| --- | --- |
| Go | Go, `gopls` for LSP and nearest-test lookup, and Delve for debugging. |
| Rust | Rust and Cargo via rustup, with `rust-analyzer`, `rust-src`, `clippy`, and `rustfmt`. The debugger uses `xcrun lldb-dap` from Apple's Command Line Tools. |
| Python | Python 3, `ty` for LSP, Ruff for lint and format, and an isolated `debugpy` installation for debugging. Tested with Python 3.15. |
| TypeScript | Bun and a project-local TypeScript 7 compiler. Biome starts when the project includes both a local Biome dependency and a `biome.json` or `biome.jsonc`. Debugging uses Node and standalone Microsoft js-debug. |
| Lua | LuaLS for Neovim API and plugin-spec completion, diagnostics, and manual formatting. |

### Go and Rust

```sh
go install golang.org/x/tools/gopls@v0.24.0
go install github.com/go-delve/delve/cmd/dlv@v1.27.2
# Add this to your shell config if Go's default bin directory is not on PATH.
export PATH="$PATH:$HOME/go/bin"

rustup component add rust-analyzer rust-src clippy rustfmt
xcrun --find lldb-dap
```

If you use a custom `GOBIN` or `GOPATH`, put the corresponding binary directory on `PATH`.

### Python

```sh
brew install ty ruff
nvim_data="${XDG_DATA_HOME:-$HOME/.local/share}/${NVIM_APPNAME:-nvim}"
python3 -m venv "$nvim_data/tools/debugpy"
"$nvim_data/tools/debugpy/bin/python" -m pip install debugpy==1.8.22
```

The debugger runs project code with its `.venv` interpreter when available, then an activated virtual environment, then `python3`.

### TypeScript

For a new Bun project, install the dependencies in the project directory:

```sh
bun add -d typescript@7.0.2
# Optional, for projects that use a Biome config
bun add -d @biomejs/biome@2.6.8
```

For debugging, install Node through nvm or your preferred version manager. The direct TypeScript launch was tested with Node 26.13.1, including explicit extensions in relative TypeScript imports. Install the standalone debugger once per Neovim data directory:

```sh
nvim_data="${XDG_DATA_HOME:-$HOME/.local/share}/${NVIM_APPNAME:-nvim}"
(
  set -eu
  js_debug_tmp=$(mktemp -d)
  trap 'rm -rf "$js_debug_tmp"' EXIT
  archive="$js_debug_tmp/js-debug.tar.gz"
  curl -fsSL 'https://github.com/microsoft/vscode-js-debug/releases/download/v1.140.1/js-debug-dap-v1.140.1.tar.gz' -o "$archive"
  printf '%s  %s\n' c72fab31bcbfdce6ad1f42adfd28eff8d4681dd3b03b5e2e6f9e72e6f9927faf "$archive" | shasum -a 256 -c
  tar -xzf "$archive" -C "$js_debug_tmp"
  test ! -e "$nvim_data/tools/js-debug"
  mkdir -p "$nvim_data/tools"
  mv "$js_debug_tmp/js-debug" "$nvim_data/tools/js-debug"
)
```

### Lua

```sh
brew install lua-language-server
```

LuaLS enables completion and signature help for Neovim APIs such as `vim.pack.add`, and `Space c f` formats the current Lua buffer. Projects with `init.lua` and `nvim-pack-lock.json` also load Neovim's runtime type definitions and LuaJIT settings. Tested with LuaLS 3.19.2.

## Keymaps

Space is the leader. Pause after it to open WhichKey.

| Keys | Action |
| --- | --- |
| `Space f f` / `Space f g` / `Space f b` | Find files / search project text / find buffers |
| `Space f t` | Pick a TokyoNight variant for this session |
| `Space e e` / `Space e f` | Toggle the file tree / reveal the current file |
| `Space w h/j/k/l` | Focus a split left, down, up, or right |
| `Space T o/c/n/p/h/l` | Open, close, switch, or reorder tab pages |
| `gd` / `grr` / `Space c f` | LSP definition / references / manual formatting |
| `Space g g` | Open LazyGit for the current repository |
| `Space t n/p/a/d` | Run nearest, package, or module Go tests, or debug the nearest Go test |
| `Space D b` / `Space D l` | Toggle breakpoint / launch the Rust, Python, or TypeScript debugger |

Inside the explorer, `g?` lists file operations. Formatting is manual.

## Clean-install check

Run this from a shell with the core dependencies available. Set `repo` to your clone URL, or to an existing local Git repository for a rehearsal:

```sh
repo=/path/to/nvim-repo
sandbox=$(mktemp -d)
git clone "$repo" "$sandbox/config/nvim"
env NVIM_APPNAME=nvim \
  XDG_CONFIG_HOME="$sandbox/config" \
  XDG_DATA_HOME="$sandbox/data" \
  XDG_STATE_HOME="$sandbox/state" \
  XDG_CACHE_HOME="$sandbox/cache" \
  nvim
```

Let the parser installation finish before exiting. Reopen using the same environment and run `:checkhealth nvim-treesitter`. Open a project and verify the theme, `Space w h/j/k/l` with splits, Telescope file and text search, and explorer reveal. For the full language setup, install the selected debug adapters under the isolated data directory and check LSP attachment, manual formatting, and one breakpoint. On another Mac, also check clipboard access and translucent rendering in your terminal.

After a Tree-sitter plugin update, run `:TSUpdate` to keep the parsers in sync with the plugin revision.
