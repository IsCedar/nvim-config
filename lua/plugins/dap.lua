-- Debugging through the Debug Adapter Protocol (DAP): nvim-dap talks to a
-- debug adapter (a separate program per language), nvim-dap-ui shows
-- variables, call stack, breakpoints and output in side panels.
-- Language plugins can register their adapter and launch configurations
-- with nvim-dap themselves, so nothing language-specific is set up here.

return {
  {
    "mfussenegger/nvim-dap",
    -- Loaded by the keys below, or as soon as another plugin calls
    -- require("dap").
    lazy = true,
    dependencies = {
      {
        "rcarriga/nvim-dap-ui",
        -- Async library used by nvim-dap-ui.
        dependencies = { "nvim-neotest/nvim-nio" },
        opts = {},
        config = function(_, opts)
          local dap, dapui = require("dap"), require("dapui")
          dapui.setup(opts)
          -- dap.listeners.<before|after>.<event>[name] = function: run code
          -- on debug-session events. Open the panels when a session starts,
          -- close them when the program ends.
          dap.listeners.after.event_initialized["user_dapui"] = function() dapui.open() end
          dap.listeners.before.event_terminated["user_dapui"] = function() dapui.close() end
          dap.listeners.before.event_exited["user_dapui"] = function() dapui.close() end
        end,
      },
    },

    keys = {
      -- <Leader>d: debugger
      { "<Leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      {
        "<Leader>dC",
        function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end,
        desc = "Conditional breakpoint",
      },
      { "<Leader>dB", function() require("dap").clear_breakpoints() end, desc = "Clear breakpoints" },
      -- Starts a session (asking which configuration to run) or resumes one.
      { "<Leader>dc", function() require("dap").continue() end, desc = "Start / continue" },
      { "<Leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<Leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<Leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<Leader>ds", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<Leader>dp", function() require("dap").pause() end, desc = "Pause" },
      { "<Leader>dr", function() require("dap").restart() end, desc = "Restart" },
      { "<Leader>dq", function() require("dap").terminate() end, desc = "Terminate" },
      { "<Leader>du", function() require("dapui").toggle() end, desc = "Toggle debugger UI" },
      { "<Leader>dR", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
      -- Value of the expression under the cursor (or the selection).
      { "<Leader>dh", function() require("dap.ui.widgets").hover() end, mode = { "n", "x" }, desc = "Debugger hover" },

      -- Function keys, as in most IDEs. On a Mac keyboard these usually need
      -- the fn key held down.
      { "<F5>", function() require("dap").continue() end, desc = "Start / continue" },
      { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<F10>", function() require("dap").step_over() end, desc = "Step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Step into" },
      { "<S-F11>", function() require("dap").step_out() end, desc = "Step out" },
    },

    config = function()
      -- Icons in the sign column. sign_define(name, ...) changes how nvim-dap's
      -- signs (DapBreakpoint, ...) look; texthl picks the color.
      local signs = {
        DapBreakpoint = { text = "", texthl = "DiagnosticError" },
        DapBreakpointCondition = { text = "", texthl = "DiagnosticWarn" },
        DapBreakpointRejected = { text = "", texthl = "DiagnosticError" },
        DapLogPoint = { text = ".>", texthl = "DiagnosticInfo" },
        -- linehl also highlights the whole line where execution is paused.
        DapStopped = { text = "󰁕", texthl = "DiagnosticWarn", linehl = "Visual" },
      }
      for name, sign in pairs(signs) do
        vim.fn.sign_define(name, sign)
      end
    end,
  },
}
