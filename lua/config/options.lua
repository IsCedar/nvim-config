-- Editor options. Only values that differ from Neovim's defaults are set here.
-- Check any option with `:help 'name'`, and where it was last set with
-- `:verbose set name?`.
--
-- vim.o   sets an option like `:set` does, with a plain Lua value.
-- vim.opt does the same but understands list/map options as Lua tables and
--         offers :append()/:remove().

-- Appearance -------------------------------------------------------------------

-- Absolute number on the cursor line, distances on the others, so jumps like
-- 5j / 12k can be read straight off the screen.
vim.o.number = true
vim.o.relativenumber = true

-- Highlight the line the cursor is on.
vim.o.cursorline = true

-- Always reserve the sign column (default "auto"). Otherwise the text shifts
-- sideways whenever a diagnostic or git sign appears or disappears.
vim.o.signcolumn = "yes"

-- One statusline at the bottom for all windows (default 2: one per window).
vim.o.laststatus = 3

-- Don't print "-- INSERT --" etc. on the command line; the statusline shows
-- the mode.
vim.o.showmode = false

-- Don't wrap long lines (default on). linebreak and breakindent only take
-- effect when wrap is turned back on: break at word boundaries and keep the
-- wrapped part indented like the line it belongs to.
vim.o.wrap = false
vim.o.linebreak = true
vim.o.breakindent = true

-- Rounded border for every floating window (LSP hover, diagnostics, ...).
-- Default "" means each plugin decides on its own.
vim.o.winborder = "rounded"

-- Show nothing instead of `~` on the empty lines after the end of a file.
vim.opt.fillchars = { eob = " " }

-- At most 10 rows in popup menus such as command-line completion (default 0 = as
-- many as fit on screen).
vim.o.pumheight = 10

-- Editing ----------------------------------------------------------------------

-- y / p use the system clipboard directly, shared with other applications.
-- Side effect: d, c and x also overwrite the clipboard, since they yank too.
vim.o.clipboard = "unnamedplus"

-- Indentation for files without their own rules: Tab inserts spaces, 2 wide.
-- shiftwidth = 0 means ">>", "<<" and auto-indent reuse tabstop's value.
-- Filetype plugins may set their own values per buffer, which take precedence.
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 0

-- ">" and "<" snap to a multiple of shiftwidth instead of adding a fixed amount.
vim.o.shiftround = true

-- In visual-block mode (<C-v>) the cursor can move past the end of short lines,
-- so a block can be a clean rectangle.
vim.o.virtualedit = "block"

-- Search -----------------------------------------------------------------------

-- Case-insensitive search, unless the pattern contains an uppercase letter:
-- /foo matches Foo and FOO, /Foo matches only Foo.
vim.o.ignorecase = true
vim.o.smartcase = true

-- Files ------------------------------------------------------------------------

-- Keep undo history on disk (in 'undodir'), so `u` still works after closing
-- and reopening a file.
vim.o.undofile = true

-- Quitting with unsaved changes asks "Save changes?" instead of failing with E37.
vim.o.confirm = true

-- Leave empty windows ("blank") and terminal windows out of saved sessions:
-- neither can be restored to anything useful.
vim.opt.sessionoptions:remove({ "blank", "terminal" })

-- Folding ----------------------------------------------------------------------
-- Where folds come from is set per buffer (see lua/plugins/treesitter.lua);
-- these only control how they behave.

-- Folds deeper than this level start closed. 99 = open everything when a file
-- opens; close folds yourself with zc / zM.
vim.o.foldlevel = 99

-- A closed fold shows its first line with normal highlighting, instead of the
-- default "+-- 12 lines: ..." summary.
vim.o.foldtext = ""

-- Windows ----------------------------------------------------------------------

-- :split opens below and :vsplit opens to the right (defaults: above / left).
vim.o.splitbelow = true
vim.o.splitright = true

-- Diff mode: keep the default entries and add the histogram algorithm, which
-- lines up moved and edited blocks more sensibly than the default "myers".
vim.opt.diffopt:append("algorithm:histogram")

-- Timing -----------------------------------------------------------------------

-- How long to wait for the next key of a multi-key mapping (default 1000 ms).
vim.o.timeoutlen = 500

-- Idle time before CursorHold fires and the swap file is written
-- (default 4000 ms). Many plugins react to CursorHold, so a shorter wait
-- makes them respond sooner.
vim.o.updatetime = 300
