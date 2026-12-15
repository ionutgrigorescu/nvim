-- Git reading tools: side-by-side diffs / history (diffview) and, when lazygit
-- is installed, its TUI in a floating toggleterm. Fugitive stays for staging,
-- blame, :G.
return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<CR>",            desc = "Diff working tree vs index/HEAD" },
      { "<leader>gD", ":DiffviewOpen ",                   desc = "Diff against <rev> (type it)" },
      { "<leader>gf", "<cmd>DiffviewOpen -- %<CR>",       desc = "Diff of the current file (uncommitted changes)" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>",   desc = "History of current file" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<CR>",     desc = "History of the branch" },
      { "<leader>gh", ":'<,'>DiffviewFileHistory<CR>",    mode = "v", desc = "History of selected lines" },
      { "<leader>gm", "<cmd>DiffviewOpen origin/main...HEAD<CR>", desc = "Diff this branch vs origin/main" },
      { "<leader>gq", "<cmd>DiffviewClose<CR>",           desc = "Close diffview" },
      { "<leader>gM", function() require("config.git_conflicts").open() end,
        desc = "Resolve merge conflicts (3-way)" },
    },
    opts = {
      enhanced_diff_hl = true,
      view = {
        merge_tool = { layout = "diff3_mixed" },
      },
    },
  },

  -- lazygit in a floating terminal (toggleterm is already a dependency of the config)
  {
    "akinsho/toggleterm.nvim",
    keys = vim.fn.executable("lazygit") == 0 and {} or {
      { "<leader>gl", function()
          local Terminal = require("toggleterm.terminal").Terminal
          _G._lazygit = _G._lazygit or Terminal:new({
            cmd = "lazygit",
            hidden = true,
            direction = "float",
            float_opts = { border = "curved", width = function() return math.floor(vim.o.columns * 0.95) end,
                           height = function() return math.floor(vim.o.lines * 0.9) end },
            on_open = function(term)
              vim.cmd("startinsert!")
              -- lazygit uses Esc itself; don't let the global <Esc><Esc> steal it
              vim.keymap.set("t", "<Esc><Esc>", "<Esc><Esc>", { buffer = term.bufnr })
            end,
          })
          _G._lazygit:toggle()
        end, desc = "lazygit" },
    },
  },
}
