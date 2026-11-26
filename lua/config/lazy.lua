-- Installs lazy.nvim on first start, then tells it where our plugin specs live.
-- Note: lazy writes lazy-lock.json next to init.lua (~/.config/nvim/).
-- It pins every plugin's version; commit it with the rest of the config.

-- 1. Bootstrap -----------------------------------------------------------------
-- lazy.nvim lives in ~/.local/share/nvim/lazy/lazy.nvim, next to every plugin
-- it installs. stdpath() keeps this portable across machines and OSes.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- fs_stat returns nil when the path doesn't exist, i.e. on the very first start.
if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  -- "stable" tracks tagged releases only, so a fresh install never lands on
  -- an in-progress commit. --filter=blob:none makes a partial clone:
  -- history without old file contents, much faster to download.
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath })
  -- shell_error holds the exit code of the last system() call; 0 = success.
  if vim.v.shell_error ~= 0 then
    -- Clone failed (e.g. no network): show git's output and quit cleanly
    -- instead of continuing with a half-working editor.
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

-- Put lazy.nvim at the front of the runtimepath so require("lazy") finds it.
vim.opt.rtp:prepend(lazypath)

-- 2. Setup ---------------------------------------------------------------------
-- Only the options we change are listed; everything else keeps lazy's defaults
-- (see :help lazy.nvim-configuration). By default lazy also installs any
-- missing plugin automatically at startup.
require("lazy").setup({
  -- Load every file in lua/plugins/ as a plugin spec.
  -- Each file returns one table (or a list of tables) describing a plugin.
  spec = {
    { import = "plugins" },
  },

  -- Colorscheme for lazy's own window during a fresh install.
  -- Falls back to the built-in "habamax" if kanagawa isn't downloaded yet.
  install = { colorscheme = { "kanagawa", "habamax" } },

  -- None of our plugins need LuaRocks packages. Turning this off avoids an
  -- extra "hererocks" install and checkhealth warnings.
  rocks = { enabled = false },

  -- Still auto-reload when files in lua/plugins/ change, just without
  -- a notification every time.
  change_detection = { notify = false },

  performance = {
    rtp = {
      -- Built-in runtime plugins we never use; skipping them speeds up startup.
      -- netrwPlugin (the built-in file browser behind `nvim .` and :Explore)
      -- is deliberately kept.
      disabled_plugins = {
        "gzip", -- edit .gz files in place
        "tarPlugin", -- browse .tar archives
        "zipPlugin", -- browse .zip archives
        "tohtml", -- :TOhtml export
        "tutor", 
      },
    },
  },
})
