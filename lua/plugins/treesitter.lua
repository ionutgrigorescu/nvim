return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    -- Lists in opts, so other spec files can add to them with an opts
    -- function (see the private layer in init.lua).
    opts = {
      -- Parsers to install.
      languages = {
        "python", "yaml", "markdown", "markdown_inline", "lua", "vim", "vimdoc", "bash",
        "json", "toml", "dockerfile", "gitcommit", "diff", "regex", "sql",
      },
      -- Filetypes to highlight/fold with treesitter.
      filetypes = {
        "python", "yaml", "markdown", "lua", "vim", "help", "sh", "bash",
        "json", "toml", "dockerfile", "gitcommit", "diff", "sql",
      },
      -- Filetypes that reuse another language's parser: { [language] = filetype }.
      register = {},
    },
    config = function(_, opts)
      local ts = require("nvim-treesitter")
      ts.setup({})

      -- Installing a parser needs the tree-sitter CLI (`tree-sitter build`)
      -- and a C compiler. Without the CLI, scripts/ts-shim/tree-sitter
      -- stands in for it on Neovim's PATH: it compiles the grammar with the
      -- C compiler ($CC or cc). Without a compiler either, only the parsers
      -- that ship with Neovim are used (lua, vim, vimdoc, query, markdown,
      -- markdown_inline, c); other filetypes keep regex highlighting and
      -- indent folding.
      local have_cc = (vim.env.CC and vim.fn.executable(vim.env.CC) == 1) or vim.fn.executable("cc") == 1
      if vim.fn.executable("tree-sitter") == 0 and have_cc then
        local shim = vim.fn.stdpath("config") .. "/scripts/ts-shim"
        vim.env.PATH = shim .. ":" .. vim.env.PATH
      end
      if vim.fn.executable("tree-sitter") == 1 then
        ts.install(opts.languages) -- async; no-op for installed parsers
      end

      for lang, ft in pairs(opts.register) do
        vim.treesitter.language.register(lang, ft)
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        pattern = opts.filetypes,
        callback = function()
          -- Fails when the parser isn't installed; keep the defaults then.
          if not pcall(vim.treesitter.start) then return end
          -- Parse the whole file now. The fold levels are computed on the
          -- first fold evaluation; when parsing takes longer than Neovim's
          -- 3 ms budget (a long file, a slow machine) it finishes in the
          -- background, and the window keeps the empty first result ("no
          -- fold found" until `zx`).
          pcall(function() vim.treesitter.get_parser():parse() end)
          -- Syntax-aware folding instead of the global indent-based fallback.
          vim.wo[0][0].foldmethod = "expr"
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        end,
      })
    end,
  },

  -- Function / class / parameter text objects and motions
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local function sel(lhs, query, desc)
        vim.keymap.set({ "x", "o" }, lhs, function() select.select_textobject(query, "textobjects") end, { desc = desc })
      end
      local function mv(lhs, fn, query, desc)
        vim.keymap.set({ "n", "x", "o" }, lhs, function() move[fn](query, "textobjects") end, { desc = desc })
      end

      -- Select: af/if function, ac/ic class, aa/ia argument
      sel("af", "@function.outer", "Select function")
      sel("if", "@function.inner", "Select function body")
      sel("ac", "@class.outer", "Select class")
      sel("ic", "@class.inner", "Select class body")
      sel("aa", "@parameter.outer", "Select argument")
      sel("ia", "@parameter.inner", "Select argument (inner)")

      -- Move: ]f / [f functions, ]k / [k classes (aerial keeps { and })
      mv("]f", "goto_next_start", "@function.outer", "Next function")
      mv("[f", "goto_previous_start", "@function.outer", "Previous function")
      mv("]F", "goto_next_end", "@function.outer", "Next function end")
      mv("[F", "goto_previous_end", "@function.outer", "Previous function end")
      mv("]k", "goto_next_start", "@class.outer", "Next class")
      mv("[k", "goto_previous_start", "@class.outer", "Previous class")
    end,
  },
}
