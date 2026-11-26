-- Rust: rust-analyzer integration, debugging, and Cargo.toml dependency info.

return {
  -- Entries for the shared lists in lsp.lua and treesitter.lua.
  {
    "mason-org/mason.nvim",
    -- Debug adapter. rustaceanvim finds it in mason's directory and sets up
    -- nvim-dap with it.
    opts = { ensure_installed = { "codelldb" } },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    -- rust-analyzer is started by rustaceanvim (below); enabling it here as
    -- well would attach two copies to each Rust file.
    opts = { automatic_enable = { exclude = { "rust_analyzer" } } },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "rust" } },
  },

  -- Starts rust-analyzer for Rust files and adds Rust-specific commands
  -- (:RustLsp runnables, expandMacro, explainError, ...). rust-analyzer
  -- itself is not installed here; it is found on PATH.
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    -- The plugin already loads its parts only when a Rust file opens;
    -- lazy-loading it again would only delay that.
    lazy = false,

    -- rustaceanvim reads vim.g.rustaceanvim when it loads, so the table has
    -- to exist before that: `init` runs at startup, before loading.
    init = function()
      vim.g.rustaceanvim = {
        server = {
          -- Called each time rust-analyzer attaches to a buffer, after the
          -- general LspAttach mappings from lua/config/lsp.lua.
          on_attach = function(_, bufnr)
            local function bmap(lhs, rhs, desc)
              vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
            end
            -- Hover that also lists actions (go to impl, run test, ...).
            bmap("K", function() vim.cmd.RustLsp({ "hover", "actions" }) end, "Hover actions")
            -- <LocalLeader> (comma) is meant for filetype-specific mappings.
            bmap("<LocalLeader>r", function() vim.cmd.RustLsp("runnables") end, "Runnables")
            bmap("<LocalLeader>t", function() vim.cmd.RustLsp("testables") end, "Testables")
            -- Pick a binary or test target and run it under the debugger.
            bmap("<LocalLeader>D", function() vim.cmd.RustLsp("debuggables") end, "Debuggables")
            bmap("<LocalLeader>e", function() vim.cmd.RustLsp({ "explainError", "current" }) end, "Explain error")
            bmap("<LocalLeader>d", function() vim.cmd.RustLsp({ "renderDiagnostic", "current" }) end, "Render diagnostic")
            bmap("<LocalLeader>m", function() vim.cmd.RustLsp("expandMacro") end, "Expand macro")
            bmap("<LocalLeader>c", function() vim.cmd.RustLsp("openCargo") end, "Open Cargo.toml")
          end,
        },
      }
    end,
  },

  -- Version info, updates and completion for dependencies in Cargo.toml.
  {
    "saecki/crates.nvim",
    -- Only needed once a file named Cargo.toml is opened.
    event = { "BufRead Cargo.toml" },
    opts = {
      -- Run as an in-process language server, so completion (blink.cmp),
      -- hover (K) and code actions (<Leader>la) work like any other server.
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },
}
