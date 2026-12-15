-- Git signs in the gutter (replaces vim-gitgutter) plus hunk staging/preview,
-- line blame and hunk navigation.
return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    on_attach = function(bufnr)
      local gs = require("gitsigns")
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end

      -- Navigation (falls back to normal diff-mode behaviour in a :diff window)
      local function next_hunk()
        if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
      end
      local function prev_hunk()
        if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
      end
      map("n", "]c", next_hunk, "Next git hunk")
      map("n", "[c", prev_hunk, "Previous git hunk")
      map("n", "<leader>gj", next_hunk, "Next hunk (]c)")
      map("n", "<leader>gk", prev_hunk, "Previous hunk ([c)")

      -- Actions, under <leader>h and the same letters under <leader>g (except
      -- the index diff: <leader>gd is Diffview, so it is <leader>gi there).
      local function both(mode, key, rhs, desc, gkey)
        map(mode, "<leader>h" .. key, rhs, desc)
        map(mode, "<leader>g" .. (gkey or key), rhs, desc)
      end
      both("n", "s", gs.stage_hunk, "Stage hunk")
      both("n", "r", gs.reset_hunk, "Reset hunk")
      both("v", "s", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage selection")
      both("v", "r", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset selection")
      both("n", "S", gs.stage_buffer, "Stage buffer")
      both("n", "R", gs.reset_buffer, "Reset buffer")
      both("n", "u", gs.undo_stage_hunk, "Undo stage hunk")
      both("n", "p", gs.preview_hunk, "Preview hunk")
      both("n", "b", function() gs.blame_line({ full = true }) end, "Blame line")
      both("n", "B", gs.toggle_current_line_blame, "Toggle inline blame")
      both("n", "d", gs.diffthis, "Diff against index", "i")

      -- Text object: select the hunk under the cursor
      map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select hunk")
    end,
  },
}
