-- File type and UI icons. They are Nerd Font glyphs, so the terminal must
-- be able to draw them (a Nerd Font, or a terminal with the symbols built in).

return {
  "nvim-mini/mini.icons",
  -- Not loaded at startup. lazy.nvim loads it the first time any plugin
  -- calls require("mini.icons").
  lazy = true,
  opts = {},

  init = function()
    -- Many plugins ask for nvim-web-devicons instead. package.preload[name]
    -- is Lua's hook for "how to load module `name`": when one of them
    -- requires it, mini.icons installs a compatible stand-in and returns
    -- that, so only one icon plugin is needed.
    package.preload["nvim-web-devicons"] = function()
      require("mini.icons").mock_nvim_web_devicons()
      return package.loaded["nvim-web-devicons"]
    end
  end,
}
