-- Kanagawa colorscheme, following the macOS light/dark appearance:
--   macOS Dark  -> 'background' = "dark"  -> kanagawa-wave
--   macOS Light -> 'background' = "light" -> kanagawa-lotus

-- Ask macOS which appearance is active.
-- `defaults read -g AppleInterfaceStyle` prints "Dark" in dark mode and fails
-- (exit code 1, key not found) in light mode.
local cmd = { "defaults", "read", "-g", "AppleInterfaceStyle" }

-- Turn a vim.system() result ({ code, stdout, stderr }) into "dark"/"light".
-- `A and B or C` is Lua's ternary: B if A is truthy, otherwise C.
local function bg_from(result)
  return (result.code == 0 and result.stdout:match("Dark")) and "dark" or "light"
end

-- Only touch the option when it actually changes: setting 'background'
-- makes Neovim reload the active colorscheme, which is wasted work otherwise.
local function apply(bg)
  if vim.o.background ~= bg then
    vim.o.background = bg
  end
end

return {
  "rebelot/kanagawa.nvim",
  -- Load at startup (not lazily) and before every other plugin (default
  -- priority is 50), so the first screen is already drawn with the right colors.
  lazy = false,
  priority = 1000,

  -- `init` runs at startup, before the plugin itself is loaded.
  init = function()
    -- has() returns 1 or 0, and 0 is truthy in Lua, so compare explicitly.
    if vim.fn.has("mac") == 0 then
      return -- not macOS: keep Neovim's own detection
    end

    -- Check once, synchronously (:wait() blocks for a few ms):
    -- - running before the colorscheme loads avoids a dark->light flash;
    -- - since we set 'background' ourselves, Neovim's terminal detection
    --   (it asks the terminal for its background color) won't override it.
    apply(bg_from(vim.system(cmd, { text = true }):wait()))

    -- When you switch the system appearance and come back to Neovim,
    -- check again. Asynchronous, so it never blocks typing.
    -- FocusGained only fires if the terminal (and any multiplexer in between)
    -- reports focus changes to Neovim.
    vim.api.nvim_create_autocmd("FocusGained", {
      -- clear = true: lazy re-runs this file when it changes
      -- (change_detection), so clear the group to avoid duplicate autocmds.
      group = vim.api.nvim_create_augroup("user_follow_system_appearance", { clear = true }),
      desc = "Follow macOS light/dark appearance",
      callback = function()
        vim.system(cmd, { text = true }, function(result)
          -- Callbacks from vim.system run outside the main loop;
          -- vim.schedule moves the option change back onto it.
          vim.schedule(function()
            apply(bg_from(result))
          end)
        end)
      end,
    })
  end,

  -- Because `config` is defined below, lazy does not call setup() itself;
  -- it hands `opts` to config() as the second argument instead.
  opts = {
    -- Which Kanagawa variant to use for each value of 'background'.
    -- (These are kanagawa's defaults, written out so the mapping is visible.)
    background = { dark = "wave", light = "lotus" },
  },

  -- `config` runs after the plugin loads. setup() only stores the options;
  -- :colorscheme is what actually activates it, hence a custom config.
  -- The first argument (the plugin object) is unused, so it's named `_`.
  config = function(_, opts)
    require("kanagawa").setup(opts)
    vim.cmd.colorscheme("kanagawa")
  end,
}
