local augroup = vim.api.nvim_create_augroup("standard_autocmds", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Briefly highlight the yanked region
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

-- Restore the cursor to where it was when the file was last closed
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lines and vim.bo[args.buf].filetype ~= "gitcommit" then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Keep splits equal when the terminal window is resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  command = "wincmd =",
})

vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "qf",
  command = "wincmd J",
})

-- Safely apply localized color shifts without breaking your theme background
vim.api.nvim_create_autocmd("InsertEnter", {
  group = augroup,
  command = "hi LineNr guifg=#61afef ctermfg=blue",
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = augroup,
  command = "hi LineNr guifg=#98c379 ctermfg=green",
})

-- Dynamically shift background color for inactive splits (NormalNC)
vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
  group = augroup,
  callback = function()
    -- Ensure true colors are enabled before reading highlights
    vim.opt.termguicolors = true

    local hl = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local bg_num = hl and hl.bg

    local inactive_hex
    if bg_num then
      -- Extract individual RGB channels from the decimal color value
      local r = math.floor(bg_num / 65536)
      local g = math.floor((bg_num % 65536) / 256)
      local b = bg_num % 256

      if vim.o.background == "dark" then
        -- Darken the inactive background by 30%
        r = math.floor(r * 0.70)
        g = math.floor(g * 0.70)
        b = math.floor(b * 0.70)
      else
        -- Lighten the inactive background by 30% towards pure white
        r = math.floor(r + (255 - r) * 0.30)
        g = math.floor(g + (255 - g) * 0.30)
        b = math.floor(b + (255 - b) * 0.30)
      end
      inactive_hex = string.format("#%02x%02x%02x", r, g, b)
    else
      -- Hard fallback colors if the theme fails to expose its background value
      inactive_hex = vim.o.background == "dark" and "#1a1c23" or "#f5f5f5"
    end

    -- Apply directly to NormalNC (Normal Non-Current)
    vim.api.nvim_set_hl(0, "NormalNC", { bg = inactive_hex })
  end,
})
require("config.sidebars").setup()
