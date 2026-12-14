local opt = vim.opt

-- Basic Settings
opt.hidden = true
opt.shell = "/bin/bash"
opt.ruler = true
opt.number = true
opt.cursorline = true
opt.colorcolumn = "89"
opt.mouse = "a"
opt.redrawtime = 10000
opt.exrc = true
opt.secure = true
opt.completeopt = { "menuone", "noselect" } -- Cleaner for modern LSP
opt.signcolumn = "yes"      -- Always reserve the gutter so text doesn't shift when signs appear
opt.scrolloff = 8           -- Keep 8 lines of context above/below the cursor
opt.updatetime = 250        -- Faster CursorHold / gitsigns / swap updates (default 4000ms)
opt.undofile = true         -- Persist undo history across sessions
-- Over SSH with no local display there is no wl-copy/xclip, and Nvim only
-- falls back to OSC 52 on its own when 'clipboard' is empty. Opt in
-- explicitly so yanks reach the local terminal's clipboard (iTerm2 needs
-- "Applications in terminal may access clipboard" enabled). Pasting reads
-- Nvim's own unnamed register, because OSC 52 reads are slow or blocked in
-- most terminals; paste from the local machine with Cmd-V instead.
if vim.env.SSH_TTY and not vim.env.WAYLAND_DISPLAY and not vim.env.DISPLAY then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52 (copy only)",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end
opt.clipboard = "unnamedplus" -- Yank/paste through the system clipboard
opt.splitright = true       -- New vertical splits open to the right
opt.splitbelow = true       -- New horizontal splits open below

-- Tabs & Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.backspace = { "indent", "eol", "start" }

-- Search & Tags
opt.hlsearch = true
opt.ignorecase = true       -- Case-insensitive search...
opt.smartcase = true        -- ...unless the pattern contains an uppercase letter
opt.inccommand = "split"    -- Live preview of :s substitutions in a split

-- Folding: indent-based fallback; filetypes with a treesitter parser switch
-- to syntax-aware folds in plugins/treesitter.lua.
opt.foldenable = true
opt.foldmethod = "indent"
opt.foldlevel = 99
-- Language & Spelling
opt.spelllang = { "en", "ro" }

-- Theme & Colors
opt.termguicolors = true
opt.background = "dark"

-- Diagnostics: Neovim 0.11+ disables inline virtual text by default, so
-- errors only show as a gutter letter. Show the message inline for the
-- cursor line only, keeping the rest of the buffer uncluttered.
vim.diagnostic.config({
  virtual_text = { current_line = true },
  severity_sort = true,
})

-- Disable providers we don't use (silences :checkhealth and skips the probes)
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0


-- Bulletproof Python 3 host assignment
local nvim_provider_venv = vim.fn.expand("~/.local/share/nvim/venv/bin/python3")
local active_env = require("config.python").active_env()
if vim.fn.filereadable(nvim_provider_venv) == 1 then
  -- Always favor the isolated Neovim venv if configured
  vim.g.python3_host_prog = nvim_provider_venv
elseif active_env then
  -- Fallback to the activated environment ($VIRTUAL_ENV or a conda env)
  vim.g.python3_host_prog = active_env .. "/bin/python3"
else
  -- Ultimate baseline fallback
  vim.g.python3_host_prog = "python3"
end
