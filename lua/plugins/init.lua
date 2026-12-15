return {
  -- Git (lazy-loaded on their commands; gitsigns lives in git.lua)
  {
    "tpope/vim-fugitive",
    cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Ghdiffsplit", "Gread", "Gwrite",
            "Gedit", "Gsplit", "Gvsplit", "Gclog", "Gllog", "GBrowse", "GMove", "GRename", "GDelete" },
    -- Everyday git under <leader>g (the hunk keys are in git.lua, diffview's
    -- in gitui.lua, stash in config/keymaps.lua). All act on the repository
    -- of the current file.
    keys = {
      { "<leader>gg", "<cmd>Git<CR>",                 desc = "Status (stage s/u, commit cc)" },
      { "<leader>ga", "<cmd>Gwrite<CR>",              desc = "Add (stage) the current file" },
      { "<leader>gA", "<cmd>Git add --all<CR>",       desc = "Add (stage) all changes" },
      { "<leader>gx", "<cmd>Git reset -q -- %<CR>",   desc = "Unstage the current file" },
      { "<leader>gc", "<cmd>Git commit<CR>",          desc = "Commit (write the message, :wq)" },
      { "<leader>gC", "<cmd>Git commit --amend<CR>",  desc = "Amend the last commit" },
      { "<leader>gP", function() require("config.git_push").push() end,
        desc = "Push to the same-named remote branch" },
      { "<leader>gU", "<cmd>Git pull<CR>",            desc = "Pull" },
      -- 5<leader>gI = git rebase -i HEAD~5; without a count it asks.
      { "<leader>gI", function()
          local function run(n)
            n = tonumber(n)
            if not n or n < 1 then return end
            local dir = vim.fn.expand("%:p:h")
            if vim.fn.isdirectory(dir) == 0 then dir = vim.fn.getcwd() end
            vim.fn.system({ "git", "-C", dir, "rev-parse", "--verify", "--quiet", "HEAD~" .. n })
            if vim.v.shell_error ~= 0 then
              vim.notify("HEAD~" .. n .. " does not exist (fewer commits); for all of them: :G rebase -i --root",
                vim.log.levels.WARN, { title = "rebase" })
              return
            end
            vim.cmd("Git rebase -i HEAD~" .. n)
          end
          if vim.v.count > 0 then return run(vim.v.count) end
          vim.ui.input({ prompt = "Rebase how many commits (HEAD~N)? ", default = "3" }, run)
        end, desc = "Interactive rebase of the last N commits (count or asks)" },
      { "<leader>go", function() require("telescope.builtin").git_branches() end,
        desc = "Switch branch (Telescope)" },
    },
  },
  { "tpope/vim-rhubarb", dependencies = { "tpope/vim-fugitive" }, cmd = { "GBrowse" } },
  { "whiteinge/diffconflicts", cmd = { "DiffConflicts", "DiffConflictsShowHistory", "DiffConflictsWithHistory" } },
  { "idanarye/vim-merginal", dependencies = { "tpope/vim-fugitive" }, cmd = { "Merginal", "MerginalToggle" } },
  { "iberianpig/tig-explorer.vim", cmd = { "Tig", "TigOpenCurrentFile", "TigOpenProjectRootDir", "TigGrep", "TigBlame", "TigStatus" } },

  -- Text Editing Tools
  { "mg979/vim-visual-multi", branch = "master" },
  { "pixelneo/vim-python-docstring", ft = "python" },

  -- DevOps Syntax (treesitter covers plain YAML; these add filetype-specific extras)
  { "yasuhiroki/github-actions-yaml.vim", ft = "yaml" },
  { "martinda/Jenkinsfile-vim-syntax", ft = { "Jenkinsfile", "groovy" } },
}
