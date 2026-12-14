-- Data files and databases.
return {
  -- CSV / TSV rendered as an aligned, column-coloured table (display only;
  -- the file is untouched). Enabled automatically for csv/tsv buffers.
  {
    "hat0uma/csvview.nvim",
    ft = { "csv", "tsv" },
    cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
    keys = {
      { "<leader>cv", "<cmd>CsvViewToggle<CR>", desc = "Toggle CSV/TSV table view" },
    },
    opts = {
      parser = { comments = { "#", "//" } }, -- header/comment lines in BED/GTF/VCF-like files
      view = {
        display_mode = "border",
        header_lnum = 1,
        -- The sticky-header overlay errors ("use_statuscol_lnum out of range")
        -- on Neovim 0.12 whenever a new split opens (e.g. a :DB result pane).
        -- Disable it; the header is still line 1 of the buffer.
        sticky_header = { enabled = false },
      },
      keymaps = {
        textobject_field_inner = { "if", mode = { "o", "x" } },
        textobject_field_outer = { "af", mode = { "o", "x" } },
        jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
        jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
        jump_next_row = { "<Enter>", mode = { "n", "v" } },
        jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
      },
    },
    config = function(_, opts)
      require("csvview").setup(opts)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("csvview_auto", { clear = true }),
        pattern = { "csv", "tsv" },
        callback = function(args)
          -- Tab-separated: tell the parser explicitly
          local delim = vim.bo[args.buf].filetype == "tsv" and "\t" or nil
          require("csvview").enable(args.buf, { parser = { delimiter = delim } })
        end,
      })
    end,
  },

  -- Syntax highlighting for bioinformatics formats: FASTA/FASTQ (per-base
  -- colours), SAM, VCF, BED, GTF/GFF, PDB, Clustal, faidx, flagstat, ...
  -- The plugin's ftdetect owns these extensions; <leader>cv still overlays the
  -- csvview table on any tab-separated one (BED, GTF, VCF, SAM).
  {
    "bioSyntax/bioSyntax-vim",
    lazy = false,
    init = function()
      vim.filetype.add({ extension = { gff3 = "gtf" } }) -- not covered by the plugin's ftdetect
    end,
  },

  -- SQL client: Postgres, SQLite, DuckDB (queries CSV/Parquet directly), ...
  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      {
        "tpope/vim-dadbod",
        cmd = { "DB" },
        init = function()
          -- :DQ <sql> — run <sql> on the current file with `%` replaced by
          -- the file. If the query has no FROM, the current file is appended
          -- as the source:
          --   :DQ select a from % where score > 0.799
          --   :DQ select a where score > 0.799
          --   :DQ select count(*)
          -- Whether the first row is a header is detected; without one the
          -- columns are column0, column1, ... :DQ! treats the first row as
          -- data.
          -- With the DuckDB CLI: DuckDB through vim-dadbod (CSV/TSV/Parquet).
          -- Without it: scripts/csvsql.py, which loads a CSV/TSV into an
          -- in-memory SQLite table with the Python standard library (no
          -- Parquet or DuckDB-only SQL).
          -- Substitute `%` with the source (a quoted file name, or a table)
          -- and add `from <source>` if the query has no FROM clause.
          local function build_sql(args, file)
            local sql = args:gsub("%%", function() return file end)
            if not sql:lower():find("%f[%w]from%f[%W]") then
              local where = sql:lower():find("%f[%w]where%f[%W]")
              sql = where and (sql:sub(1, where - 1) .. "from " .. file .. " " .. sql:sub(where))
                           or (sql .. " from " .. file)
            end
            return sql
          end

          -- Show query output in a scratch split; q closes it.
          local function show_result(title, text)
            local lines = vim.split(text:gsub("\n$", ""), "\n")
            local buf = vim.api.nvim_create_buf(false, true)
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
            vim.bo[buf].bufhidden = "wipe"
            vim.api.nvim_buf_set_name(buf, string.format("%s (%d)", title, buf))
            vim.cmd("botright 15split")
            vim.api.nvim_win_set_buf(0, buf)
            vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf })
          end

          local csvsql = vim.fn.stdpath("config") .. "/scripts/csvsql.py"

          vim.api.nvim_create_user_command("DQ", function(o)
            -- The query runs locally and needs a real file. For remote buffers
            -- (scp:// or oil-ssh://), unnamed buffers or unsaved edits, query
            -- a temp copy of the buffer contents instead.
            local path = vim.fn.expand("%:p")
            if vim.fn.filereadable(path) == 0 or vim.bo.modified then
              local ext = vim.fn.fnamemodify(path, ":e")
              if ext == "" then ext = (vim.bo.filetype == "csv") and "csv" or "tsv" end
              path = vim.fn.tempname() .. "." .. ext
              vim.fn.writefile(vim.api.nvim_buf_get_lines(0, 0, -1, false), path)
            end
            if vim.fn.executable("duckdb") == 1 then
              local source = '"' .. path .. '"'
              if o.bang then
                source = "read_csv('" .. path:gsub("'", "''") .. "', header = false)"
              end
              vim.cmd("DB duckdb: " .. build_sql(o.args, source))
              return
            end
            local python = vim.fn.exepath("python3")
            if python == "" then
              vim.notify("DQ: needs duckdb or python3 on PATH", vim.log.levels.ERROR)
              return
            end
            local sql = build_sql(o.args, "t")
            local cmd = { python, "-I", csvsql, path, sql }
            if o.bang then table.insert(cmd, "--no-header") end
            vim.system(cmd, { text = true }, function(res)
              vim.schedule(function()
                local out = res.stdout or ""
                if res.code ~= 0 then out = out .. (res.stderr or "") end
                show_result("dq://" .. vim.fn.fnamemodify(path, ":t"), out)
              end)
            end)
          end, { nargs = "+", bang = true, desc = "SQL query on the current CSV/TSV file (% = file; ! = no header row)" })

          -- :DQR [host] <sql> — run the query with the *remote* DuckDB over
          -- SSH (nothing is transferred; needs `duckdb` on the server).
          --   * in an scp:// / oil-ssh:// buffer: host and `%` come from the
          --     buffer, e.g.  :DQR select a where score > 0.799
          --   * otherwise the first word is the host (or omit it to reuse the
          --     last one), e.g.  :DQR myserver select * from '/data/*.tsv' limit 5
          -- Result opens in a scratch split; q closes it.
          local function remote_target()
            local name = vim.api.nvim_buf_get_name(0)
            local host, path = name:match("^scp://([^/]+)/(/.*)$")
            if not host then
              host, path = name:match("^oil%-ssh://([^/]+)/(.*)$")
              -- oil normalises names to oil-ssh://host//abs/path (double slash =
              -- absolute); a single slash means relative to the remote home.
              if path and not path:match("^/") then path = "/" .. path end
            end
            if host then
              host = host:gsub(":%d+$", "") -- ssh -p is not supported here; use ~/.ssh/config
              return host, path
            end
          end
          local sql_starts = { "select", "with", "summarize", "describe", "from", "pragma", "copy", "create", "show", "explain", "insert", "install", "load" }
          vim.api.nvim_create_user_command("DQR", function(o)
            local host, path = remote_target()
            local args = o.args
            if not host then
              local first = args:match("^(%S+)")
              if first and not vim.tbl_contains(sql_starts, first:lower()) then
                host = first
                args = args:sub(#first + 1):gsub("^%s+", "")
              else
                host = vim.g.dqr_last_host
              end
              if not host then
                vim.notify("DQR: not a remote buffer; give the host first: :DQR <host> <sql>", vim.log.levels.ERROR)
                return
              end
            end
            vim.g.dqr_last_host = host
            local sql = path and build_sql(args, '"' .. path .. '"') or args:gsub("%%", function() return path or "%" end)
            local ssh = vim.g.dqr_ssh_cmd or { "ssh", "-o", "BatchMode=yes" }
            local cmd = vim.list_extend(vim.deepcopy(ssh), { host, "duckdb -c " .. vim.fn.shellescape(sql) })
            vim.notify("DQR: running on " .. host .. " ...", vim.log.levels.INFO)
            vim.system(cmd, { text = true }, function(res)
              vim.schedule(function()
                local out = res.stdout or ""
                if res.code ~= 0 then
                  local err = res.stderr or ""
                  if err:find("duckdb: command not found") or err:find("duckdb: not found") then
                    err = err .. "\nInstall on the server: curl -L https://install.duckdb.org | sh"
                  end
                  out = out .. "\n[exit " .. res.code .. "]\n" .. err
                end
                local lines = vim.split(out:gsub("\n$", ""), "\n")
                local buf = vim.api.nvim_create_buf(false, true)
                vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
                vim.bo[buf].bufhidden = "wipe"
                vim.api.nvim_buf_set_name(buf, string.format("dqr://%s (%d)", host, buf))
                vim.cmd("botright 15split")
                vim.api.nvim_win_set_buf(0, buf)
                vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf })
                vim.notify(res.code == 0 and ("DQR: done on " .. host) or ("DQR: failed on " .. host), res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
              end)
            end)
          end, { nargs = "+", desc = "DuckDB query on the remote host over SSH" })
        end,
      },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    keys = {
      { "<leader>Dt", "<cmd>DBUIToggle<CR>",        desc = "Toggle database UI" },
      { "<leader>Da", "<cmd>DBUIAddConnection<CR>", desc = "Add database connection" },
      { "<leader>Df", "<cmd>DBUIFindBuffer<CR>",    desc = "Find DB buffer for current file" },
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_show_database_icon = 1
      vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
      -- Per-project connections can also be set in vim.g.dbs / DBUI's UI.
      -- Example: vim.g.dbs = { demo = "duckdb:///path/to/file.duckdb" }
    end,
    config = function()
      -- SQL completion from the connected database's schema
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("dadbod_cmp", { clear = true }),
        pattern = { "sql", "mysql", "plsql" },
        callback = function()
          require("cmp").setup.buffer({
            sources = { { name = "vim-dadbod-completion" }, { name = "buffer" } },
          })
        end,
      })
    end,
  },
}
