-- <Space> in YAML: hide the rest of the block the cursor line belongs to,
-- keeping the line that owns the block (the list item or the parent key):
--   steps:
--     - task: Bash@3        <Space> here: hides the items, "steps:" stays
--       displayName: Run    <Space> here: hides the item's keys, "- task" stays
--       inputs:             <Space> here: same as on displayName
--         script: echo hi   <Space> here: hides inputs' keys, "inputs:" stays
-- On a folded line, <Space> unfolds it. Top-level lines (no owner) do nothing.
--
-- Treesitter's folds always start on the owner line itself, so YAML windows
-- use manual folds instead, made by <Space> (zc/zo/zR/zM work on them too).
-- Without the YAML parser, <Space> keeps the plain toggle (za).

local buf = vim.api.nvim_get_current_buf()
local OWNER = { block_mapping_pair = true, block_sequence_item = true }

-- Treesitter's FileType handler sets expression folding after this file runs.
local win = vim.api.nvim_get_current_win()
vim.schedule(function()
  if not (vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf) then return end
  if not vim.treesitter.highlighter.active[buf] then return end
  vim.wo[win][0].foldmethod = "manual"
  vim.api.nvim_win_call(win, function() vim.cmd("normal! zE") end)
end)

-- First and last line (1-based) of the pair or list item that contains line
-- `lnum` and starts on an earlier line, or nil.
local function owner_range(lnum)
  local col = vim.fn.getline(lnum):find("%S")
  if not col then return nil end
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = buf, pos = { lnum - 1, col - 1 } })
  if not ok then return nil end
  while node do
    local srow, _, erow, ecol = node:range()
    if OWNER[node:type()] and srow < lnum - 1 then
      if ecol == 0 then erow = erow - 1 end -- ends at the start of the next line
      return srow + 1, erow + 1
    end
    node = node:parent()
  end
end

local function toggle()
  if vim.wo.foldmethod ~= "manual" then
    pcall(vim.cmd, "normal! za")
    return
  end
  local lnum = vim.fn.line(".")
  if vim.fn.foldclosed(lnum) ~= -1 then
    vim.cmd("normal! zd") -- unfold and forget the fold
    return
  end
  local owner, last = owner_range(lnum)
  if not owner or last <= owner then return end
  vim.cmd(string.format("%d,%dfold", owner + 1, last))
end

vim.keymap.set("n", "<Space>", toggle, { buffer = buf, desc = "Fold the block this line is in" })
