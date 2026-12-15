-- <leader>gP: push the current branch to a remote branch of the same name,
-- whatever it tracks. A branch made with
--   git checkout --track origin/main -b my_branch
-- goes to origin/my_branch (never origin/main) and keeps tracking
-- origin/main, so pulls still bring in main. On main/master it asks first.
local M = {}

local function dir()
  local file = vim.api.nvim_buf_get_name(0)
  if file ~= "" and vim.bo.buftype == "" and vim.fn.isdirectory(vim.fs.dirname(file)) == 1 then
    return vim.fs.dirname(file)
  end
  return vim.fn.getcwd()
end

local function git(args, cwd)
  local res = vim.system(vim.list_extend({ "git" }, args), { cwd = cwd, text = true }):wait()
  return res.code == 0 and vim.trim(res.stdout or "") or nil
end

function M.push()
  local cwd = dir()
  local branch = git({ "symbolic-ref", "--quiet", "--short", "HEAD" }, cwd)
  if not branch then
    vim.notify("Not on a branch (detached HEAD, or not a git repository)", vim.log.levels.WARN, { title = "push" })
    return
  end
  -- The remote the branch pulls from (usually origin), else origin.
  local remote = git({ "config", "branch." .. branch .. ".remote" }, cwd)
  if not remote or remote == "" or remote == "." then remote = "origin" end
  if branch == "main" or branch == "master" then
    if vim.fn.confirm("You are on " .. branch .. ". Push it to " .. remote .. "/" .. branch .. "?", "&Yes\n&No", 2) ~= 1 then
      return
    end
  end
  vim.cmd("Git push " .. vim.fn.fnameescape(remote) .. " HEAD")
end

return M
