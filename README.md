# Neovim Configuration Manual

> **Neovim version:** 0.10+ (required for `lazy.nvim`), 0.11+ for native LSP features
> **Plugin manager:** [lazy.nvim](https://github.com/folke/lazy.nvim)

---

## Table of Contents

1. [Installation & Prerequisites](#installation--prerequisites)
2. [Directory Structure](#directory-structure)
3. [File Reference](#file-reference)
4. [Core Features](#core-features)
5. [Plugin Management](#plugin-management)
6. [Adding or Removing Plugins](#adding-or-removing-plugins)
7. [LSP, Linters & Formatters](#lsp-linters--formatters)
8. [Keymap Quick Reference](#keymap-quick-reference)
9. [Troubleshooting](#troubleshooting)

---

## Installation & Prerequisites

> **Target OS:** Arch Linux, EndeavourOS, Manjaro, or any Arch-based distribution.

### Quick Install (Recommended)

A convenience script is included in this repository:

```bash
cd ~/.config/nvim
chmod +x prerequisite.sh
./prerequisite.sh
```

This script will automatically install:

| Category | What gets installed |
|----------|---------------------|
| **Core** | `neovim`, `git`, `curl`, `wget`, `ripgrep`, `fd`, `fzf`, `tree-sitter`, `xclip`, `unzip`, `tar`, `gzip` |
| **Runtimes** | `nodejs`, `npm`, `python`, `python-pip`, `go`, `rustup`, `clang`, `gcc` |
| **LSP servers** | `lua-language-server`, `pyright`, `bash-language-server`, `typescript-language-server`, `gopls`, `rust-analyzer` |
| **EFM tools (pacman)** | `stylua`, `luacheck`, `python-black`, `python-flake8`, `shellcheck`, `shfmt`, `cpplint`, `gofumpt`, `chafa`, `viu` |
| **EFM tools (npm)** | `prettierd`, `eslint_d`, `fixjson` |
| **EFM tools (go)** | `revive` |
| **Extras** | `pynvim` (Python provider), `alsa-utils` (Obsidian audio) |

The script is idempotent — it skips anything already present on your system.

### Manual Install

If you prefer to install packages manually, here are the equivalent `pacman` and `npm` commands:

```bash
# Core dependencies
sudo pacman -S neovim git curl wget ripgrep fd fzf tree-sitter xclip unzip tar gzip

# Language runtimes
sudo pacman -S nodejs npm python python-pip go rustup clang gcc
rustup default stable  # only needed once

# LSP servers
sudo pacman -S lua-language-server pyright bash-language-server \
               typescript-language-server gopls rust-analyzer

# EFM formatters & linters (available in official repos)
sudo pacman -S stylua luacheck python-black python-flake8 \
               shellcheck shfmt cpplint gofumpt chafa viu

# EFM tools not in official repos
sudo npm install -g prettierd eslint_d fixjson
go install github.com/mgechev/revive@latest

# Python Neovim provider (optional)
pip install --user pynvim
```

### Post-Install

1. **Restart Neovim** after the installation finishes.
2. Run `:checkhealth` to verify all components are detected.
3. **Install a Nerd Font** if you haven't already (required for statusline / file tree icons):
   ```bash
   sudo pacman -S ttf-jetbrains-mono-nerd
   # or
   sudo pacman -S ttf-hack-nerd
   ```

---

## Directory Structure

```
~/.config/nvim/
├── init.lua                     -- Entry point: requires all modules
├── manual.md                    -- This file
├── prerequisite.sh              -- One-click dependency installer (Arch-based)
├── lazy-lock.json               -- Auto-generated lockfile for lazy.nvim
├── lua/
│   ├── config/                  -- Core Neovim settings (no plugins required)
│   │   ├── options.lua          -- Vim options, UI, behavior
│   │   ├── keymaps.lua          -- General keymaps (leader = Space)
│   │   ├── autocmds.lua         -- General autocommands
│   │   └── statusline.lua       -- Custom dynamic statusline
│   ├── plugins/                 -- lazy.nvim plugin specs (one per file)
│   │   ├── catppuccin.lua       -- Colorscheme (priority 1000)
│   │   ├── treesitter.lua       -- Syntax highlighting & folding
│   │   ├── obsidian.lua         -- Obsidian vault integration
│   │   ├── nvim-tree.lua        -- File explorer
│   │   ├── fzf-lua.lua          -- Fuzzy finder
│   │   ├── mini.lua             -- Collection of mini.nvim modules
│   │   ├── lsp.lua              -- LSP, completion, formatting, diagnostics
│   │   ├── tmux-navigator.lua   -- Tmux pane navigation
│   └── utils/
│       └── terminal.lua         -- Floating terminal implementation
└── backup/                      -- User backup directory (external)
```

### Design Philosophy

- **`lua/config/`** — Pure Neovim settings that work without any third-party plugins.
- **`lua/plugins/`** — Each file is a **lazy.nvim spec** (returns a table with repo, dependencies, and config). `lazy.nvim` automatically discovers and loads them.
- **`lua/utils/`** — Standalone utilities that are not plugins but extend Neovim functionality (e.g., the floating terminal).

---

## File Reference

### `init.lua`

The bootstrap file. It sets the leader key, bootstraps **lazy.nvim**, loads core config, then sets up plugins.

```lua
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Bootstrap lazy.nvim (clones to ~/.local/share/nvim/lazy/lazy.nvim if missing)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.statusline")

require("lazy").setup({ spec = { import = "plugins" } })

require("utils.terminal")
```

**Important:** `vim.g.mapleader` MUST be set before `lazy.setup()` is called. The colorscheme (`catppuccin`) is declared as a plugin in `lua/plugins/catppuccin.lua` and loads with `priority = 1000`.

---

### `lua/config/options.lua`

Contains every `vim.opt` setting in one place:

| Category | Settings |
|----------|----------|
| **UI** | `number`, `relativenumber`, `cursorline`, `signcolumn`, `colorcolumn`, `pumblend`, `winblend`, `guicursor`, `fillchars` |
| **Indentation** | `tabstop=2`, `shiftwidth=2`, `expandtab`, `smartindent` |
| **Search** | `ignorecase`, `smartcase`, `hlsearch`, `incsearch` |
| **Files** | `undofile` (with auto-created `~/.vim/undodir`), `nobackup`, `noswapfile` |
| **Behavior** | `clipboard=unnamedplus`, `mouse=a`, `hidden`, `splitbelow`, `splitright` |
| **Folding** | `foldmethod=expr`, `foldexpr=treesitter`, `foldlevel=99` |
| **Obsidian** | `conceallevel=2` (required for Obsidian markdown rendering) |

---

### `lua/config/keymaps.lua`

General-purpose keymaps. Leader is `<Space>`.

| Key | Mode | Description |
|-----|------|-------------|
| `<leader>rc` | n | Edit `$MYVIMRC` |
| `<leader>rl` | n | Source `$MYVIMRC` |
| `j` / `k` | n | Wrap-aware movement (uses `gj`/`gk` when `wrap` is on) |
| `<leader>c` | n | Clear search highlights (`:nohl`) |
| `n` / `N` | n | Next / prev search result (centered) |
| `<C-d>` / `<C-u>` | n | Half-page scroll (centered) |
| `<leader>p` | x | Paste without overwriting register |
| `<leader>x` | n/v | Delete without yanking |
| `<leader>bn` / `<leader>bp` | n | Next / previous buffer |
| `<C-h/j/k/l>` | n | Tmux-aware window navigation (vim-tmux-navigator) |
| `<leader>sv` / `<leader>sh` | n | Vertical / horizontal split |
| `<C-Up/Down/Left/Right>` | n | Resize splits |
| `<A-j>` / `<A-k>` | n/v | Move line / selection up or down |
| `<` / `>` | v | Indent and reselect |
| `J` | n | Join lines while keeping cursor position |
| `<leader>pa` | n | Copy full file path to system clipboard |

LSP-specific keymaps are defined in `lua/plugins/lsp.lua` inside the `LspAttach` autocommand so they only exist when a language server is active.

---

### `lua/config/autocmds.lua`

| Event | Description |
|-------|-------------|
| `TextYankPost` | Briefly highlight yanked text |
| `BufReadPost` | Restore cursor to last known position (except in diff mode) |
| `FileType markdown/text/gitcommit` | Enable `wrap`, `linebreak`, and `spell` locally |

---

### `lua/config/statusline.lua`

A fully custom, Lua-powered statusline with the following features:

- **Dynamic focus:** Active windows show a rich statusline; inactive windows show a minimal one.
- **Mode indicator:** Nerd Font icon + mode name (NORMAL, INSERT, VISUAL, etc.).
- **Git branch:** Cached every 5 seconds with `` icon.
- **Filetype icon:** Icon mapped to ~30 languages (via Nerd Font devicons).
- **File size:** Human-readable size (`B`, `K`, `M`).
- **Transparent highlights:** Background set to `none` for many UI groups.

All helper functions (`mode_icon`, `git_branch`, `file_type`, `file_size`) are exposed globally as `_G.*` so they can be called from the statusline string via `%{v:lua...}`.

---

### `lua/plugins/` (lazy.nvim specs)

Unlike `vim.pack`, lazy.nvim does not use a centralized `init.lua` manifest. Instead, **every Lua file in `lua/plugins/` is automatically treated as a plugin spec**. Each file returns a table like:

```lua
return {
  "github/user/plugin.nvim",
  event = "VeryLazy",          -- when to load (lazy-loading)
  dependencies = { "other/plugin" },
  config = function()
    require("plugin").setup({})
  end,
}
```

You do not need to manually `require` each plugin — `lazy.nvim` handles discovery, lazy-loading, and installation.

---

### `lua/plugins/catppuccin.lua`

The colorscheme declaration. Uses `priority = 1000` so it loads before other plugins, and applies `vim.cmd.colorscheme("catppuccin")` in its `config` function.

---

### `lua/plugins/treesitter.lua`

- Installs and enables Tree-sitter parsers for 15+ languages.
- Uses the new `nvim-treesitter` `main` branch API (`treesitter.setup()`, `treesitter.install()`).
- Automatically starts Tree-sitter highlighting via a `FileType` autocommand if the parser is installed.
- Enables `foldexpr` folding (set in `options.lua`).

---

### `lua/plugins/obsidian.lua`

Integrates with an Obsidian vault:

- Detects OS via `/etc/os-release` (currently configured for **EndeavourOS** → `~/Documents/obsidian_note`).
- Uses `fzf-lua` as its picker.

| Key | Description |
|-----|-------------|
| `<leader>nn` | New note (switches workspace first) |
| `<leader>nf` | Find note (`quick_switch`) |
| `<leader>ns` | Search notes |
| `<leader>nt` | Open today's daily note |
| `<leader>nw` | Switch workspace |

> **To change the vault path:** Edit the `get_notes_path()` function in this file.

---

### `lua/plugins/nvim-tree.lua`

File explorer sidebar:

- Toggle: `<leader>e`
- Width: 35 columns
- `group_empty` enabled for nested folders
- Transparent background highlights applied

---

### `lua/plugins/fzf-lua.lua`

Fuzzy finder powered by `fzf`. All keymaps are under `<leader>f*`:

| Key | Command | Description |
|-----|---------|-------------|
| `<leader>ff` | `files()` | Find files |
| `<leader>fg` | `live_grep()` | Live grep in project |
| `<leader>fb` | `buffers()` | Switch buffers |
| `<leader>fh` | `help_tags()` | Search help tags |
| `<leader>fx` | `diagnostics_document()` | Buffer diagnostics |
| `<leader>fX` | `diagnostics_workspace()` | Workspace diagnostics |

Additional LSP-based fzf keymaps are registered in `lsp.lua` (`<leader>fr`, `<leader>ft`, `<leader>fs`, `<leader>fw`, `<leader>fi`).

---

### `lua/plugins/tmux-navigator.lua`

Seamless navigation between Neovim splits and tmux panes using `Ctrl+h/j/k/l`. The plugin lazy-loads when those keys are pressed to avoid startup overhead.

---

### `lua/plugins/mini.lua`

Configures the following `mini.nvim` modules:

| Module | Purpose |
|--------|---------|
| `mini.ai` | Enhanced text objects (around/inside) |
| `mini.comment` | `gc` / `gcc` to comment lines |
| `mini.move` | Move selections/lines with `Alt`+arrows (complements custom keymaps) |
| `mini.surround` | Add/delete/replace surrounding pairs (`sa`, `sd`, `sr`) |
| `mini.cursorword` | Underline word under cursor |
| `mini.indentscope` | Animated indent scope line |
| `mini.pairs` | Auto-insert closing pairs |
| `mini.trailspace` | Highlight and trim trailing whitespace |
| `mini.bufremove` | Safe buffer deletion (no layout changes) |
| `mini.notify` | Notification system |
| `mini.icons` | Icon provider (used by other plugins) |
| `mini.diff` | Git diff signs in the sign column |
| `mini.git` | Git integration (blame, etc.) |

Git-specific keymaps:

| Key | Description |
|-----|-------------|
| `]h` / `[h` | Next / previous git hunk |
| `<leader>hs` | Stage hunk |
| `<leader>hp` | Preview diff overlay |
| `<leader>hb` | Git blame at cursor |

---

### `lua/plugins/mason.lua`

Minimal setup for `mason.nvim`, which provides a UI to install LSP servers, DAP servers, linters, and formatters. Run `:Mason` to open the installer UI.

---

### `lua/plugins/lsp.lua`

The largest configuration file. It covers:

#### 1. Diagnostics

- Custom Nerd Font signs for Error, Warn, Hint, Info.
- Virtual text with `●` prefix.
- Rounded borders on all diagnostic floats.
- Keymaps: `<leader>td` (toggle), `<leader>q` (loclist), `<leader>dl` (line float).

#### 2. LSP Keymaps (buffer-local, via `LspAttach`)

| Key | Description |
|-----|-------------|
| `<leader>gd` | Go to definition (fzf-lua, jumps if single) |
| `<leader>gD` | Go to definition (native) |
| `<leader>gS` | Go to definition in vertical split |
| `<leader>ca` | Code action |
| `<leader>rn` | Rename symbol |
| `<leader>D` | Line diagnostics float |
| `<leader>d` | Cursor diagnostics float |
| `<leader>nd` / `<leader>pd` | Next / previous diagnostic |
| `K` | Hover documentation |
| `<leader>fr` | Find references (fzf-lua) |
| `<leader>ft` | Type definitions (fzf-lua) |
| `<leader>fs` | Document symbols (fzf-lua) |
| `<leader>fw` | Workspace symbols (fzf-lua) |
| `<leader>fi` | Implementations (fzf-lua) |
| `<leader>oi` | Organize imports + format (if supported) |

#### 3. Completion (`blink.cmp`)

- Replaces `nvim-cmp` with a Rust-powered fuzzy matcher.
- Sources: LSP → path → buffer → snippets.
- Snippet engine: LuaSnip.
- Menu is hidden in `markdown` buffers (useful for Obsidian).
- Keymap: `Ctrl+Space` to show, `Ctrl+j/k` to navigate, `Enter` to accept.

#### 4. Language Servers

| Server | Filetypes | Notes |
|--------|-----------|-------|
| `lua_ls` | Lua | Recognizes `vim` global |
| `pyright` | Python | Type checking |
| `bashls` | Shell | Bash language server |
| `ts_ls` | JS/TS | TypeScript language server |
| `gopls` | Go | Official Go language server |
| `clangd` | C/C++ | LLVM-based |
| `efm` | Many | Unified linting & formatting (see below) |

#### 5. EFM Language Server (Linting & Formatting)

EFM aggregates external CLI tools into a single LSP. The following tools are mapped:

| Filetype | Formatter | Linter |
|----------|-----------|--------|
| Lua | `stylua` | `luacheck` |
| Python | `black` | `flake8` |
| JS/TS/JSX/TSX/Vue/Svelte | `prettier_d` | `eslint_d` |
| JSON/JSONC | `fixjson` | `eslint_d` |
| Markdown | `prettier_d` | — |
| Shell | `shfmt` | `shellcheck` |
| C/C++ | `clang_format` | `cpplint` |
| Go | `gofumpt` | `go_revive` |
| HTML/CSS | `prettier_d` | — |

> **You must install these tools yourself** (via Mason, pacman, npm, etc.). EFM will fail silently if a tool is missing.

#### 6. Format on Save

A `BufWritePre` autocmd automatically formats supported files **only** when:
- The buffer is a real file (`buftype == ""`).
- The buffer is modifiable and has a name.
- The `efm` client is attached to the buffer.

This prevents annoying "no changes made" prompts or formatter errors on temporary buffers.

#### 7. Rust (`rustaceanvim`)

Configured to use `blink.cmp` capabilities instead of the old `cmp-nvim-lsp` bridge.

---

### `lua/utils/terminal.lua`

A reusable **floating terminal** implementation:

- Opens a centered floating window (80% width/height) with a rounded border.
- Reuses the same terminal buffer across toggles.
- Auto-closes the window on `BufLeave`.
- Auto-deletes terminal buffers on `TermClose` if exit status is `0`.
- Terminal mode UI settings: no numbers, no sign column.

| Key | Mode | Description |
|-----|------|-------------|
| `<leader>t` | n | Toggle floating terminal |
| `<Esc>` | t | Exit terminal-mode to normal-mode |
| `<C-q>` | t | Close floating terminal |

---

## Plugin Management

This configuration uses **[lazy.nvim](https://github.com/folke/lazy.nvim)** — the most popular Neovim plugin manager. It provides automatic lazy-loading, a nice UI, health checks, and a lockfile.

### How `lazy.nvim` works

- Plugins are declared as **specs** in `lua/plugins/*.lua`.
- Each file returns a Lua table describing the plugin, dependencies, and its `config` function.
- `lazy.nvim` automatically lazy-loads plugins based on events, commands, filetypes, or keymaps.
- Run `:Lazy` to see the status of all plugins.
- A lockfile (`lazy-lock.json`) pins exact commits for reproducibility.

### Plugin spec anatomy

```lua
return {
  "username/plugin.nvim",     -- GitHub repo shorthand
  dependencies = { ... },     -- Plugins that must load first
  event = "VeryLazy",         -- Load on: VeryLazy, BufReadPre, CmdLineEnter, etc.
  ft = { "lua", "python" },   -- Load only for these filetypes
  cmd = { "SomeCommand" },    -- Load when command is run
  keys = { "<leader>x" },     -- Load when keymap is pressed
  config = function()         -- Setup code (runs when plugin loads)
    require("plugin").setup({})
  end,
}
```

### Current Plugin List

| Plugin | Purpose | Loaded when |
|--------|---------|-------------|
| `catppuccin/nvim` | Colorscheme | Startup (`priority = 1000`) |
| `echasnovski/mini.nvim` | 20+ utilities (ai, comment, surround, diff, git, etc.) | Startup |
| `ibhagwan/fzf-lua` | Fuzzy finder | Keymap press |
| `nvim-tree/nvim-tree.lua` | File explorer | Keymap press |
| `nvim-treesitter/nvim-treesitter` | Syntax highlighting & parsing | Startup |
| `neovim/nvim-lspconfig` | LSP client configurations | `BufReadPre` / `BufNewFile` |
| `mason-org/mason.nvim` | LSP/tool installer UI | Dependency of lspconfig |
| `creativenull/efmls-configs-nvim` | Pre-built EFM configs | Dependency of lspconfig |
| `saghen/blink.cmp` | Completion engine | Dependency of lspconfig |
| `L3MON4D3/LuaSnip` | Snippet engine | Dependency of lspconfig |
| `obsidian-nvim/obsidian.nvim` | Obsidian vault integration | Keymap press |
| `mrcjkb/rustaceanvim` | Enhanced Rust tooling | Dependency of lspconfig |
| `christoomey/vim-tmux-navigator` | Seamless tmux pane navigation | Keymap press (`<C-h/j/k/l>`) |

---

## Adding or Removing Plugins

### Adding a plugin

1. Create a new file in `lua/plugins/` named after the plugin (e.g., `lua/plugins/my-plugin.lua`).

2. Return a lazy.nvim spec:

```lua
return {
  "github-username/my-plugin",
  event = "VeryLazy",        -- or "BufReadPre", "InsertEnter", etc.
  config = function()
    require("my-plugin").setup({})
  end,
}
```

3. Save and restart Neovim. `lazy.nvim` will automatically install the plugin.

**Optional:** Add `dependencies = { ... }`, `keys = { ... }`, or `ft = { ... }` to control when it loads.

### Removing a plugin

1. Delete its spec file from `lua/plugins/`.
2. Restart Neovim. `lazy.nvim` will remove it automatically (or run `:Lazy clean` immediately).

### Updating plugins

Run `:Lazy update` inside Neovim, or:

```bash
nvim --headless -c 'Lazy! update' -c 'qa!'
```

This updates `lazy-lock.json` and fetches the latest commits.

---

## LSP, Linters & Formatters

> **Tip:** The easiest way to get everything is to run the included [`prerequisite.sh`](#installation--prerequisites) script. The instructions below are for manual or fine-grained installation.

### Installing LSP servers

You have two options:

1. **Via Mason** (recommended for beginners):
   ```vim
   :Mason
   ```
   Use the interactive UI to install `lua-language-server`, `pyright`, `typescript-language-server`, etc.

2. **Via system package manager** (recommended if you prefer native packages):
   ```bash
   # Arch / EndeavourOS
   sudo pacman -S lua-language-server pyright bash-language-server \
                  typescript-language-server gopls clangd
   ```

### Installing formatters & linters for EFM

EFM does **not** install tools for you. Install them via your package manager:

```bash
# Available in official Arch repos
sudo pacman -S stylua luacheck python-black python-flake8 \
               shellcheck shfmt cpplint gofumpt

# Not in official repos — install via npm / go
sudo npm install -g prettierd eslint_d fixjson
go install github.com/mgechev/revive@latest
```

After installing, restart Neovim. EFM will attach automatically when you open a supported file.

### Checking if a server is attached

Run `:LspInfo` (provided by `nvim-lspconfig`) to see which clients are active in the current buffer.

---

## Keymap Quick Reference

### Leader Key: `<Space>`

#### General
| Key | Action |
|-----|--------|
| `<leader>rc` | Edit init.lua |
| `<leader>rl` | Reload init.lua |
| `<leader>c` | Clear search highlight |
| `<leader>pa` | Copy absolute file path |
| `<leader>t` | Toggle floating terminal |

#### Buffers & Windows
| Key | Action |
|-----|--------|
| `<leader>bn` | Next buffer |
| `<leader>bp` | Previous buffer |
| `<leader>sv` | Vertical split |
| `<leader>sh` | Horizontal split |
| `<C-h/j/k/l>` | Navigate windows / tmux panes |

#### File Explorer & Search
| Key | Action |
|-----|--------|
| `<leader>e` | Toggle NvimTree |
| `<leader>ff` | Find files (fzf) |
| `<leader>fg` | Live grep (fzf) |
| `<leader>fb` | Buffers (fzf) |
| `<leader>fh` | Help tags (fzf) |

#### LSP
| Key | Action |
|-----|--------|
| `<leader>gd` | Go to definition |
| `<leader>gD` | Go to definition (native) |
| `<leader>gS` | Go to definition (vsplit) |
| `<leader>ca` | Code action |
| `<leader>rn` | Rename |
| `<leader>d` / `<leader>D` | Diagnostics (cursor / line) |
| `<leader>nd` / `<leader>pd` | Next / prev diagnostic |
| `K` | Hover docs |
| `<leader>fr` | Find references |
| `<leader>oi` | Organize imports |
| `<leader>td` | Toggle diagnostics |

#### Git (mini.diff / mini.git)
| Key | Action |
|-----|--------|
| `]h` / `[h` | Next / prev hunk |
| `<leader>hs` | Stage hunk |
| `<leader>hp` | Preview diff overlay |
| `<leader>hb` | Git blame at cursor |

#### Obsidian
| Key | Action |
|-----|--------|
| `<leader>nn` | New note |
| `<leader>nf` | Find note |
| `<leader>ns` | Search notes |
| `<leader>nt` | Today's note |
| `<leader>nw` | Switch workspace |

---

## Troubleshooting

### "Colorscheme 'catppuccin' not found"

This happens on the very first run if `catppuccin` hasn't been downloaded yet. `lazy.nvim` downloads plugins asynchronously on first boot. **Restart Neovim** after the first launch. If the issue persists, run `:Lazy` to check the plugin status.

### EFM is not formatting on save

1. Run `:LspInfo` and verify `efm` is attached.
2. Ensure the required formatter binary exists in your `$PATH` (e.g., `which stylua`).
3. Check `:messages` or `:lua print(vim.inspect(vim.lsp.get_clients({bufnr=0})))` for errors.

### No icons in statusline / file tree

You need a **Nerd Font** patched font (e.g., "Hack Nerd Font", "JetBrainsMono Nerd Font"). Set your terminal emulator to use one.

### Treesitter parsers not installing

Run `:TSUpdate` manually after startup, or check for compilation errors in `:messages`. You may need `gcc`, `g++`, or `tree-sitter-cli` installed.

### Plugin not loading after editing `init.lua`

`lazy.nvim` reads the lockfile (`lazy-lock.json`). If you changed a version constraint or branch, run:

```vim
:Lazy update
```

Or delete the lockfile and restart Neovim to re-resolve everything.

---

## Customization Tips

- **Change the colorscheme:** Replace `catppuccin` in `lua/plugins/catppuccin.lua` with any other installed colorscheme.
- **Add a new language server:** Add its config to `lua/plugins/lsp.lua` with `vim.lsp.config("server_name", { ... })`, then add the name to the `vim.lsp.enable({ ... })` list.
- **Disable format-on-save:** Remove or comment out the `BufWritePre` autocmd at the bottom of `lua/plugins/lsp.lua`.
- **Change the Obsidian vault path:** Edit `get_notes_path()` in `lua/plugins/obsidian.lua`.

---

*Happy editing!* 🚀
