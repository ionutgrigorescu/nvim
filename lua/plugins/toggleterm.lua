return {
  "akinsho/toggleterm.nvim",
  version = "*",
  lazy = false, -- the <C-\> maps below are set in config, so load at startup
  keys = {
    { "<leader>tT", "<cmd>1ToggleTerm<CR>", desc = "Toggle terminal (shell keeps running)" },
    -- Separate shell (id 9) so it never fights with the <C-\> split one over direction
    { "<leader>tF", "<cmd>9ToggleTerm direction=float<CR>", desc = "Toggle floating terminal" },
  },
  config = function()
    require("toggleterm").setup({
      -- <C-\> opens / hides the shell from normal, insert and terminal mode;
      -- a count picks a terminal (2<C-\> = second shell). The process keeps
      -- running while hidden.
      open_mapping = [[<C-\>]],
      direction = "horizontal",
      size = function(term)
        if term.direction == "horizontal" then return math.max(15, math.floor(vim.o.lines * 0.3)) end
        if term.direction == "vertical" then return math.floor(vim.o.columns * 0.4) end
      end,
      shade_terminals = false,
      float_opts = { border = "curved", width = function() return math.floor(vim.o.columns * 0.9) end,
                     height = function() return math.floor(vim.o.lines * 0.85) end },
    })
    -- toggleterm's own <C-\> maps run "ToggleTerm" without a count, which
    -- re-opens *whatever* terminal exists (e.g. the float from <leader>tF).
    -- Default the count to 1 so <C-\> always means the bottom shell; the
    -- buffer-local terminal-mode map (hide) is kept from open_mapping.
    vim.keymap.set("n", [[<C-\>]], '<Cmd>execute v:count1 . "ToggleTerm"<CR>', { silent = true, desc = "Toggle terminal" })
    vim.keymap.set("i", [[<C-\>]], '<Esc><Cmd>execute v:count1 . "ToggleTerm"<CR>', { silent = true, desc = "Toggle terminal" })
  end
}
