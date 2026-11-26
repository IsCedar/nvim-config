-- Git: change markers and hunk actions in the buffer (gitsigns), plus
-- lazygit and git pickers from snacks.nvim.

return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      -- Runs for every buffer inside a git repository, so these mappings
      -- only exist where they can do something.
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function bmap(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        -- A "hunk" is one contiguous block of changed lines.
        bmap("n", "]g", function() gs.nav_hunk("next") end, "Next git hunk")
        bmap("n", "[g", function() gs.nav_hunk("prev") end, "Previous git hunk")
        bmap("n", "]G", function() gs.nav_hunk("last") end, "Last git hunk")
        bmap("n", "[G", function() gs.nav_hunk("first") end, "First git hunk")

        bmap("n", "<Leader>gp", gs.preview_hunk_inline, "Preview hunk")
        bmap("n", "<Leader>gl", gs.blame_line, "Blame line")
        bmap("n", "<Leader>gL", function() gs.blame_line({ full = true }) end, "Blame line (full commit)")
        bmap("n", "<Leader>gd", gs.diffthis, "Diff against index")

        -- Stage = add to the next commit (like `git add` for just this hunk).
        -- Staging an already staged hunk unstages it.
        bmap("n", "<Leader>gs", gs.stage_hunk, "Stage / unstage hunk")
        bmap("n", "<Leader>gr", gs.reset_hunk, "Reset hunk")
        bmap("n", "<Leader>gS", gs.stage_buffer, "Stage buffer")
        bmap("n", "<Leader>gR", gs.reset_buffer, "Reset buffer")
        -- In visual mode, act on the selected lines only. line(".") is the
        -- cursor line, line("v") the other end of the selection.
        bmap("x", "<Leader>gs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage lines")
        bmap("x", "<Leader>gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset lines")

        -- Text object: `dig` deletes the hunk, `vig` selects it, ...
        bmap({ "o", "x" }, "ig", gs.select_hunk, "Inside git hunk")
      end,
    },
  },

  -- A second spec for snacks.nvim. lazy.nvim merges all specs of the same
  -- plugin, and `keys` lists are combined, so git keys can live here while
  -- the rest of snacks is configured in lua/plugins/snacks.lua.
  {
    "folke/snacks.nvim",
    keys = {
      -- lazygit in a floating window; `e` on a file inside it opens the file
      -- in this Neovim.
      { "<Leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<Leader>gb", function() Snacks.picker.git_branches() end, desc = "Git branches" },
      { "<Leader>gc", function() Snacks.picker.git_log() end, desc = "Git commits (repository)" },
      { "<Leader>gC", function() Snacks.picker.git_log_file() end, desc = "Git commits (current file)" },
      { "<Leader>gt", function() Snacks.picker.git_status() end, desc = "Git status" },
      { "<Leader>gT", function() Snacks.picker.git_stash() end, desc = "Git stash" },
      -- Opens the current file (or selected lines) on the remote's website.
      { "<Leader>go", function() Snacks.gitbrowse() end, mode = { "n", "x" }, desc = "Open in browser" },
    },
  },
}
