-- git stash from Neovim, for the repository of the current file (or of the
-- working directory). Keys in config/keymaps.lua, under <leader>gz.
local M = {}

-- Folder to run git in: the current file's, else the working directory.
local function dir()
  local file = vim.api.nvim_buf_get_name(0)
  if file ~= "" and vim.bo.buftype == "" then
    local d = vim.fs.dirname(file)
    if vim.fn.isdirectory(d) == 1 then return d end
  end
  return vim.fn.getcwd()
end

-- Run `git <args>`, report its output, reload the buffers changed on disk.
local function git(args)
  local res = vim.system(vim.list_extend({ "git" }, args), { cwd = dir(), text = true }):wait()
  local out = vim.trim((res.stdout or "") .. "\n" .. (res.stderr or ""))
  if out == "" then out = "git stash " .. args[2] .. ": done" end
  vim.notify(out, res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR, { title = "git stash" })
  vim.cmd("checktime")
  return res.code == 0
end

-- Stash, asking for a message (empty: git's default "WIP on <branch>").
-- extra: e.g. { "--include-untracked" } or { "--staged" }.
function M.push(extra)
  vim.cmd("silent! wall") -- stash what is on screen, not the last save
  vim.ui.input({ prompt = "Stash message (empty = default): " }, function(msg)
    if msg == nil then return end -- Esc
    local args = { "stash", "push" }
    vim.list_extend(args, extra or {})
    if vim.trim(msg) ~= "" then vim.list_extend(args, { "-m", msg }) end
    git(args)
  end)
end

-- --quiet: without it git prints a whole `git status`.
function M.pop() git({ "stash", "pop", "--quiet" }) end
function M.apply() git({ "stash", "apply", "--quiet" }) end

function M.drop()
  local top = vim.trim(vim.fn.system({ "git", "-C", dir(), "stash", "list", "-1" }))
  if top == "" then
    vim.notify("No stashes", vim.log.levels.INFO, { title = "git stash" })
    return
  end
  if vim.fn.confirm("Drop " .. top .. "?", "&Yes\n&No", 2) == 1 then
    git({ "stash", "drop" })
  end
end

-- All stashes with a diff preview; <CR> applies the selected one.
function M.list()
  require("telescope.builtin").git_stash({ cwd = dir() })
end

-- All stashes in Diffview, one entry per stash, every changed file.
function M.view()
  vim.cmd("DiffviewFileHistory -g --range=stash")
end

return M
