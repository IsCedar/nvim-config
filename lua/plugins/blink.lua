-- Completion menu while typing: suggestions from language servers, file
-- paths, snippets and words in open buffers.

return {
  "saghen/blink.cmp",
  -- Release tags come with a prebuilt binary for the fuzzy matcher (written
  -- in Rust); "1.*" means the newest 1.x release, never a development commit.
  version = "1.*",
  event = { "InsertEnter", "CmdlineEnter" },

  opts = {
    keymap = {
      -- Start from the "enter" preset (Enter accepts, Ctrl-Space opens the
      -- menu, Ctrl-e closes it, Ctrl-b / Ctrl-f scroll documentation), then
      -- override a few keys.
      -- Each key lists commands to try in order; "fallback" means "do what
      -- the key would do without blink".
      preset = "enter",
      ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      ["<C-j>"] = { "select_next", "fallback" },
      ["<C-k>"] = { "select_prev", "fallback" },
    },

    completion = {
      -- Nothing is selected when the menu opens, so Enter only accepts an item
      -- you chose with Tab / Ctrl-j; otherwise it inserts a newline.
      -- auto_insert previews the chosen item in the text while moving.
      list = { selection = { preselect = false, auto_insert = true } },
      -- Show the documentation of the selected item next to the menu.
      documentation = { auto_show = true },
    },

    -- Show the function signature (parameter list) while typing arguments.
    signature = { enabled = true },

    sources = {
      default = { "lazydev", "lsp", "path", "snippets", "buffer" },
      providers = {
        -- Completion for Neovim's Lua API from lazydev (only in Lua files).
        -- score_offset ranks its items above the others.
        lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
      },
    },
  },
}
