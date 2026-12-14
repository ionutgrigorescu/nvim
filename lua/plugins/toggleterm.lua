return {
  "akinsho/toggleterm.nvim",
  version = "*",
  lazy = false, -- the <M-\> maps below are set in config, so load at startup
  keys = {
    { "<leader>tT", "<cmd>1ToggleTerm<CR>", desc = "Toggle terminal (shell keeps running)" },
    -- Separate shell (id 9) so it never fights with the <M-\> split one over direction
    { "<leader>tF", "<cmd>9ToggleTerm direction=float<CR>", desc = "Toggle floating terminal" },
  },
  config = function()
    require("toggleterm").setup({
      direction = "horizontal",
      size = function(term)
        if term.direction == "horizontal" then return math.max(15, math.floor(vim.o.lines * 0.3)) end
        if term.direction == "vertical" then return math.floor(vim.o.columns * 0.4) end
      end,
      shade_terminals = false,
      float_opts = { border = "curved", width = function() return math.floor(vim.o.columns * 0.9) end,
                     height = function() return math.floor(vim.o.lines * 0.85) end },
    })
    -- Alt-\ opens / hides the shell from normal, insert and terminal mode;
    -- a count picks a terminal (2<M-\> = second shell). The process keeps
    -- running while hidden. Not Ctrl-\: in a terminal, Ctrl-\ Ctrl-n is
    -- Neovim's way to normal mode (to scroll, select and copy), and a
    -- Ctrl-\ that hides the terminal would get there first. <Esc><Esc>
    -- (keymaps.lua) does the same.
    local function toggle()
      -- Inside a toggleterm terminal: hide that one (a float from <leader>tF
      -- too); elsewhere: the shell given by the count, 1 by default.
      local n = vim.b.toggle_number or vim.v.count1
      vim.cmd(n .. "ToggleTerm")
    end
    vim.keymap.set("n", [[<M-\>]], toggle, { silent = true, desc = "Toggle terminal" })
    vim.keymap.set("i", [[<M-\>]], function() vim.cmd("stopinsert"); toggle() end, { silent = true, desc = "Toggle terminal" })
    vim.keymap.set("t", [[<M-\>]], toggle, { silent = true, desc = "Hide terminal" })
  end
}
