return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    -- Names of the language servers attached to the current buffer
    local function lsp_clients()
      local names = {}
      for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        table.insert(names, c.name)
      end
      return #names > 0 and (" " .. table.concat(names, ",")) or ""
    end

    require("lualine").setup({
      options = {
        theme = "OceanicNext", -- Exact case: Linux filesystems are case-sensitive
        icons_enabled = true,
      },
      sections = {
        lualine_x = { lsp_clients, "encoding", "fileformat", "filetype" },
      },
    })
  end,
}
