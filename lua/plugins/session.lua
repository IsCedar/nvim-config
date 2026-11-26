-- Sessions: on quit, save the open buffers, window layout and working
-- directory, one session per directory, so they can be restored later.
-- What goes into a session is controlled by 'sessionoptions'.

return {
  "folke/persistence.nvim",
  -- Start recording only once a file has been opened, so quitting from the
  -- dashboard doesn't overwrite the saved session with an empty one.
  event = "BufReadPre",
  opts = {},
  keys = {
    -- <Leader>S: sessions
    { "<Leader>S.", function() require("persistence").load() end, desc = "Restore session (this directory)" },
    { "<Leader>Sl", function() require("persistence").load({ last = true }) end, desc = "Restore last session" },
    { "<Leader>Sf", function() require("persistence").select() end, desc = "Find session" },
    -- Don't save on quit this time (e.g. after opening something unrelated).
    { "<Leader>Sd", function() require("persistence").stop() end, desc = "Don't save this session" },
  },
}
