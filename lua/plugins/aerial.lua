return {
  "stevearc/aerial.nvim",
  cmd = { "AerialToggle", "AerialOpen", "AerialNavToggle" },
  event = { "BufReadPost", "BufNewFile" }, -- needed so on_attach { / } maps exist
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons"
  },
  opts = {
    -- Outline sources, first available wins. Treesitter first: it reads the
    -- file itself, so the outline doesn't depend on the language server
    -- (pylsp, for one, can return no symbols for some files). The LSP covers
    -- filetypes without a parser. Per-filetype lists can be added here, e.g.
    -- from another spec with an opts function:
    --   opts.backends.nextflow = { "lsp", "treesitter" }
    backends = {
      ["_"] = { "treesitter", "lsp", "markdown", "man" },
    },
    on_attach = function(bufnr)
      -- Simple jumping between classes/functions inside the file
      vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
      vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
    end,
  },
}
