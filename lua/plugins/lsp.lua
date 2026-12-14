return {
  -- Language servers through Neovim's own LSP client (0.11+ API);
  -- nvim-lspconfig only supplies the default settings of each server. The
  -- servers come from PATH (e.g. a conda environment):
  --   pyright (pyright-langserver) or, without it, pylsp; ruff;
  --   bash-language-server, with shellcheck for its diagnostics.
  -- A server that isn't installed is skipped.
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Inject nvim-cmp autocomplete capabilities into all servers globally
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config("*", { capabilities = capabilities })

      -- Buffer-local keymaps once a server attaches. Neovim 0.11+ already
      -- provides grn (rename), gra (code action), grr (references),
      -- gri (implementation), gO (document symbols) and K (hover); these add
      -- go-to-definition and Telescope-backed pickers on top.
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
        callback = function(args)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map("gd", "<cmd>Telescope lsp_definitions<CR>", "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gy", "<cmd>Telescope lsp_type_definitions<CR>", "Go to type definition")
          map("<leader>fr", "<cmd>Telescope lsp_references<CR>", "Find references")
          map("<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", "Find symbols (buffer)")
          map("<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", "Find symbols (workspace)")
          map("<leader>fd", "<cmd>Telescope diagnostics bufnr=0<CR>", "Find diagnostics (buffer)")
          map("<leader>fD", "<cmd>Telescope diagnostics<CR>", "Find diagnostics (workspace)")
        end,
      })

      -- Set up your specific language servers using the native API
      -- pyright does not look for a project venv by itself (it falls back to
      -- the `python` on PATH, so project imports show as unresolved). Point it
      -- at the activated environment ($VIRTUAL_ENV or a conda env, see
      -- config/python.lua) or a venv/.venv/env/.env directory in the project root
      -- when it starts. <leader>vs (venv-selector) still overrides this.
      vim.lsp.config("pyright", {
        on_init = function(client)
          if client.settings.python and client.settings.python.pythonPath then return end
          local candidates = {}
          local active = require("config.python").active_env()
          if active then table.insert(candidates, active) end
          -- Search upward from the file's directory (covers a cwd or LSP root
          -- that differs from the project dir), then the root and cwd.
          local names = { "venv", ".venv", "env", ".env" }
          local start = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
          vim.list_extend(candidates, vim.fs.find(names, { path = start, upward = true, type = "directory", limit = 2, stop = vim.env.HOME }))
          for _, base in ipairs({ client.root_dir, vim.fn.getcwd() }) do
            for _, dir in ipairs(names) do
              if base then table.insert(candidates, base .. "/" .. dir) end
            end
          end
          for _, venv in ipairs(candidates) do
            local py = venv .. "/bin/python"
            if vim.fn.executable(py) == 1 then
              client.settings = vim.tbl_deep_extend("force", client.settings or {}, { python = { pythonPath = py } })
              client:notify("workspace/didChangeConfiguration", { settings = client.settings })
              return
            end
          end
        end,
      })
      -- bash-language-server: completion of commands/builtins/variables, hover
      -- (man pages), gd on functions, and shellcheck diagnostics (when
      -- shellcheck is on PATH).
      vim.lsp.config("bashls", {
        filetypes = { "sh", "bash", "zsh" },
        settings = { bashIde = { shellcheckArguments = "" } },
      })

      -- python-lsp-server (pylsp), the fallback when pyright isn't installed
      -- (e.g. conda channels without it; Anaconda's defaults has pylsp).
      -- Completion, go to definition, hover, references and rename through
      -- jedi; no type checking. Its own linters are off, ruff lints. jedi
      -- reads the activated environment's packages.
      local active_env = require("config.python").active_env()
      vim.lsp.config("pylsp", {
        settings = {
          pylsp = {
            plugins = {
              pycodestyle = { enabled = false },
              pyflakes = { enabled = false },
              mccabe = { enabled = false },
              autopep8 = { enabled = false },
              yapf = { enabled = false },
              jedi = active_env and { environment = active_env .. "/bin/python" } or {},
            },
          },
        },
      })

      vim.lsp.config("ruff", {
        -- pyright (or pylsp) owns hover docs; ruff would otherwise race it
        -- with an empty response, so K sometimes showed nothing.
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      })

      -- Start each server only when its program is installed; pylsp only
      -- when pyright isn't.
      local function have(bin) return vim.fn.executable(bin) == 1 end
      if have("pyright-langserver") then
        vim.lsp.enable("pyright")
      elseif have("pylsp") then
        vim.lsp.enable("pylsp")
      else
        -- Usually the environment with the servers isn't active. Say so on
        -- the first Python file, instead of a silently empty outline / no
        -- completion.
        vim.api.nvim_create_autocmd("FileType", {
          pattern = "python",
          once = true,
          callback = function()
            local env = require("config.python").active_env()
            vim.notify(
              "No Python language server: neither pyright nor pylsp is on PATH"
                .. (env and (" (active environment: " .. env .. ")")
                  or ". No conda env or venv is active: activate it (e.g. `conda activate dev`) and restart Neovim."),
              vim.log.levels.WARN
            )
          end,
        })
      end
      if have("ruff") then vim.lsp.enable("ruff") end
      if have("bash-language-server") then vim.lsp.enable("bashls") end
    end,
  },
  -- Autocomplete Box Menu
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      -- Snippets: engine + community collection (def/class/for/ifmain/...)
      {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        dependencies = { "rafamadriz/friendly-snippets" },
        config = function()
          require("luasnip.loaders.from_vscode").lazy_load()
        end,
      },
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      cmp.setup({
        snippet = {
          expand = function(args) luasnip.lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          -- Tab: next item / expand or jump in snippet; S-Tab: previous / jump back
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },
}
