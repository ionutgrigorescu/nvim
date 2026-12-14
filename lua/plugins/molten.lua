-- Jupyter-kernel execution inside Neovim (molten.nvim) with text outputs
-- below each `# %%` cell, and, when jupytext is installed, transparent
-- .ipynb <-> percent-script editing via jupytext.nvim.
--
-- Requirements:
--   * the Python provider (see options.lua) with pynvim, jupyter_client and
--     nbformat; jupytext optional
--   * per project: ipykernel in its environment (pip in a venv, conda
--     install in a conda env), then register it:
--       <env>/bin/python -m ipykernel install --user --name <project>
--     and start it with :MoltenInit <project> (or <leader>mi).
--     <leader>mK does both from inside Neovim for the current environment.

-- jupytext from the provider venv, else from PATH (e.g. a conda env).
local provider_jupytext = vim.fn.expand("~/.local/share/nvim/venv/bin/jupytext")
local jupytext = vim.fn.executable(provider_jupytext) == 1 and provider_jupytext
  or vim.fn.exepath("jupytext")

-- Boundaries of the `# %%` cell containing the cursor (1-based, inclusive),
-- excluding the delimiter line itself.
local function current_cell()
  local lnum = vim.api.nvim_win_get_cursor(0)[1]
  local last = vim.api.nvim_buf_line_count(0)
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local function is_delim(i) return lines[i] and lines[i]:match("^# %%%%") ~= nil end
  local start = lnum
  while start > 1 and not is_delim(start) do start = start - 1 end
  if is_delim(start) then start = start + 1 end
  local stop = lnum
  if is_delim(lnum) then stop = lnum + 1 end
  while stop < last and not is_delim(stop + 1) do stop = stop + 1 end
  if stop > last then stop = last end
  return start, stop
end

local function run_cell()
  local s, e = current_cell()
  if s > e then return end
  vim.fn.MoltenEvaluateRange(s, e)
end

local function run_cell_and_next()
  run_cell()
  vim.fn.search("^# %%", "W")
end

-- Molten resolves "the current cell" from the cursor in the *code* buffer.
-- If you are inside the floating output window (after <leader>mo), hop back
-- to the code window first so popup / browser commands find the cell.
local function from_code_window(cmd)
  return function()
    if vim.bo.filetype == "molten_output" then vim.cmd("wincmd p") end
    vim.cmd(cmd)
  end
end

-- Interpreter of the project, same order as the debugger and neotest:
-- activated env ($VIRTUAL_ENV or conda, config/python.lua) > venv-selector
-- choice > venv/.venv/env/.env found upward from
-- the file (stopping at $HOME) > the same names in the cwd. nil if none.
local function project_python()
  local names = { "venv", ".venv", "env", ".env" }
  local candidates = {}
  local active = require("config.python").active_env()
  if active then table.insert(candidates, active .. "/bin/python") end
  local ok, chosen = pcall(function() return require("venv-selector").python() end)
  if ok and chosen and chosen ~= "" then table.insert(candidates, chosen) end
  local start = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  for _, dir in ipairs(vim.fs.find(names, { path = start, upward = true, type = "directory", limit = 2, stop = vim.env.HOME })) do
    table.insert(candidates, dir .. "/bin/python")
  end
  for _, dir in ipairs(names) do table.insert(candidates, vim.fn.getcwd() .. "/" .. dir .. "/bin/python") end
  for _, py in ipairs(candidates) do
    if vim.fn.executable(py) == 1 then return py end
  end
end

-- <leader>mK: register the project environment as a Jupyter kernelspec
-- (`python -m ipykernel install --user --name <name>`), installing ipykernel
-- into it first if it is missing (conda install in a conda env, pip in a
-- venv), then offer to :MoltenInit it.
local function register_kernel()
  local py = project_python()
  if not py then
    vim.notify("No Python environment found: activate one (venv or conda) before starting Neovim, create venv/.venv, or pick one with <leader>vs.", vim.log.levels.ERROR)
    return
  end
  local venv_root = vim.fs.dirname(vim.fs.dirname(py))
  local conda = require("config.python").is_conda(venv_root)
  -- Default kernel name: a conda env's own name (e.g. dev), else the
  -- project folder that holds the venv.
  local default = conda and vim.fs.basename(venv_root) or vim.fs.basename(vim.fs.dirname(venv_root))

  local function run(cmd, on_ok)
    vim.system(cmd, { text = true }, function(res)
      vim.schedule(function()
        if res.code ~= 0 then
          vim.notify(table.concat(cmd, " ") .. "\n" .. (res.stderr or ""), vim.log.levels.ERROR)
          return
        end
        on_ok(res)
      end)
    end)
  end

  local function install(name)
    vim.notify("Registering kernel '" .. name .. "' from " .. py)
    run({ py, "-m", "ipykernel", "install", "--user", "--name", name, "--display-name", "Python (" .. name .. ")" },
      function(res)
        vim.notify(vim.trim(res.stdout or ""), vim.log.levels.INFO)
        vim.ui.select({ "Yes", "No" }, { prompt = "Start kernel '" .. name .. "' now?" }, function(choice)
          if choice == "Yes" then vim.cmd("MoltenInit " .. name) end
        end)
      end)
  end

  vim.ui.input({ prompt = "Kernel name: ", default = default }, function(name)
    if not name or name == "" then return end
    -- jupyter lowercases kernelspec names and allows only [a-z0-9._-]
    name = name:lower():gsub("[^%w%._%-]", "-")
    vim.system({ py, "-c", "import ipykernel" }, { text = true }, function(res)
      vim.schedule(function()
        if res.code == 0 then return install(name) end
        local cmd, how
        if conda then
          local conda_exe = vim.env.CONDA_EXE or vim.fn.exepath("conda")
          if conda_exe == "" then
            vim.notify("ipykernel is missing in " .. venv_root .. " and no conda command was found. Run: conda install -p " .. venv_root .. " ipykernel", vim.log.levels.ERROR)
            return
          end
          cmd, how = { conda_exe, "install", "-y", "-p", venv_root, "ipykernel" }, "conda install"
        else
          cmd, how = { py, "-m", "pip", "install", "ipykernel" }, "pip install"
        end
        vim.ui.select({ "Yes", "No" }, { prompt = "ipykernel is not installed in " .. venv_root .. ". " .. how .. " it?" },
          function(choice)
            if choice ~= "Yes" then return end
            vim.notify("Installing ipykernel into " .. venv_root .. " …")
            run(cmd, function() install(name) end)
          end)
      end)
    end)
  end)
end

-- <leader>mi: start a kernel for this buffer. Every :MoltenInit attaches one
-- more kernel to the buffer, and with two attached molten asks "Please select
-- a kernel" on every single evaluation, so refuse when one is already there.
local function init_kernel()
  local attached = vim.fn.MoltenRunningKernels(true)
  if #attached > 0 then
    vim.notify(
      "Kernel already attached to this buffer: " .. table.concat(attached, ", ")
        .. "\n<leader>mR restarts it, <leader>mD shuts it down, :MoltenInit <name> adds a second one on purpose.",
      vim.log.levels.WARN)
    return
  end
  vim.cmd("MoltenInit")
end

-- <leader>mo: molten anchors the output float to the line *below* the cell.
-- When that line is at (or past) the bottom of the window the float is never
-- opened, and molten 1.9.2 then crashes trying to focus it
-- (E5555 "Wrong type for argument 1 when calling nvim_set_current_win").
-- Scroll the window so there is room under the cell before entering.
local function enter_output()
  if vim.bo.filetype == "molten_output" then return end
  local _, cell_end = current_cell()
  local height = vim.api.nvim_win_get_height(0)
  local want = math.min((vim.g.molten_output_win_max_height or 20) + 2, math.floor(height / 2))
  local row = vim.fn.screenpos(0, cell_end, 1).row
  local win_top = vim.fn.win_screenpos(0)[1]
  local row_in_win = (row > 0) and (row - win_top + 1) or height -- 0 = off screen
  if height - row_in_win < want then
    local view = vim.fn.winsaveview()
    view.topline = math.max(1, cell_end - (height - want) + 1)
    vim.fn.winrestview(view)
  end
  local ok = pcall(vim.cmd, "noautocmd MoltenEnterOutput")
  if not ok then
    vim.notify("Molten: no room for the output window below this cell; scroll up (zt) and retry.", vim.log.levels.WARN)
  end
end

-- Inside the output window: q leaves it (yank / search / visual work as usual).
vim.api.nvim_create_autocmd("FileType", {
  pattern = "molten_output",
  callback = function(args)
    vim.keymap.set("n", "q", "<cmd>quit<CR>", { buffer = args.buf, desc = "Leave output window" })
  end,
})

return {
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    build = ":UpdateRemotePlugins",
    ft = { "python", "markdown", "quarto" },
    init = function()
      -- Jupyter writes each kernel's connection file into its runtime dir
      -- but doesn't create the dir; without it every kernel fails to start
      -- ("No such file or directory: ~/.local/share/jupyter/runtime/...").
      local runtime = vim.env.JUPYTER_RUNTIME_DIR
      if not runtime or runtime == "" then
        local data = vim.env.JUPYTER_DATA_DIR
        if not data or data == "" then
          data = vim.fn.has("mac") == 1 and vim.fn.expand("~/Library/Jupyter")
            or ((vim.env.XDG_DATA_HOME or vim.fn.expand("~/.local/share")) .. "/jupyter")
        end
        runtime = data .. "/runtime"
      end
      vim.fn.mkdir(runtime, "p", "0700")
      vim.g.molten_auto_open_output = false -- outputs appear as virtual text...
      vim.g.molten_virt_text_output = true  -- ...below the cell
      vim.g.molten_virt_lines_off_by_1 = true
      -- One <leader>mo opens the output window AND moves into it (default is
      -- "open_then_enter", which needs two presses).
      vim.g.molten_enter_output_behavior = "open_and_enter"
      vim.g.molten_wrap_output = true
      vim.g.molten_output_win_max_height = 20
    end,
    keys = {
      { "<leader>mi", init_kernel,                       desc = "Init kernel (pick)" },
      { "<leader>mK", register_kernel,                   desc = "Register Python env as Jupyter kernel" },
      { "<leader>mc", run_cell,                          desc = "Run cell" },
      { "<leader>mj", run_cell_and_next,                 desc = "Run cell and go to next (Shift-Enter)" },
      { "<leader>ml", ":MoltenEvaluateLine<CR>",         desc = "Run line" },
      { "<leader>mv", ":<C-u>MoltenEvaluateVisual<CR>gv<Esc>", mode = "v", desc = "Run selection" },
      { "<leader>me", ":MoltenEvaluateOperator<CR>",     desc = "Run motion / text object" },
      { "<leader>mr", ":MoltenReevaluateCell<CR>",       desc = "Re-run cell under cursor" },
      { "<leader>ma", ":MoltenReevaluateAll<CR>",        desc = "Re-run all cells" },
      { "<leader>mo", enter_output,                      desc = "Enter output window" },
      { "<leader>mh", ":MoltenHideOutput<CR>",           desc = "Hide output" },
      { "<leader>ms", ":MoltenShowOutput<CR>",           desc = "Show output" },
      { "<leader>md", ":MoltenDelete<CR>",               desc = "Delete cell output" },
      { "<leader>mx", ":MoltenInterrupt<CR>",            desc = "Interrupt kernel" },
      { "<leader>mR", ":MoltenRestart!<CR>",             desc = "Restart kernel (clear outputs)" },
      { "<leader>mD", ":MoltenDeinit<CR>",               desc = "Shut down this buffer's kernel(s)" },
      { "<leader>mb", from_code_window("MoltenOpenInBrowser"), desc = "Open HTML output in browser" },
      { "<leader>mI", ":MoltenInfo<CR>",                 desc = "Kernel info" },
      { "]%", function() vim.fn.search("^# %%", "W") end,  desc = "Next cell" },
      { "[%", function() vim.fn.search("^# %%", "bW") end, desc = "Previous cell" },
    },
  },

  -- Open .ipynb as a percent-format Python buffer; converted back on save.
  -- Only when jupytext is installed; otherwise .ipynb opens as JSON.
  {
    "GCBallesteros/jupytext.nvim",
    cond = jupytext ~= "",
    lazy = false, -- must be loaded before the first .ipynb BufReadCmd
    opts = {
      jupytext = jupytext,
      style = "percent",
      output_extension = "py",
      force_ft = "python",
    },
  },
}
