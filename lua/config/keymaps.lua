-- Basic key mappings that don't depend on any plugin.
-- Plugin-specific mappings live in that plugin's file under lua/plugins/.
--
-- vim.keymap.set(modes, lhs, rhs, opts)
--   modes: "n" normal, "x" visual, "i" insert, "t" terminal, or a list of them
--   lhs:   the keys you press
--   rhs:   the keys to run instead, or a Lua function
--   opts:  desc is the text shown by which-key and :map; mappings are
--          non-recursive by default (rhs is not itself remapped).
--
-- <Cmd>...<CR> runs an Ex command without entering command-line mode, so it
-- doesn't flash on the command line and works the same from any mode.
--
-- Run `:verbose map <lhs>` to see what a key does and where it was defined.

local map = vim.keymap.set

-- Leader -----------------------------------------------------------------------

-- Space on its own does nothing. Without this, pressing Space and then pausing
-- longer than 'timeoutlen' falls back to Space's default action (move right).
map({ "n", "x" }, "<Space>", "<Nop>")

-- Files and windows ------------------------------------------------------------

map("n", "<Leader>w", "<Cmd>write<CR>", { desc = "Save" })
-- 'confirm' is on, so both of these ask before discarding unsaved changes.
map("n", "<Leader>q", "<Cmd>quit<CR>", { desc = "Quit window" })
map("n", "<Leader>Q", "<Cmd>quitall<CR>", { desc = "Quit Neovim" })
map("n", "<Leader>n", "<Cmd>enew<CR>", { desc = "New file" })

-- Splits. This replaces the default meaning of `|` (jump to column [count]);
-- `\` has no default meaning.
map("n", "|", "<Cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "\\", "<Cmd>split<CR>", { desc = "Horizontal split" })

-- Move between windows with Ctrl + h/j/k/l instead of Ctrl-w then h/j/k/l.
-- <C-l> normally clears search highlighting and redraws the screen; the <Esc>
-- mapping below takes over the highlight part.
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Editing ----------------------------------------------------------------------

-- Clear search highlighting, then do what <Esc> normally does.
map("n", "<Esc>", "<Cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlight" })

-- Indent the selection and keep it selected, so Tab can be pressed repeatedly.
-- `gv` reselects the previous visual selection.
map("x", "<Tab>", ">gv", { desc = "Indent selection" })
map("x", "<S-Tab>", "<gv", { desc = "Unindent selection" })

-- Toggle comments. gcc / gc are themselves mappings (built into Neovim), so
-- remap = true is needed for the rhs to be expanded again.
map("n", "<Leader>/", "gcc", { remap = true, desc = "Toggle comment line" })
map("x", "<Leader>/", "gc", { remap = true, desc = "Toggle comment" })

-- Plugin manager ---------------------------------------------------------------

map("n", "<Leader>ps", "<Cmd>Lazy<CR>", { desc = "Plugins status" })
map("n", "<Leader>pu", "<Cmd>Lazy check<CR>", { desc = "Plugins check updates" })
map("n", "<Leader>pU", "<Cmd>Lazy update<CR>", { desc = "Plugins update" })
map("n", "<Leader>pS", "<Cmd>Lazy sync<CR>", { desc = "Plugins sync (install, clean, update)" })
