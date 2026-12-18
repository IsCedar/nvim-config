-- Go: gopls, debugging through delve, and organize imports on save.
-- gopls and delve are installed by mason with `go install`, so the Go
-- toolchain must be on PATH.

-- One group for every Go buffer; each attach first clears that buffer's
-- autocmd so a restarted gopls doesn't register a second copy.
local imports_group = vim.api.nvim_create_augroup("user_go_imports", { clear = true })

-- Runs gopls' "organize imports" synchronously. The async
-- vim.lsp.buf.code_action() could apply its edit after the file is written.
local function organize_imports(client, bufnr)
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    -- gopls organizes the whole file whatever the range.
    range = { start = { line = 0, character = 0 }, ["end"] = { line = 0, character = 0 } },
    context = { only = { "source.organizeImports" }, diagnostics = {} },
  }
  local res = client:request_sync("textDocument/codeAction", params, 1000, bufnr)
  for _, action in ipairs(res and res.result or {}) do
    -- Neovim advertises codeAction resolve support, so gopls may leave the
    -- edit out and expect the client to ask for it.
    if not action.edit and client:supports_method("codeAction/resolve", bufnr) then
      local resolved = client:request_sync("codeAction/resolve", action, 1000, bufnr)
      action = resolved and resolved.result or action
    end
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

return {
  { "mason-org/mason.nvim", opts = { ensure_installed = { "delve" } } },

  {
    "mason-org/mason-lspconfig.nvim",
    opts = {
      ensure_installed = { "gopls" },
      servers = {
        gopls = {
          settings = {
            gopls = {
              staticcheck = true,
              -- Inlay hints are off in gopls until listed here; <Leader>uh
              -- only toggles whether Neovim shows them.
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
            },
          },
          on_attach = function(client, bufnr)
            vim.api.nvim_clear_autocmds({ group = imports_group, buffer = bufnr })
            vim.api.nvim_create_autocmd("BufWritePre", {
              group = imports_group,
              buffer = bufnr,
              desc = "Organize Go imports on save",
              callback = function()
                -- Same switch as format on save (<Leader>uf).
                if vim.g.autoformat ~= false then
                  organize_imports(client, bufnr)
                end
              end,
            })
          end,
        },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "go", "gomod", "gosum", "gowork" } },
  },

  -- Registers delve with nvim-dap, plus launch configurations for the
  -- current file, package and test. Unlike rustaceanvim for Rust, gopls
  -- does nothing for debugging.
  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = {},
    keys = {
      { "<LocalLeader>D", function() require("dap-go").debug_test() end, ft = "go", desc = "Debug nearest test" },
      { "<LocalLeader>L", function() require("dap-go").debug_last_test() end, ft = "go", desc = "Debug last test" },
    },
  },
}
