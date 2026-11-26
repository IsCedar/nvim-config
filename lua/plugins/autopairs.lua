-- Auto-close pairs: typing ( [ { " ' ` inserts the closing character too,
-- typing the closing character next to it just moves past it, <BS> between
-- an empty pair deletes both, and <CR> between {} puts the cursor on an
-- indented line in between.
-- The plugin ships rules per language, e.g. it doesn't close a quote where
-- that character is not a string delimiter.

return {
  "windwp/nvim-autopairs",
  -- Only needed once you start typing.
  event = "InsertEnter",
  opts = {},
  keys = {
    {
      "<Leader>ua",
      function()
        local npairs = require("nvim-autopairs")
        if npairs.state.disabled then
          npairs.enable()
        else
          npairs.disable()
        end
        Snacks.notify.info("Autopairs " .. (npairs.state.disabled and "disabled" or "enabled"))
      end,
      desc = "Toggle autopairs",
    },
  },
}
