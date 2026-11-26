-- Lua: language server, plus knowledge of Neovim's Lua API for editing this
-- config. Lua's tree-sitter parser ships with Neovim, so none is added.

return {
  -- lua_ls: install it and set its options.
  {
    "mason-org/mason-lspconfig.nvim",
    opts = {
      ensure_installed = { "lua_ls" },
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              -- Don't let the server reformat Lua files on save.
              format = { enable = false },
            },
          },
        },
      },
    },
  },

  -- Makes lua_ls understand Neovim's Lua API (vim.*) and installed plugins.
  -- Libraries are added only when the code uses them, which keeps the
  -- server fast.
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

  -- Completion for Neovim's Lua API from lazydev (only active in Lua files).
  {
    "saghen/blink.cmp",
    opts = {
      sources = {
        default = { "lazydev" },
        providers = {
          -- score_offset ranks its items above the other sources.
          lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        },
      },
    },
  },
}
