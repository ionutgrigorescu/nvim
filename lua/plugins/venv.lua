-- Pick the Python interpreter per project; restarts pyright (and tells
-- nvim-dap-python) with the chosen venv. Searches the cwd, ~/.virtualenvs,
-- poetry / pipenv / conda locations by default. Needs `fd` on PATH.
return {
  "linux-cultist/venv-selector.nvim",
  dependencies = {
    "neovim/nvim-lspconfig",
    "nvim-telescope/telescope.nvim",
    "mfussenegger/nvim-dap-python",
  },
  ft = "python",
  cmd = { "VenvSelect", "VenvSelectCached" },
  keys = {
    { "<leader>vs", "<cmd>VenvSelect<cr>", desc = "Select Python venv" },
  },
  opts = {
    options = {
      notify_user_on_venv_activation = true,
    },
  },
}
