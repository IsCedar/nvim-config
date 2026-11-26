-- Language servers: install them (mason), know how to start them
-- (nvim-lspconfig), and start them for the right files (mason-lspconfig).
-- Key mappings and diagnostics are in lua/config/lsp.lua.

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
    opts = {},
    config = function(_, opts)
      require("mason").setup(opts)

      -- mason-lspconfig (below) only installs language servers. Other tools
      -- (debug adapters, formatters, ...) are listed here and installed in
      -- the background if missing.
      local tools = { "codelldb" }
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
  -- (lsp/lua_ls.lua, ...) with the command, filetypes and root markers.
  -- Neovim reads them automatically; this plugin has no setup().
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
    opts = {
      -- Installed automatically if missing.
      ensure_installed = { "lua_ls" },
      -- rust-analyzer is started by rustaceanvim (lua/plugins/rust.lua);
      -- enabling it here as well would attach two copies to each Rust file.
      automatic_enable = { exclude = { "rust_analyzer" } },
    },
    config = function(_, opts)
      -- vim.lsp.config(name, cfg) merges cfg into the server's config from
      -- nvim-lspconfig; it must be set before the server starts.
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            -- Don't let the server reformat Lua files on save.
            format = { enable = false },
          },
        },
      })
      require("mason-lspconfig").setup(opts)
    end,
  },

  -- Makes lua_ls understand Neovim's Lua API (vim.*) and installed plugins
  -- while editing this config. Libraries are added only when the code uses
  -- them, which keeps the server fast.
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        -- Types for vim.uv (libuv bindings), loaded once "vim.uv" appears.
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        -- Types for the global `Snacks` table.
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },
}
