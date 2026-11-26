-- Autocommands: functions Neovim runs automatically when an event happens.
--
-- vim.api.nvim_create_autocmd(event, opts)
--   event:    name(s) from `:help autocmd-events`
--   opts.callback receives `args`: args.buf is the buffer the event fired for,
--             args.match is what the pattern matched (a file name or filetype).
--
-- Every autocmd here belongs to a named group created with clear = true.
-- Sourcing this file again first empties the group instead of registering a
-- second copy of each autocmd. `:autocmd user_` lists all of them.

local function augroup(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

local autocmd = vim.api.nvim_create_autocmd

-- Briefly highlight the text that was just yanked.
autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Reopen a file at the line where you left it.
-- The position comes from the `"` mark, which Neovim stores in the shada file
-- when a buffer is closed. Waiting for the first BufWinEnter makes sure the
-- buffer is shown in a window and its filetype is already known.
autocmd("BufReadPost", {
  group = augroup("restore_cursor"),
  desc = "Restore last cursor position",
  callback = function(args)
    autocmd("BufWinEnter", {
      buffer = args.buf,
      once = true,
      callback = function()
        -- Commit and rebase messages are new text every time; start at the top.
        if vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[args.buf].filetype) then
          return
        end
        local line = vim.api.nvim_buf_get_mark(args.buf, '"')[1]
        if line > 1 and line <= vim.api.nvim_buf_line_count(args.buf) then
          -- g`" jumps to the mark without adding to the jumplist;
          -- zv opens any folds so the cursor line is visible.
          vim.cmd('normal! g`"zv')
        end
      end,
    })
  end,
})

-- Reload files changed by other programs (git checkout, a formatter, ...).
-- 'autoread' (on by default) reloads silently, but only when Neovim checks;
-- :checktime triggers that check.
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  desc = "Reload files changed outside Neovim",
  callback = function()
    -- "nofile" buffers have no file on disk to compare against.
    if vim.bo.buftype ~= "nofile" then
      vim.cmd.checktime()
    end
  end,
})

-- Saving to a path whose directories don't exist yet creates them first.
autocmd("BufWritePre", {
  group = augroup("create_dir"),
  desc = "Create missing parent directories on save",
  callback = function(args)
    -- Skip URL-like names (scheme://...) that some plugins use for buffers.
    if args.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    -- :p = full path, :h = drop the file name; "p" = create intermediate dirs.
    vim.fn.mkdir(vim.fn.fnamemodify(args.match, ":p:h"), "p")
  end,
})

-- Close helper windows with `q` instead of :close.
autocmd("FileType", {
  group = augroup("close_with_q"),
  desc = "Close helper windows with q",
  pattern = { "help", "qf", "checkhealth" },
  callback = function(args)
    -- buffer = args.buf: the mapping only exists in that buffer.
    -- nowait: don't wait for possible longer mappings starting with q.
    vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = args.buf, nowait = true, desc = "Close window" })
  end,
})
