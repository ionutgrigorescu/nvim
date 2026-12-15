-- Keep the file tree on the far left and the outline (aerial, <leader>tb) on
-- the far right, full height, at a fixed width, whatever happens to the other
-- windows (<C-w>H/J/K/L, splits, <C-w>=, closing windows). After any layout
-- change the sidebars are moved back to their edge and resized.
local M = {}

M.left = { filetype = "NvimTree", width = 35 }
M.right = { filetype = "aerial", width = 40 }

local function find(ft)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == ""
      and vim.bo[vim.api.nvim_win_get_buf(win)].filetype == ft then
      return win
    end
  end
end

-- Is `win` the whole leftmost / rightmost column of the tab?
local function at_edge(win, side)
  local layout = vim.fn.winlayout()
  if layout[1] ~= "row" then return false end
  local kids = layout[2]
  local edge = side == "left" and kids[1] or kids[#kids]
  return edge[1] == "leaf" and edge[2] == win
end

local busy = false
local function pin(spec, side)
  local win = find(spec.filetype)
  if not win then return end
  -- Alone in the tab (other windows closed): nothing to pin against.
  if #vim.tbl_filter(function(w) return vim.api.nvim_win_get_config(w).relative == "" end,
    vim.api.nvim_tabpage_list_wins(0)) < 2 then return end
  if not at_edge(win, side) then
    vim.api.nvim_win_call(win, function() vim.cmd("wincmd " .. (side == "left" and "H" or "L")) end)
  end
  vim.wo[win].winfixwidth = true
  if vim.api.nvim_win_get_width(win) ~= spec.width then
    vim.api.nvim_win_set_width(win, spec.width)
  end
end

function M.fix()
  if busy then return end
  busy = true
  pcall(pin, M.left, "left")
  pcall(pin, M.right, "right")
  busy = false
end

function M.setup()
  local scheduled = false
  -- SafeState (Neovim idle, waiting for a key) catches moves that resize
  -- nothing, e.g. <C-w>L of a window as wide as before; the check is cheap.
  vim.api.nvim_create_autocmd({ "WinNew", "WinClosed", "WinResized", "BufWinEnter", "VimResized", "TabEnter", "SafeState" }, {
    group = vim.api.nvim_create_augroup("pinned_sidebars", { clear = true }),
    callback = function()
      if scheduled or busy then return end
      scheduled = true
      vim.schedule(function()
        scheduled = false
        M.fix()
      end)
    end,
  })
end

return M
