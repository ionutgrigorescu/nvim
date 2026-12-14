return {
  "nvim-telescope/telescope.nvim",
  branch = "master",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    -- Native fzf sorter: faster + fzf syntax ('exact, ^prefix, suffix$, !not)
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    -- Route vim.ui.select (LSP code actions, etc.) through Telescope
    "nvim-telescope/telescope-ui-select.nvim",
  },
  -- A function so the themes module loads with the plugin. Other spec files
  -- can extend defaults.file_ignore_patterns with an opts function.
  opts = function()
    return {
      defaults = {
        file_ignore_patterns = { "%.pyc", "%.pyo", "__pycache__/", "node_modules/" },
      },
      extensions = {
        ["ui-select"] = { require("telescope.themes").get_dropdown({}) },
      },
    }
  end,
  config = function(_, opts)
    local telescope = require("telescope")
    telescope.setup(opts)
    telescope.load_extension("fzf")
    telescope.load_extension("ui-select")
  end,
}
