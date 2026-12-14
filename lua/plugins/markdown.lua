return {
  -- In-buffer rendering: headings, tables, checkboxes, code blocks and links
  -- drawn in place (the raw line shows again while the cursor is on it).
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown", "quarto" },
    keys = {
      { "<leader>tm", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle markdown rendering" },
    },
    opts = {
      file_types = { "markdown", "quarto" },
      latex = { enabled = false }, -- would need latex2text
      code = { width = "block", left_pad = 1, right_pad = 1 },
      heading = { width = "block" },
    },
  },
}
