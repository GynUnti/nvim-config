# Bug Fixes Log

This document records bugs encountered during the refactoring of this Neovim configuration, their root causes, and the fixes applied.

---

## Bug #1: `prerequisite.sh` fails with rustup/rust package conflict

**Status:** ✅ Fixed

### Symptom

Running `./prerequisite.sh` fails with:

```
:: rustup-1.29.0-2 and rust-1:1.97.1-1 are in conflict. Remove rust? [y/N]
error: unresolvable package conflicts detected
error: failed to prepare transaction (conflicting dependencies)
:: rustup-1.29.0-2 and rust-1:1.97.1-1 are in conflict
```

### Root Cause

On Arch Linux, the `rust` package (which provides `rustc`, `cargo`, etc.) and `rustup` **cannot coexist** — they are mutually exclusive. The script unconditionally tried to install `rustup` via pacman without checking whether a Rust toolchain was already present.

Users who already installed Rust through the `rust` package (common on EndeavourOS/Arch) would hit this conflict.

### Fix

Modified `prerequisite.sh` to check for an existing Rust toolchain before attempting to install `rustup`:

```bash
# Rust: install rustup only if rustc/cargo are not already present.
# The 'rust' package (from Arch repos) and 'rustup' conflict with each other.
if command -v rustc &>/dev/null && command -v cargo &>/dev/null; then
    info "Rust toolchain already present (rustc + cargo), skipping rustup."
else
    info "Installing rustup..."
    sudo pacman -S --needed --noconfirm rustup
    if ! rustup show active-toolchain &>/dev/null; then
        info "Setting up Rust default toolchain..."
        rustup default stable
    fi
fi
```

### Affected File

- `prerequisite.sh`

---

## Bug #2: Grey/black bar on right side + opaque statusline after config refactoring

**Status:** ✅ Fixed

### Symptom

After splitting the monolithic `init.lua` into modular files, two visual regressions appeared:

1. **A grey/black vertical bar on the right-hand side** of the editor window (previously invisible).
2. **The statusline at the bottom lost its transparent background**, showing a solid grey/black color instead.

### Root Cause

**Load order inversion.**

In the original single-file `init.lua`, the execution order was:

```lua
vim.cmd.colorscheme("catppuccin")   -- 1. Colorscheme loads FIRST
set_transparent()                    -- 2. Transparent highlights applied AFTER
-- (plugin-specific highlights also set after colorscheme)
```

After refactoring, the order became:

```lua
-- init.lua
require("config.statusline")         -- 1. set_transparent() runs
require("plugins")                   -- 2. vim.cmd.colorscheme("catppuccin") runs LATER
```

When a colorscheme loads, it **resets all highlight groups** to its own definitions. Since `set_transparent()` (which makes `ColorColumn`, `StatusLine`, `StatusLineNC`, etc. transparent) now runs **before** the colorscheme, catppuccin overwrites those transparent settings:

- `ColorColumn` → reset to catppuccin's grey background → visible vertical bar at column 100
- `StatusLine` / `StatusLineNC` → reset to catppuccin's grey background → opaque statusline

The same issue affected `nvim-tree.lua`, where plugin-specific transparent highlights were set before the colorscheme loaded.

### Fix

Added a `ColorScheme` autocommand in both affected files so transparency is **re-applied after every colorscheme change**:

**`lua/config/statusline.lua`:**
```lua
set_transparent()

-- Re-apply transparency after every colorscheme change (catppuccin overwrites these)
vim.api.nvim_create_autocmd("ColorScheme", {
    callback = set_transparent,
})
```

**`lua/plugins/nvim-tree.lua`:**
```lua
local function set_nvim_tree_transparent()
    vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { bg = "none" })
    -- ... other highlights ...
end

set_nvim_tree_transparent()

-- Re-apply after colorscheme changes (catppuccin overwrites these)
vim.api.nvim_create_autocmd("ColorScheme", {
    callback = set_nvim_tree_transparent,
})
```

### Key Insight

> Any `vim.api.nvim_set_hl()` calls that customize highlight groups **must either run after the colorscheme loads, or be wrapped in a `ColorScheme` autocommand** to survive colorscheme switches.

### Affected Files

- `lua/config/statusline.lua`
- `lua/plugins/nvim-tree.lua`

---

## General Refactoring Lesson

When splitting a monolithic config into modules, pay special attention to **temporal dependencies** — code that must run in a specific order relative to other code. Colorschemes are a common trap: they reset highlight groups globally, so any custom highlight tweaks must be applied *after* them or protected with autocommands.

A useful pattern for the future:

```lua
local function apply_custom_highlights()
    -- your highlight overrides
end

-- Apply now (for default/no colorscheme scenarios)
apply_custom_highlights()

-- Re-apply whenever colorscheme changes
vim.api.nvim_create_autocmd("ColorScheme", {
    callback = apply_custom_highlights,
})
```
