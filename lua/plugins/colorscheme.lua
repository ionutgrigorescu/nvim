-- Colorscheme pack that provides `oceanic_material` (previously installed via
-- vim-plug, which left it off lazy.nvim's runtimepath so the theme silently
-- failed to load). High priority + lazy=false so it is applied before any
-- other plugin or highlight override runs.
return {
  "rafi/awesome-vim-colorschemes",
  lazy = false,
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("oceanic_material")
  end,
}
