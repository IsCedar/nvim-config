-- Language servers and other external tools: install them (mason), know how
-- to start them (nvim-lspconfig), and start them for the right files
-- (mason-lspconfig). Nothing language-specific is listed here: each language
-- file in lua/plugins/ adds its own entries to the lists and tables below.
-- Key mappings and diagnostics are in lua/config/lsp.lua.
--
-- How the adding works: when several specs name the same plugin, lazy.nvim
-- merges their `opts`. Tables are merged key by key, but a list from a later
-- spec would replace an earlier one. Keys listed in `opts_extend` are lists
-- that get appended to instead.

return {
  -- Package manager for external tools (language servers, formatters,
  -- debuggers). Installs into stdpath("data")/mason and puts its bin/
  -- directory on Neovim's PATH, independent of system package managers.
  {
    "mason-org/mason.nvim",
    -- Load when one of these commands is used (or when another plugin
    -- needs it first).
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonLog" },
    keys = {
      { "<Leader>pm", "<Cmd>Mason<CR>", desc = "Mason installer" },
    },
    opts_extend = { "ensure_installed" },
    opts = {
      -- Tools that aren't language servers (debug adapters, formatters, ...)
      -- to install in the background if missing. This key is ours, not
      -- mason's, so it is taken out before calling setup().
      ensure_installed = {},
    },
    config = function(_, opts)
      local tools = opts.ensure_installed
      opts.ensure_installed = nil
      require("mason").setup(opts)

      local registry = require("mason-registry")
      -- refresh() loads the package list first; the callback runs after.
      registry.refresh(function()
        for _, name in ipairs(tools) do
          local pkg = registry.get_package(name)
          if not pkg:is_installed() then
            pkg:install()
          end
        end
      end)
    end,
  },

  -- Ready-made configs: one file per server under its lsp/ directory
  -- (command, filetypes and root markers). Neovim reads them automatically;
  -- this plugin has no setup().
  { "neovim/nvim-lspconfig", lazy = true },

  -- Connects the two: installs servers by their lspconfig names, and calls
  -- vim.lsp.enable() for every server mason has installed.
  {
    "mason-org/mason-lspconfig.nvim",
    -- Load just before the first file is read (BufReadPre) or a new file is
    -- created (BufNewFile): servers only matter once there is a file.
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      -- Loading blink.cmp first registers its completion capabilities for
      -- every server (vim.lsp.config("*")) before any of them start.
      "saghen/blink.cmp",
    },
    opts_extend = { "ensure_installed", "automatic_enable.exclude" },
    opts = {
      -- Servers to install automatically if missing.
      ensure_installed = {},
      -- Installed servers are enabled automatically, except these (for
      -- servers that a language plugin starts by itself).
      automatic_enable = { exclude = {} },
      -- Per-server settings, keyed by lspconfig name. This key is ours, not
      -- mason-lspconfig's: each entry is passed to vim.lsp.config(name, cfg),
      -- which merges it into the server's config from nvim-lspconfig.
      servers = {},
    },
    config = function(_, opts)
      -- vim.lsp.config() must run before the server starts.
      for name, cfg in pairs(opts.servers) do
        vim.lsp.config(name, cfg)
      end
      opts.servers = nil
      require("mason-lspconfig").setup(opts)
    end,
  },
}
