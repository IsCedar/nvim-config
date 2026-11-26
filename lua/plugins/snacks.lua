-- snacks.nvim: many small modules in one plugin.
-- A module is enabled by giving it a table in `opts`, even an empty one;
-- modules left out stay off. `:checkhealth snacks` lists what's active.

return {
  "folke/snacks.nvim",
  -- Some modules hook into startup (the dashboard draws the first screen,
  -- the explorer takes over directory buffers), so load immediately and
  -- early (default priority is 50).
  lazy = false,
  priority = 1000,

  opts = {
    -- Start screen when Neovim opens without a file.
    dashboard = {},
    -- Fuzzy finder for files, text, buffers, help, ...
    -- It also replaces vim.ui.select, so any "pick one of these" prompt
    -- from Neovim or another plugin opens in the same picker.
    picker = {},
    -- File tree in a side window. Also opens instead of a directory buffer,
    -- e.g. `nvim .` or `:e some/dir/`.
    explorer = {},
    -- vim.notify messages appear as floating windows (top right) and are
    -- kept in a history.
    notifier = {},
    -- vim.ui.input prompts appear as a small floating window.
    input = {},
    -- Indent guides, with the block around the cursor highlighted.
    indent = {},
    -- Highlight other uses of the symbol under the cursor, using the
    -- language server's answer (so it's active only where one is attached).
    words = {},
    -- Draws the columns left of the text (see the option set in `config`).
    statuscolumn = {},
    -- Files over 1.5 MB, or with very long lines, get the filetype "bigfile"
    -- instead of their real one. Everything started per filetype (language
    -- servers, tree-sitter, ...) then stays off, and only plain syntax
    -- highlighting is used, so the file opens without freezing.
    bigfile = {},
  },

  -- Key mappings, in lazy.nvim's format: { lhs, rhs, mode = ..., desc = ... }
  -- (mode defaults to normal). The rhs functions look up the global `Snacks`
  -- only when the key is pressed, by which time setup() has created it.
  keys = {
    -- Find -----------------------------------------------------------------
    { "<Leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
    {
      "<Leader>fF",
      function() Snacks.picker.files({ hidden = true, ignored = true }) end,
      desc = "Find all files (incl. hidden and ignored)",
    },
    { "<Leader>fw", function() Snacks.picker.grep() end, desc = "Find words" },
    {
      "<Leader>fW",
      function() Snacks.picker.grep({ hidden = true, ignored = true }) end,
      desc = "Find words in all files",
    },
    -- In visual mode this searches for the selected text instead.
    { "<Leader>fc", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Find word under cursor" },
    { "<Leader>fb", function() Snacks.picker.buffers() end, desc = "Find buffers" },
    { "<Leader>fo", function() Snacks.picker.recent() end, desc = "Find recent files" },
    { "<Leader>fl", function() Snacks.picker.lines() end, desc = "Find lines in buffer" },
    { "<Leader>fh", function() Snacks.picker.help() end, desc = "Find help" },
    { "<Leader>fk", function() Snacks.picker.keymaps() end, desc = "Find keymaps" },
    { "<Leader>fC", function() Snacks.picker.commands() end, desc = "Find commands" },
    { "<Leader>fn", function() Snacks.picker.notifications() end, desc = "Find notifications" },
    { "<Leader>fu", function() Snacks.picker.undo() end, desc = "Find undo history" },
    {
      "<Leader>fa",
      function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end,
      desc = "Find config files",
    },
    { "<Leader>f<CR>", function() Snacks.picker.resume() end, desc = "Resume last search" },

    -- Explorer -------------------------------------------------------------
    -- Opening a picker whose source is already open closes it instead,
    -- so the same key toggles the tree.
    { "<Leader>e", function() Snacks.explorer() end, desc = "Toggle explorer" },

    -- Buffers and files ----------------------------------------------------
    -- Unlike :bdelete, this keeps the window open and shows another buffer
    -- in it, so the split layout survives.
    { "<Leader>c", function() Snacks.bufdelete() end, desc = "Close buffer" },
    { "<Leader>C", function() Snacks.bufdelete({ force = true }) end, desc = "Force close buffer" },
    -- Renames the file on disk and the buffer, then tells language servers
    -- about it so they can update imports.
    { "<Leader>R", function() Snacks.rename.rename_file() end, desc = "Rename file" },

    -- Terminal -------------------------------------------------------------
    -- Snacks.terminal() toggles: hidden terminals keep running and come
    -- back as they were. A count picks a different terminal (2<C-'>).
    -- Inside: <Esc><Esc> leaves terminal mode, then `q` hides the window.
    { "<C-'>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
    -- Same as <C-'>, for terminals that don't send Ctrl+' to Neovim.
    { "<F7>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
    { "<Leader>th", function() Snacks.terminal() end, desc = "Terminal (below)" },
    -- Snacks tells terminals apart by command, cwd, env and count, not by
    -- window position. A marker variable in `env` makes the floating and the
    -- right-hand terminal separate from the one at the bottom.
    {
      "<Leader>tf",
      function() Snacks.terminal(nil, { env = { SNACKS_TERMINAL = "float" }, win = { position = "float" } }) end,
      desc = "Terminal (float)",
    },
    {
      "<Leader>tv",
      function() Snacks.terminal(nil, { env = { SNACKS_TERMINAL = "right" }, win = { position = "right" } }) end,
      desc = "Terminal (right)",
    },

    -- References (words) ---------------------------------------------------
    -- v:count1 is the count typed before the key (1 if none), so 3]r jumps
    -- three references ahead.
    { "]r", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference" },
    { "[r", function() Snacks.words.jump(-vim.v.count1) end, desc = "Previous reference" },

    -- Misc -----------------------------------------------------------------
    { "<Leader>h", function() Snacks.dashboard() end, desc = "Home screen" },
    { "<Leader>uD", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },
  },

  -- With `config` defined, lazy passes `opts` here instead of calling
  -- setup() itself; the toggles below need snacks to be set up first.
  config = function(_, opts)
    require("snacks").setup(opts)

    -- 'statuscolumn' replaces Neovim's own layout of the sign, number and
    -- fold columns. Snacks puts marks and diagnostics left of the line
    -- number, git signs and closed-fold icons right of it, so a line can
    -- show a diagnostic and a git change at the same time.
    -- `%!expr` means: evaluate expr for each line and display the result.
    local statuscolumn = [[%!v:lua.require'snacks.statuscolumn'.get()]]
    vim.o.statuscolumn = statuscolumn

    -- A window can still end up with an empty 'statuscolumn' (for example
    -- one that a plugin window opens a file into). Whenever a regular file
    -- is shown in a regular window without it, set it for that window.
    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = vim.api.nvim_create_augroup("user_statuscolumn", { clear = true }),
      desc = "Keep the snacks statuscolumn in file windows",
      callback = function(args)
        local win = vim.api.nvim_get_current_win()
        local is_file = vim.bo[args.buf].buftype == ""
        -- relative ~= "" means a floating window (pickers, popups).
        local is_float = vim.api.nvim_win_get_config(win).relative ~= ""
        -- w:snacks_layout marks windows that belong to a picker layout.
        local is_picker = vim.w[win].snacks_layout
        if is_file and not is_float and not is_picker and vim.wo[win].statuscolumn == "" then
          vim.wo[win].statuscolumn = statuscolumn
        end
      end,
    })

    -- Toggles: each flips a setting and shows a notification with the new
    -- state. :map() creates the key mapping.
    Snacks.toggle.option("wrap", { name = "Wrap" }):map("<Leader>uw")
    Snacks.toggle.option("spell", { name = "Spell check" }):map("<Leader>us")
    Snacks.toggle.line_number():map("<Leader>un")
    Snacks.toggle.indent():map("<Leader>u|")
    Snacks.toggle.diagnostics():map("<Leader>ud")
    -- Inline type and parameter-name hints from the language server.
    Snacks.toggle.inlay_hints():map("<Leader>uh")
    -- A custom toggle: get() reports the current state, set() applies a new
    -- one. vim.g.autoformat is read by the format-on-save autocmd in
    -- lua/config/lsp.lua.
    Snacks.toggle
      .new({
        id = "autoformat",
        name = "Format on save",
        get = function() return vim.g.autoformat ~= false end,
        set = function(state) vim.g.autoformat = state end,
      })
      :map("<Leader>uf")
  end,
}
