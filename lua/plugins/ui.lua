-- Statusline at the bottom (lualine) and the list of open buffers at the
-- top (bufferline).

-- Name of the register being recorded into (`qa` -> "a"), shown while a
-- macro is being recorded. With 'showmode' off, Neovim no longer prints
-- "recording @a" itself.
local function recording()
  local reg = vim.fn.reg_recording()
  return reg ~= "" and ("recording @" .. reg) or ""
end

return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        -- Use the lualine theme matching the current colorscheme, if it has one.
        theme = "auto",
        -- One statusline for all windows, matching 'laststatus' = 3.
        globalstatus = true,
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      -- Six sections, left to right: a b c on the left, x y z on the right.
      sections = {
        lualine_a = { "mode" },
        -- Git branch, changed line counts, diagnostic counts.
        lualine_b = { "branch", "diff", "diagnostics" },
        -- path = 1: file path relative to the working directory.
        lualine_c = { { "filename", path = 1 } },
        -- Language servers attached to the current buffer.
        lualine_x = { recording, "lsp_status", "filetype" },
        -- Position in the file as a percentage, then line:column.
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    opts = {
      options = {
        -- Closing from the bar (the x, or a right click) goes through snacks
        -- so the window layout stays.
        close_command = function(bufnr) Snacks.bufdelete(bufnr) end,
        right_mouse_command = function(bufnr) Snacks.bufdelete(bufnr) end,
        -- Show error / warning counts from language servers on each tab.
        diagnostics = "nvim_lsp",
        -- Leave room above the file explorer instead of drawing tabs over it.
        offsets = { { filetype = "snacks_layout_box" } },
      },
    },
    keys = {
      -- The built-in ]b / [b follow buffer numbers; these follow the order
      -- on the bar, which changes when buffers are moved.
      { "]b", "<Cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
      { "[b", "<Cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
      { ">b", "<Cmd>BufferLineMoveNext<CR>", desc = "Move buffer right" },
      { "<b", "<Cmd>BufferLineMovePrev<CR>", desc = "Move buffer left" },
      -- Each tab shows a letter; press it to jump there.
      { "<Leader>bb", "<Cmd>BufferLinePick<CR>", desc = "Pick buffer" },
      -- Pinned buffers stay at the left and survive "close others".
      { "<Leader>bP", "<Cmd>BufferLineTogglePin<CR>", desc = "Toggle pin" },
      { "<Leader>bc", "<Cmd>BufferLineCloseOthers<CR>", desc = "Close other buffers" },
      { "<Leader>bl", "<Cmd>BufferLineCloseLeft<CR>", desc = "Close buffers to the left" },
      { "<Leader>br", "<Cmd>BufferLineCloseRight<CR>", desc = "Close buffers to the right" },
      { "<Leader>bC", function() Snacks.bufdelete.all() end, desc = "Close all buffers" },
    },
  },
}
