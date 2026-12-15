-- Shows the available continuations after pressing <leader> (or any prefix)
-- and pausing. All keymaps already carry `desc`, so this is mostly free.
-- Other spec files can add groups with an opts function that extends spec.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    delay = 400,
    -- Alphabetical (a A b B ...), groups mixed in; symbols and special keys
    -- (<CR>, <Tab>, ...) after the letters. The default puts groups last.
    sort = { "alphanum", "mod" },
    spec = {
      { "<leader>c",  group = "copy / csv" },
      { "<leader>D",  group = "database" },
      { "<leader>g",  group = "git" },
      { "<leader>gz", group = "stash" },
      { "<leader>o",  group = "overseer tasks" },
      { "<leader>s",  group = "search & replace" },
      { "<leader>x",  group = "trouble" },
      { "<leader>d",  group = "debug" },
      { "<leader>f",  group = "find" },
      { "<leader>h",  group = "git hunk" },
      { "<leader>m",  group = "molten (jupyter)" },
      { "<leader>n",  group = "file tree" },
      { "<leader>t",  group = "test / toggle / terminal" },
      { "<leader>T",  group = "tabs" },
      { "<leader>v",  group = "venv" },
    },
  },
  keys = {
    { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer-local keymaps" },
  },
}
