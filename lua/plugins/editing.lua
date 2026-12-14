return {
  -- Treesitter-aware surround (replaces vim-surround; same ys / cs / ds keys)
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    opts = {},
  },

  -- Indent guides with scope highlighting (replaces the never-enabled vim-indent-guides)
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "│" },
      scope = { show_start = false, show_end = false },
      exclude = { filetypes = { "help", "NvimTree", "lazy", "mason", "toggleterm", "aerial", "bigfile" } },
    },
  },

  -- Big files (huge TSV / VCF / FASTA ...): above the threshold the buffer gets
  -- filetype=bigfile, which keeps treesitter, LSP, csvview, illuminate and
  -- folding away so the file opens instantly. Only the `bigfile` module of
  -- snacks is enabled.
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = {
        enabled = true,
        size = 10 * 1024 * 1024, -- bytes
        line_length = 5000,      -- average line length (wide matrices stay normal)
      },
    },
    config = function(_, opts)
      require("snacks").setup(opts)
      -- snacks' own detection skips buffers whose name differs from the path
      -- filetype detection was given, which happens for files under symlinked
      -- directories (/tmp, /var on macOS). This size-only check has no such
      -- guard and runs first (positive priority = before extension matching).
      -- Key must differ from snacks' ".*" or its later registration replaces this one.
      vim.filetype.add({
        pattern = {
          [".+"] = {
            function(path)
              if path and vim.fn.getfsize(path) > opts.bigfile.size then return "bigfile" end
            end,
            { priority = 10 },
          },
        },
      })
    end,
  },

  -- Highlight the other occurrences of the word under the cursor (LSP-aware);
  -- ]r / [r jump between them.
  {
    "RRethy/vim-illuminate",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      delay = 200,
      min_count_to_highlight = 2,
      large_file_cutoff = 5000, -- lines; regex-only above this
      filetypes_denylist = {
        "bigfile", "csv", "tsv", "NvimTree", "oil", "aerial", "Trouble", "trouble", "lazy", "mason",
        "TelescopePrompt", "toggleterm", "dap-repl", "dapui_scopes", "dapui_stacks", "dapui_watches",
        "dapui_breakpoints", "dapui_console", "molten_output", "qf", "help", "markdown",
      },
    },
    config = function(_, opts)
      require("illuminate").configure(opts)
    end,
    keys = {
      { "]r", function() require("illuminate").goto_next_reference(true) end, desc = "Next reference of word" },
      { "[r", function() require("illuminate").goto_prev_reference(true) end, desc = "Previous reference of word" },
    },
  },

  -- Better quickfix: floating preview of the entry under the cursor, zf for
  -- fzf filtering, zn / zN to keep only (or drop) signed entries.
  {
    "kevinhwang91/nvim-bqf",
    ft = "qf",
    dependencies = { "junegunn/fzf" }, -- uses the fzf binary from Homebrew
    opts = {
      preview = { winblend = 0, win_height = 15 },
    },
  },

  -- <leader>j toggles a call / list / dict / function signature between one
  -- line and one item per line (treesitter-based; Python, Lua, YAML, JSON ...).
  {
    "Wansmer/treesj",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    keys = {
      { "<leader>j", function() require("treesj").toggle() end, desc = "Split / join block (treesj)" },
      { "<leader>J", function() require("treesj").toggle({ split = { recursive = true } }) end, desc = "Split block recursively" },
    },
    opts = {
      use_default_keymaps = false,
      max_join_length = 120,
    },
    config = function(_, opts)
      -- Python calls get a trailing comma when split (black's "magic trailing
      -- comma", so <leader>F keeps the exploded layout instead of re-joining).
      local lu = require("treesj.langs.utils")
      opts.langs = {
        python = {
          argument_list = lu.set_preset_for_args({ split = { last_separator = true } }),
        },
      }
      require("treesj").setup(opts)
    end,
  },

  -- LSP rename with a live preview of every occurrence while you type.
  -- Replaces Neovim's built-in grn.
  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    opts = {},
    keys = {
      { "grn", function() return ":IncRename " .. vim.fn.expand("<cword>") end, expr = true, desc = "Rename symbol (live preview)" },
    },
  },
}
