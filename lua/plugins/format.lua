-- Formatting via conform.nvim. Python uses isort (black profile) then black;
-- everything else falls back to the attached language server.
-- Formatting is on demand only (<leader>F), never on save.
return {
  "stevearc/conform.nvim",
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>F",
      function() require("conform").format({ async = true }) end,
      mode = { "n", "v" },
      desc = "Format buffer / selection",
    },
  },
  opts = {
    formatters_by_ft = {
      python = { "isort", "black" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      zsh = { "shfmt" },
    },
    formatters = {
      isort = { prepend_args = { "--profile", "black" } },
      shfmt = { prepend_args = { "-ci", "-bn" } }, -- indent case items, binary ops at line start; indent follows 'shiftwidth'
    },
    default_format_opts = {
      lsp_format = "fallback", -- use the LSP only when no formatter is listed
    },
  },
}
