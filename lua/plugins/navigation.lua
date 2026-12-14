-- Moving around: flash (jump to any on-screen match), oil (edit directories
-- as buffers), trouble (diagnostics / refs / quickfix panel), grug-far
-- (project-wide find & replace with preview).
return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = { char = { jump_labels = true } }, -- labels for f/t/F/T too
    },
    keys = {
      { "s",     mode = { "n", "x", "o" }, function() require("flash").jump() end,       desc = "Flash jump" },
      { "S",     mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash select treesitter node" },
      { "r",     mode = "o",               function() require("flash").remote() end,     desc = "Remote flash (operate elsewhere)" },
      { "R",     mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter search" },
      { "<c-s>", mode = { "c" },           function() require("flash").toggle() end,     desc = "Toggle flash in / search" },
    },
  },

  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false, -- so `nvim some/dir` and `-` work immediately
    keys = {
      { "-",         "<cmd>Oil<CR>",                                   desc = "Open parent directory (oil)" },
      { "<leader>-", function() require("oil").toggle_float() end,    desc = "Open parent directory (oil, float)" },
    },
    opts = {
      default_file_explorer = false, -- nvim-tree keeps `nvim .`; oil is for editing dirs
      -- scp:// buffers are netrw's (used for remote editing, see README); don't
      -- nag about oil-ssh:// every time <C-o>/gd lands in one.
      silence_scp_warning = true,
      view_options = { show_hidden = true },
      skip_confirm_for_simple_edits = true,
      keymaps = {
        ["q"] = "actions.close",
        ["<C-h>"] = false, -- keep the global clear-highlight map
      },
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>",                        desc = "Diagnostics (workspace)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>",           desc = "Diagnostics (buffer)" },
      { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>",                desc = "Symbols" },
      { "<leader>xl", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", desc = "LSP references / definitions" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<CR>",                             desc = "Quickfix list" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<CR>",                            desc = "Location list" },
      { "<leader>xt", "<cmd>Trouble todo toggle<CR>",                               desc = "TODO comments" },
    },
    opts = {},
  },

  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<leader>sr", function() require("grug-far").open() end,                     desc = "Search & replace (project)" },
      { "<leader>sw", function() require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } }) end, desc = "Search & replace word under cursor" },
      { "<leader>sr", function() require("grug-far").with_visual_selection() end,   mode = "v", desc = "Search & replace selection" },
      { "<leader>sf", function() require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } }) end, desc = "Search & replace in current file" },
    },
    opts = { headerMaxWidth = 80 },
  },
}
