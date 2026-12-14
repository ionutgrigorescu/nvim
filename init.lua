-- Bootstrap lazy.nvim (Plugin Manager)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load core settings
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Optional private layer: a folder with lua/private/init.lua (run before the
-- plugins load) and lua/private/plugins/*.lua (more plugin specs, merged with
-- these). Default ~/.config/nvim-private; $NVIM_PRIVATE overrides. Without
-- it, this config runs on its own.
local private = vim.env.NVIM_PRIVATE or (vim.fn.stdpath("config") .. "-private")
local has_private = vim.uv.fs_stat(private .. "/lua/private/init.lua") ~= nil
local spec = { { import = "plugins" } }
if has_private then
  vim.opt.rtp:prepend(private)
  require("private")
  table.insert(spec, { import = "private.plugins" })
end

-- Initialize plugins
require("lazy").setup({
  spec = spec,
  -- No plugin here needs luarocks; disabling it also silences the hererocks
  -- warning in :checkhealth.
  rocks = { enabled = false },
  -- With the private layer, its plugins are pinned in its own lock file, so
  -- this repo's lazy-lock.json lists only the plugins of this config.
  lockfile = has_private and (private .. "/lazy-lock.json") or nil,
  -- lazy.nvim resets the runtimepath; keep the private folder on it (lua
  -- modules, queries).
  performance = { rtp = { paths = has_private and { private } or {} } },
})

-- The colorscheme itself is applied by lua/plugins/colorscheme.lua.

-- Fix missing colors for inline unified diffs (e.g., when pressing '=' in vim-fugitive)
vim.api.nvim_set_hl(0, "diffAdded", { fg = "#98c379" })      -- Clean Green text
vim.api.nvim_set_hl(0, "diffRemoved", { fg = "#e06c75" })    -- Clean Red text
vim.api.nvim_set_hl(0, "diffLine", { fg = "#61afef" })       -- Blue text for @@ hunk headers
vim.api.nvim_set_hl(0, "diffIndexLine", { fg = "#c678dd" })  -- Purple text for git index hashes
