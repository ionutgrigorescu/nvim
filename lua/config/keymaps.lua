local map = vim.keymap.set

-- Visual Indenting
map("v", "<", "<gv^", { desc = "Indent left (keep selection)" })
map("v", ">", ">gv^", { desc = "Indent right (keep selection)" })

-- Clear Search Highlight
map("n", "<C-h>", ":noh<CR>", { silent = true, desc = "Clear search highlight" })

-- Fold/Unfold code blocks with Spacebar (Fixed Case)
map("n", "<Space>", "za", { desc = "Toggle code fold" })

-- Formatting (<leader>F) is defined in plugins/format.lua (conform.nvim):
-- isort + black for Python, language server fallback for everything else.

-- Diagnostic / Error Navigation
map("n", "gl", vim.diagnostic.open_float, { desc = "Show full diagnostic error" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show full diagnostic error" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous error" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next error" })

-- Copy diagnostics to the system clipboard. On the current line if any are
-- there, otherwise every diagnostic in the buffer.
map("n", "<leader>cd", function()
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diags = vim.diagnostic.get(0, { lnum = line })
  local scope = "line"
  if vim.tbl_isempty(diags) then
    diags = vim.diagnostic.get(0)
    scope = "buffer"
  end
  if vim.tbl_isempty(diags) then
    vim.notify("No diagnostics to copy", vim.log.levels.INFO)
    return
  end
  local out = vim.tbl_map(function(d)
    return string.format("%d:%d: %s", d.lnum + 1, d.col + 1, d.message)
  end, diags)
  local text = table.concat(out, "\n")
  vim.fn.setreg("+", text)
  vim.notify(string.format("Copied %d %s diagnostic(s) to clipboard", #diags, scope))
end, { desc = "Copy diagnostics (line/buffer) to clipboard" })

-- File Utilities
map("n", "<leader>tb", "<cmd>AerialToggle!<CR>", { desc = "Toggle Code Outline" })
map("n", "<leader>tl", "<cmd>TodoTelescope<CR>", { desc = "Search Workspace TODOs" })

-- Modern File Explorer (NvimTree)
map("n", "<leader>nt", ":NvimTreeToggle<CR>", { desc = "Toggle File Tree" })
map("n", "<leader>nf", ":NvimTreeFindFile<CR>", { desc = "Find current file in tree" })

-- Modern Fuzzy Finder (Telescope)
map("n", "<leader>ff", ":Telescope find_files<CR>", { desc = "Find Files" })
map("n", "<leader>fg", ":Telescope live_grep<CR>", { desc = "Live Grep (Search contents)" })
map("n", "<leader>fb", ":Telescope buffers<CR>", { desc = "Search Open Buffers" })
map("n", "<leader>fh", ":Telescope help_tags<CR>", { desc = "Search Help Manuals" })
-- Same, but including git-ignored and hidden files (venvs, build output,
-- ...); .git itself stays out.
local all_files = { "--no-ignore", "--hidden", "--glob", "!.git/" }
map("n", "<leader>fF", function()
  require("telescope.builtin").find_files({ find_command = vim.list_extend({ "rg", "--files" }, all_files) })
end, { desc = "Find Files (incl. ignored/hidden)" })
map("n", "<leader>fG", function()
  require("telescope.builtin").live_grep({ additional_args = all_files })
end, { desc = "Live Grep (incl. ignored/hidden)" })

-- Navigation
map("n", "<C-Left>", "b")
map("n", "<C-Right>", "w")

-- Terminal shortcuts
map("n", "<leader>tv", ":vnew<CR>:terminal<CR>", { desc = "Terminal (vertical)" })
map("n", "<leader>th", ":new<CR>:terminal<CR>", { desc = "Terminal (horizontal)" })
-- Leave terminal insert mode with a double Escape (single Esc still reaches
-- the program, e.g. a REPL's vi-mode)
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
map("n", "<leader>ipdb", "^iimport ipdb; ipdb.set_trace(context=10)<CR><ESC>", { desc = "Insert ipdb breakpoint" })

-- Tabs, under <leader>T
map("n", "<leader>Tn", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<leader>Tp", "<cmd>tabprevious<CR>", { desc = "Previous tab" })
map("n", "<leader>Tb", "g<Tab>", { desc = "Back to the last used tab" })
map("n", "<leader>Tt", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<leader>Tc", "<cmd>tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>To", "<cmd>tabonly<CR>", { desc = "Close the other tabs" })
map("n", "<leader>T>", "<cmd>tabmove +1<CR>", { desc = "Move tab right" })
map("n", "<leader>T<", "<cmd>tabmove -1<CR>", { desc = "Move tab left" })
for i = 1, 9 do
  map("n", "<leader>T" .. i, "<cmd>tabnext " .. i .. "<CR>", { desc = "Go to tab " .. i })
end

-- git stash (<leader>gz), in the repository of the current file
local function stash(fn, ...)
  local args = { ... }
  return function() require("config.git_stash")[fn](unpack(args)) end
end
map("n", "<leader>gzz", stash("push"), { desc = "Stash changes (asks for a message)" })
map("n", "<leader>gzu", stash("push", { "--include-untracked" }), { desc = "Stash changes + untracked files" })
map("n", "<leader>gzs", stash("push", { "--staged" }), { desc = "Stash only staged changes" })
map("n", "<leader>gzp", stash("pop"), { desc = "Pop latest stash" })
map("n", "<leader>gza", stash("apply"), { desc = "Apply latest stash (keep it)" })
map("n", "<leader>gzd", stash("drop"), { desc = "Drop latest stash (asks)" })
map("n", "<leader>gzl", stash("list"), { desc = "List stashes (Enter applies)" })
map("n", "<leader>gzv", stash("view"), { desc = "View stashes in Diffview" })
