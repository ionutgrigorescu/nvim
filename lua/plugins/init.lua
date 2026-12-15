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
