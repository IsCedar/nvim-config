-- Language server behaviour that uses only Neovim's built-in LSP client:
-- how diagnostics look, key mappings for buffers with a server attached, and
-- format on save. Which servers run, and how they're installed, is set up in
-- lua/plugins/lsp.lua and the language files next to it.
--
-- Neovim already maps these whenever a server attaches (`:help lsp-defaults`):
--   K       hover documentation        grn  rename
--   gra     code action                grr  references
--   gri     implementation             grt  type definition
--   gO      document symbols           <C-s> (insert mode) signature help
--   [d ]d   previous / next diagnostic <C-w>d diagnostic under cursor

local map = vim.keymap.set

-- Diagnostics ------------------------------------------------------------------

local severity = vim.diagnostic.severity

vim.diagnostic.config({
  -- Show the message at the end of the line (off by default).
  virtual_text = true,
  -- When several diagnostics share a line, show errors before warnings.
  severity_sort = true,
  -- Icons in the sign column instead of the default letters E / W / I / H.
  signs = {
    text = {
      [severity.ERROR] = "󰅚",
      [severity.WARN] = "󰀪",
      [severity.INFO] = "󰋽",
      [severity.HINT] = "󰌶",
    },
  },
  -- In the floating window, name the source (e.g. which server) only when
  -- diagnostics from more than one source are shown.
  float = { source = "if_many" },
  -- After jumping to a diagnostic (]d, ]e, ...), show its full message.
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
    end,
  },
})

-- Global mappings: diagnostics can also come from sources other than a server.
map("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<Leader>ld", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<Leader>lD", function() Snacks.picker.diagnostics() end, { desc = "Search diagnostics" })
-- Like ]d / [d, but only errors (e) or only warnings (w).
map("n", "]e", function() vim.diagnostic.jump({ count = 1, severity = severity.ERROR }) end, { desc = "Next error" })
map("n", "[e", function() vim.diagnostic.jump({ count = -1, severity = severity.ERROR }) end, { desc = "Previous error" })
map("n", "]w", function() vim.diagnostic.jump({ count = 1, severity = severity.WARN }) end, { desc = "Next warning" })
map("n", "[w", function() vim.diagnostic.jump({ count = -1, severity = severity.WARN }) end, { desc = "Previous warning" })

-- Mappings for buffers with a server -------------------------------------------

-- LspAttach fires each time a server attaches to a buffer. The mappings are
-- buffer-local, so they only exist where a server can answer them.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  desc = "LSP key mappings",
  callback = function(args)
    local function bmap(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, { buffer = args.buf, desc = desc })
    end

    -- Go to ...
    bmap("n", "gd", vim.lsp.buf.definition, "Go to definition")
    bmap("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    bmap("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")
    bmap("n", "gI", vim.lsp.buf.implementation, "Go to implementation")

    -- <Leader>l: language tools
    bmap({ "n", "x" }, "<Leader>la", vim.lsp.buf.code_action, "Code action")
    -- Source actions apply to the whole file (e.g. organize imports).
    bmap("n", "<Leader>lA", function()
      vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
    end, "Source action")
    bmap("n", "<Leader>lr", vim.lsp.buf.rename, "Rename symbol")
    bmap("n", "<Leader>lR", vim.lsp.buf.references, "References")
    bmap("n", "<Leader>lf", function() vim.lsp.buf.format() end, "Format buffer")
    bmap("n", "<Leader>lh", vim.lsp.buf.signature_help, "Signature help")
    bmap("n", "<Leader>ls", function() Snacks.picker.lsp_symbols() end, "Search symbols")
    bmap("n", "<Leader>lG", function() Snacks.picker.lsp_workspace_symbols() end, "Search workspace symbols")
    bmap("n", "<Leader>li", "<Cmd>checkhealth vim.lsp<CR>", "LSP info")
  end,
})

-- Format on save -----------------------------------------------------------------

-- Before writing, format with every attached server that can format.
-- <Leader>uf flips vim.g.autoformat; nil (never set) counts as on.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("user_lsp_format", { clear = true }),
  desc = "Format on save",
  callback = function(args)
    if vim.g.autoformat == false then
      return
    end
    local formatters = vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" })
    if #formatters > 0 then
      -- Synchronous: the file is written only after the edits are applied.
      vim.lsp.buf.format({ bufnr = args.buf })
    end
  end,
})
