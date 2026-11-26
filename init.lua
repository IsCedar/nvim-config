-- Entry point. Neovim runs this file first on every start.
-- Keep it short: set the things that must exist before any plugin loads,
-- then hand over to the modules under lua/config/.

-- Leader keys must be set BEFORE lazy.nvim loads plugins.
vim.g.mapleader = " " -- <Leader> = Space
vim.g.maplocalleader = "," -- <LocalLeader> = comma

-- Editor options (lua/config/options.lua). Set before plugins load, so
-- plugins start up seeing the final values.
require("config.options")

-- Plugin-independent key mappings and autocommands.
require("config.keymaps")
require("config.autocmds")

-- Diagnostics, LSP key mappings and format on save.
require("config.lsp")

-- Bootstrap and configure the plugin manager (lua/config/lazy.lua).
require("config.lazy")
