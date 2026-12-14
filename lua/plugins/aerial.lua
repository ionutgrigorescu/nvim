return {
  "stevearc/aerial.nvim",
  cmd = { "AerialToggle", "AerialOpen", "AerialNavToggle" },
  event = { "BufReadPost", "BufNewFile" }, -- needed so on_attach { / } maps exist
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons"
  },
  config = function()
    require("aerial").setup({
      -- Prefer the LSP backend so language-server-driven symbols populate
      -- the outline. Falls back to treesitter for filetypes without an LSP.
      backends = { "lsp", "treesitter", "markdown", "man" },
      on_attach = function(bufnr)
        -- Simple jumping between classes/functions inside the file
        vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
        vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
      end,
    })
  end,
}
