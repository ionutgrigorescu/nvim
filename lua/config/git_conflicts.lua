-- <leader>gM: resolve conflicts (merge, rebase, cherry-pick, stash pop) in
-- Diffview's merge tool, laid out by gitui.lua (diff3_mixed):
--   OURS (top left) | THEIRS (top right)
--   the merged file (bottom), which is what gets saved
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

-- What to run once every conflict is resolved and staged.
local function next_step(cwd)
  local gitdir = git({ "rev-parse", "--absolute-git-dir" }, cwd) or ""
  local function has(name) return vim.uv.fs_stat(gitdir .. "/" .. name) ~= nil end
  if has("rebase-merge") or has("rebase-apply") then
    return "a rebase: then :G rebase --continue (or :G rebase --abort).\n"
      .. "In a rebase OURS is the branch you rebase onto, THEIRS your own commit."
  elseif has("MERGE_HEAD") then
    return "a merge: then <leader>gc to commit (or :G merge --abort)."
  elseif has("CHERRY_PICK_HEAD") then
    return "a cherry-pick: then :G cherry-pick --continue."
  elseif has("REVERT_HEAD") then
    return "a revert: then :G revert --continue."
  end
  return "probably a stash pop/apply: nothing to continue. THEIRS is your stash.\n"
    .. "The stash was kept; <leader>gzd drops it once you are happy."
end

function M.open()
  local cwd = dir()
  local files = git({ "diff", "--name-only", "--diff-filter=U" }, cwd)
  if files == nil then
    vim.notify("Not in a git repository", vim.log.levels.WARN, { title = "conflicts" })
    return
  end
  if files == "" then
    vim.notify("No conflicts", vim.log.levels.INFO, { title = "conflicts" })
    return
  end
  local n = #vim.split(files, "\n")
  vim.cmd("DiffviewOpen")
  vim.notify(
    n .. " file(s) with conflicts, from " .. next_step(cwd) .. "\n"
      .. "]x / [x next / previous conflict; <leader>co / ct / cb / ca take ours / theirs / base / all,\n"
      .. "dx none; :w, then - in the file list (left) stages it as resolved. <leader>gq closes.",
    vim.log.levels.INFO, { title = "conflicts" })
end

return M
