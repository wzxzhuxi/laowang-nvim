# AGENTS.md

This file provides guidance to the AI agent when working with code in this repository.

## Repo overview

- Personal Neovim config (`wzxzhuxi/laowang-nvim`) based on NvChad/starter. NvChad is a lazy-managed plugin in `stdpath("data")/lazy/NvChad` — never edit it directly; override behavior via `lua/chadrc.lua`, `lua/options.lua`, `lua/mappings.lua`, `lua/plugins/init.lua`, and `lua/configs/*`.
- `term-mgr.nvim` is a separate plugin repo (`wzxzhuxi/term-mgr.nvim`, source checkout at `~/Projects/term-mgr.nvim`) loaded by lazy.nvim. `lua/mappings.lua` calls `require("term_mgr").setup()` after `require "nvchad.mappings"` so its `<leader>h` mapping overrides NvChad's terminal mapping — keep that order. Changes to `term-mgr` belong in that separate repo, not here.
- `lua/start_page.lua` is a custom animated splash screen shown only on `VimEnter` with no file arguments.
- `install.sh` is the one-click setup script for new machines (clones to `~/.config/nvim`, backs up an existing config, installs plugins).

## Style

- Follow `.stylua.toml` by hand: 2-space indent, 120-column limit, double quotes, no call parentheses (`require "x"`, `setup { ... }`). `stylua` is not installed and format-on-save is disabled in `lua/configs/conform.lua`, so formatting is never applied automatically.

## Verification

- There is no test suite. After editing Lua, verify it loads cleanly with `nvim --headless '+q'` and check the output for Lua errors.
- Lint with `selene .` from the repo root (configured via `selene.toml` and the custom `vim` std in `vim.yml`).

## Git

- Only commit, branch, or push when explicitly asked.
- Plugins are pinned by `lazy-lock.json`; keep it committed so new machines install the same versions.
