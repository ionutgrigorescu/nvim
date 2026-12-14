-- Python debugging: breakpoints, stepping, variable inspection and a REPL
-- inside Neovim, instead of hand-inserted ipdb.set_trace() calls.
-- Needs debugpy in the python3 on PATH (or vim.g.debugpy_python, see below).
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "mfussenegger/nvim-dap-python",
      -- Variable values shown inline (end of line) while stopped; changed
      -- values are highlighted. <leader>dv toggles it.
      {
        "theHamsta/nvim-dap-virtual-text",
        opts = {
          virt_text_pos = "eol",
          highlight_new_as_changed = true,
          all_frames = false,
        },
      },
    },
    -- Stepping keys follow pdb's letters under <leader>d: n(ext) s(tep)
    -- o(ut) c(ontinue), with j/k to move down/up the call stack. F5 is kept
    -- as a convenience; the other F-keys clash with macOS media/fn keys.
    keys = {
      { "<F5>",       function() require("dap").continue() end,          desc = "Debug: start / continue" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function()
          require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end, desc = "Conditional breakpoint" },
      { "<leader>dc", function() require("dap").continue() end,          desc = "Start / continue (pdb: c)" },
      { "<leader>dn", function() require("dap").step_over() end,         desc = "Next line (pdb: n)" },
      { "<leader>ds", function() require("dap").step_into() end,         desc = "Step into (pdb: s)" },
      { "<leader>do", function() require("dap").step_out() end,          desc = "Step out / return (pdb: r)" },
      { "<leader>dk", function() require("dap").up() end,                desc = "Frame up (pdb: u)" },
      { "<leader>dj", function() require("dap").down() end,              desc = "Frame down (pdb: d)" },
      { "<leader>dh", function() require("dap").run_to_cursor() end,     desc = "Run to cursor (pdb: until)" },
      { "<leader>dr", function()
          -- Jump to the REPL pane dap-ui already shows (cursor at the prompt,
          -- ready to type); only open a new split if none is visible.
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dap-repl" then
              vim.api.nvim_set_current_win(win)
              vim.cmd("normal! G")
              vim.cmd("startinsert!")
              return
            end
          end
          require("dap").repl.open()
        end, desc = "Go to debug REPL" },
      { "<leader>dl", function() require("dap").run_last() end,          desc = "Run last debug session" },
      { "<leader>dq", function() require("dap").terminate(); require("dapui").close() end, desc = "Terminate session and close UI" },
      { "<leader>du", function() require("dapui").toggle() end,          desc = "Toggle debug UI" },
      -- enter = true: the cursor goes into the float right away (j/k move,
      -- <CR> expands a member, e edits, q closes)
      { "<leader>dK", function() require("dapui").eval(nil, { enter = true }) end, desc = "Evaluate under cursor", mode = { "n", "v" } },
      { "<leader>dm", function() require("dap-python").test_method() end, desc = "Debug nearest test method" },
      { "<leader>df", function() require("dap-python").test_class() end,  desc = "Debug nearest test class" },
      { "<leader>dv", "<cmd>DapVirtualTextToggle<CR>", desc = "Toggle inline variable values" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")

      -- debugpy provides the adapter: the python3 on PATH (e.g. a conda env
      -- with debugpy), or vim.g.debugpy_python if set (an interpreter that
      -- has debugpy). The program itself runs under
      -- the project interpreter, resolved in this order:
      --   $VIRTUAL_ENV / $CONDA_PREFIX (dap-python built-in)
      --   > venv chosen with <leader>vs (venv-selector)
      --   > venv/.venv/env/.env next to the file or cwd
      --   > python3 on PATH
      -- Without this, a file outside any venv would run under the adapter's
      -- own interpreter, which may lack your project's packages (e.g. pytest).
      local dap_python = require("dap-python")
      dap_python.setup(vim.g.debugpy_python or vim.fn.exepath("python3"))
      dap_python.test_runner = "pytest"
      -- .vscode/launch.json inputs that run a shell command (Tasks Shell
      -- Input, e.g. a debug port from `docker ps`); see config/vscode_inputs.lua
      require("config.vscode_inputs").setup_dap()
      dap_python.resolve_python = function()
        local ok, venv = pcall(function() return require("venv-selector").python() end)
        if ok and venv and venv ~= "" then return venv end
        for _, root in ipairs({ vim.fn.expand("%:p:h"), vim.fn.getcwd() }) do
          for _, dir in ipairs({ "venv", ".venv", "env", ".env" }) do
            local py = root .. "/" .. dir .. "/bin/python"
            if vim.fn.executable(py) == 1 then return py end
          end
        end
        return vim.fn.exepath("python3")
      end

      -- pdb vocabulary in the debug REPL (<leader>dr): n, s, r, c, u, d, w, q...
      -- The built-in dot-commands (.next, .into, .up, ...) keep working.
      local function add(name, ...) vim.list_extend(dap.repl.commands[name], { ... }) end
      add("next_",    "n", "next")
      add("into",     "s", "step")
      add("out",      "r", "return")
      add("continue", "c", "cont", "continue")
      add("up",       "u", "up")
      add("down",     "d", "down")
      add("frames",   "w", "where", "bt")
      add("scopes",   "a", "args", "locals")
      add("exit",     "q", "quit")
      add("help",     "h", "?")
      -- pdb's `until`-style: run to the cursor line in the editor
      dap.repl.commands.custom_commands["until"] = function() dap.run_to_cursor() end
      dap.repl.commands.custom_commands["unt"] = function() dap.run_to_cursor() end

      dapui.setup()
      -- Open the UI when a session starts. It stays open afterwards so you can
      -- read the program / test output in the Console pane; close it with
      -- <leader>du, or <leader>dq which terminates and closes together.
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end

      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticInfo", linehl = "CursorLine" })
    end,
  },
}
