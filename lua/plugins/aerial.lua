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
    -- Always on the far right, full height, 40 columns (kept there by
    -- config/sidebars.lua when other windows move).
    -- Show the symbols of the window you are in (default: only the window
    -- the outline was opened from).
    attach_mode = "global",
    layout = {
      default_direction = "right",
      placement = "edge",
      min_width = 40,
      max_width = 40,
      resize_to_content = false,
      win_opts = { winfixwidth = true },
    },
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
