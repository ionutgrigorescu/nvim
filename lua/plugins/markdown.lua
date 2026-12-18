return {
  -- In-buffer rendering: headings, tables, checkboxes, code blocks and links
  -- drawn in place (the raw line shows again while the cursor is on it; <leader>tM
  -- keeps it rendered).
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown", "quarto" },
    keys = {
      { "<leader>tm", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle markdown rendering" },
      -- Keep the cursor line rendered too (no raw markdown under the cursor),
      -- for reading; again to go back to editing. Per buffer.
      {
        "<leader>tM",
        function()
          local ok, state = pcall(require, "render-markdown.state")
          if not ok then return end
          local buf = vim.api.nvim_get_current_buf()
          local config = state.get(buf)
          local ac = config.anti_conceal
          ac.enabled = not ac.enabled
          -- The plugin's own marks follow anti_conceal; Neovim's conceal
          -- (bold markers, link targets) follows 'concealcursor', which the
          -- plugin sets on each render from win_options.
          config.win_options.concealcursor.rendered = ac.enabled and "" or "nvic"
          vim.api.nvim_exec_autocmds("CursorMoved", { buffer = buf }) -- redraw now
          vim.notify(ac.enabled and "Cursor line shows raw markdown" or "Cursor line stays rendered",
            vim.log.levels.INFO, { title = "render-markdown" })
        end,
        ft = { "markdown", "quarto" },
        desc = "Toggle raw markdown on the cursor line",
      },
    },
    opts = {
      file_types = { "markdown", "quarto" },
      latex = { enabled = false }, -- would need latex2text
      code = { width = "block", left_pad = 1, right_pad = 1 },
      heading = { width = "block" },
    },
  },
}
