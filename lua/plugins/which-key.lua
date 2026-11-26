-- Pops up the possible continuations after a prefix key (like <Leader>),
-- using each mapping's `desc`.

return {
  "folke/which-key.nvim",
  -- "VeryLazy" is lazy.nvim's own event, fired after startup has finished,
  -- so the popup never delays the first screen.
  event = "VeryLazy",

  opts = {
    -- Names for prefixes that have no mapping of their own. Without these,
    -- the popup shows a group only as "+N keymaps".
    spec = {
      { "<Leader>b", group = "Buffers" },
      { "<Leader>d", group = "Debugger" },
      { "<Leader>S", group = "Session" },
      { "<Leader>f", group = "Find" },
      { "<Leader>g", group = "Git" },
      { "<Leader>l", group = "Language tools" },
      { "<Leader>p", group = "Plugins" },
      { "<Leader>t", group = "Terminal" },
      { "<Leader>u", group = "UI toggles" },
    },
  },

  keys = {
    -- Show only the mappings defined for the current buffer (LSP, git,
    -- filetype-specific ones) instead of everything.
    { "<Leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer keymaps" },
  },
}
