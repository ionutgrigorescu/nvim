return {
  -- Git (lazy-loaded on their commands; gitsigns lives in git.lua)
  {
    "tpope/vim-fugitive",
    cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Ghdiffsplit", "Gread", "Gwrite",
            "Gedit", "Gsplit", "Gvsplit", "Gclog", "Gllog", "GBrowse", "GMove", "GRename", "GDelete" },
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
