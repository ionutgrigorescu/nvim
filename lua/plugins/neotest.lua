-- Test runner UI: per-test pass/fail signs in the gutter, a summary tree,
-- inline failure diagnostics, and "debug nearest test" through nvim-dap.
-- Python adapter uses pytest (or unittest if pytest isn't installed).

-- Same interpreter resolution order as the debugger (plugins/dap.lua):
-- activated env ($VIRTUAL_ENV or conda, config/python.lua) > venv-selector
-- choice > venv/.venv next to file or cwd > python3
local function project_python()
  local active = require("config.python").active_env()
  if active then return active .. "/bin/python" end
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

return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
    "nvim-neotest/neotest-python",
  },
  keys = {
    { "<leader>tt", function() require("neotest").run.run() end,                               desc = "Test nearest" },
    { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end,             desc = "Test file" },
    { "<leader>ta", function() require("neotest").run.run(vim.fn.getcwd()) end,                desc = "Test all (cwd)" },
    { "<leader>tr", function() require("neotest").run.run_last() end,                          desc = "Re-run last test" },
    { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end,           desc = "Debug nearest test" },
    { "<leader>tx", function() require("neotest").run.stop() end,                              desc = "Stop tests" },
    { "<leader>ts", function() require("neotest").summary.toggle() end,                        desc = "Toggle test summary" },
    { "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Show test output" },
    { "<leader>tO", function() require("neotest").output_panel.toggle() end,                   desc = "Toggle test output panel" },
    { "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end,        desc = "Watch file (re-run on save)" },
    { "]t", function() require("neotest").jump.next({ status = "failed" }) end,                desc = "Next failed test" },
    { "[t", function() require("neotest").jump.prev({ status = "failed" }) end,                desc = "Previous failed test" },
  },
  config = function()
    require("neotest").setup({
      adapters = {
        require("neotest-python")({
          runner = "pytest",
          python = project_python,
          dap = { justMyCode = false },
          -- Show full assertion diffs in the output
          args = { "-vv" },
        }),
      },
      status = { virtual_text = false },
      output = { open_on_run = false },
      quickfix = { enabled = false },
      summary = {
        open = "botright vsplit | vertical resize 45",
        -- Enter jumps to the test (default was "expand", a no-op on a leaf);
        -- Tab expands/collapses. Other defaults: r run, d debug, o output,
        -- u stop, w watch, m mark, R run marked, e expand all, ? help.
        mappings = {
          jumpto = { "<CR>", "i" },
          expand = { "<Tab>", "<2-LeftMouse>" },
        },
      },
    })
  end,
}
