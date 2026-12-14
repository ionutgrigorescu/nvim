-- The Python environment the shell activated before starting Neovim, used by
-- the provider (options.lua), pyright (plugins/lsp.lua), neotest and molten.
-- nvim-dap-python checks the same two variables itself.
local M = {}

-- Prefix of the active environment: $VIRTUAL_ENV, else an activated conda
-- environment ($CONDA_PREFIX) other than base, which conda may activate in
-- every shell. nil when neither.
function M.active_env()
  local venv = vim.env.VIRTUAL_ENV
  if venv and venv ~= "" then return venv end
  local conda = vim.env.CONDA_PREFIX
  if conda and conda ~= "" and vim.env.CONDA_DEFAULT_ENV ~= "base" then return conda end
end

-- True when prefix is a conda environment (not a venv).
function M.is_conda(prefix)
  return vim.uv.fs_stat(prefix .. "/conda-meta") ~= nil
end

return M
