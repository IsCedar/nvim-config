-- Tree-sitter: parses each buffer into a syntax tree, which drives more
-- precise highlighting and folds.
--
-- Neovim itself runs the parsers and provides highlighting and folding
-- (vim.treesitter); it ships parsers for C, Lua, Markdown, Vimscript, Vimdoc
-- and tree-sitter queries. nvim-treesitter downloads and compiles parsers for
-- other languages, together with the query files that tell Neovim what to
-- highlight. Compiling needs the `tree-sitter` CLI and a C compiler.

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  -- The plugin doesn't support lazy-loading.
  lazy = false,
  -- After the plugin is installed or updated, update all installed parsers
  -- too: each plugin version expects specific parser versions.
  build = ":TSUpdate",

  -- Language files in lua/plugins/ append their parsers to this list
  -- (see the note on opts_extend in lua/plugins/lsp.lua).
  opts_extend = { "ensure_installed" },
  opts = {
    -- Parsers to install on top of the ones Neovim ships. General-purpose
    -- formats go here. This key is ours: nvim-treesitter doesn't read it.
    ensure_installed = { "toml" },
  },

  config = function(_, opts)
    -- Runs in the background, and does nothing for parsers already installed.
    -- Parsers and queries go to stdpath("data")/site.
    require("nvim-treesitter").install(opts.ensure_installed)

    -- Features are not switched on automatically; do it for every buffer
    -- whose filetype has a parser.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
      desc = "Enable tree-sitter highlighting and folds",
      callback = function(args)
        -- vim.treesitter.start() raises an error when there is no parser for
        -- this filetype. pcall(f, ...) calls f and catches errors, returning
        -- false instead, so such buffers simply keep their regular syntax.
        if not pcall(vim.treesitter.start, args.buf) then
          return
        end
        -- Folds follow the syntax tree (functions, blocks, ...).
        -- vim.wo[0][0] sets a window option for the current window and only
        -- for this buffer, so other buffers shown there keep their own.
        vim.wo[0][0].foldmethod = "expr"
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      end,
    })
  end,
}
