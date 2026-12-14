-- VS Code `inputs` of type "command" that run a shell command, as written by
-- the Tasks Shell Input extension:
--   { "id": "debugport", "type": "command", "command": "shellCommand.execute",
--     "args": { "command": "docker ps ...", "useFirstResult": true } }
-- VS Code runs them through the extension; nvim-dap and overseer skip them
-- and leave "${input:debugport}" in place. This runs args.command with sh and
-- uses its output: one line is used as is (also with useFirstResult), several
-- lines open a picker. args.cwd, args.env and args.fieldSeparator
-- ("value|label" lines) are honoured. Other "command" inputs (other
-- extensions) stay unsupported.
--
-- launch.json (nvim-dap): resolved when the debug adapter starts, i.e. after
-- a preLaunchTask has run (so `docker ps` sees the container it started).
-- tasks.json (overseer): resolved when the task is built.
local M = {}

local function notify(msg, level)
  vim.notify("VS Code input: " .. msg, level or vim.log.levels.WARN)
end

-- JSON with comments and trailing commas: overseer's JSON5 decoder if
-- available, else Neovim's (comments only).
local function decode(str)
  local ok, json = pcall(require, "overseer.json")
  if ok then return json.decode(str) end
  return vim.json.decode(str, { skip_comments = true })
end

local function read_json(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local str = f:read("*a")
  f:close()
  local ok, data = pcall(decode, str)
  if not ok or type(data) ~= "table" then return nil end
  return data
end

local function is_shell_input(input)
  return type(input) == "table" and input.type == "command"
    and input.command == "shellCommand.execute"
    and type(input.args) == "table" and type(input.args.command) == "string"
end

-- The common VS Code variables inside args.command / cwd / env.
local function expand(str)
  if type(str) ~= "string" then return str end
  local ws = vim.fn.getcwd()
  local vars = {
    workspaceFolder = ws,
    workspaceRoot = ws,
    workspaceFolderBasename = vim.fs.basename(ws),
    cwd = ws,
    userHome = vim.uv.os_homedir(),
    file = vim.fn.expand("%:p"),
    fileDirname = vim.fn.expand("%:p:h"),
    fileBasename = vim.fn.expand("%:t"),
    relativeFile = vim.fn.expand("%:."),
  }
  return (str:gsub("%${([%w_]+):?([^}]*)}", function(name, arg)
    if name == "env" then return os.getenv(arg) or "" end
    return vars[name]
  end))
end

-- One value from a list; a picker when there is more than one. Inside a
-- coroutine (nvim-dap) through vim.ui.select, otherwise inputlist().
local function choose(items, prompt)
  if #items == 1 then return items[1].value end
  local co, is_main = coroutine.running()
  if co and not is_main then
    vim.ui.select(items, {
      prompt = prompt,
      format_item = function(item) return item.label end,
    }, function(choice)
      vim.schedule(function() coroutine.resume(co, choice and choice.value) end)
    end)
    return coroutine.yield()
  end
  local lines = { prompt }
  for i, item in ipairs(items) do lines[#lines + 1] = i .. ". " .. item.label end
  local n = vim.fn.inputlist(lines)
  return items[n] and items[n].value
end

-- Run one input; returns its value, or nil (reported) on failure.
function M.run(input)
  local args = input.args
  local cmd = expand(args.command)
  local env
  if type(args.env) == "table" then
    env = {}
    for k, v in pairs(args.env) do env[k] = expand(v) end
  end
  local ok, res = pcall(function()
    return vim.system({ "sh", "-c", cmd }, {
      text = true,
      cwd = args.cwd and expand(args.cwd) or nil,
      env = env,
    }):wait()
  end)
  if not ok then
    notify(input.id .. ": " .. tostring(res), vim.log.levels.ERROR)
    return nil
  end
  if res.code ~= 0 then
    notify(input.id .. ": `" .. cmd .. "` failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
    return nil
  end
  local items = {}
  for line in (res.stdout or ""):gmatch("[^\r\n]+") do
    if line:match("%S") then
      local value, label = line, line
      if args.fieldSeparator then
        local parts = vim.split(line, args.fieldSeparator, { plain = true })
        value, label = parts[1], parts[2] or parts[1]
      end
      table.insert(items, { value = value, label = label })
    end
  end
  if #items == 0 then
    notify(input.id .. ": `" .. cmd .. "` printed nothing", vim.log.levels.ERROR)
    return nil
  end
  if args.useFirstResult then return items[1].value end
  return choose(items, input.description or args.description or ("Value for " .. input.id))
end

-- Replace placeholder..id.."}" in every string of value (tables recursively,
-- keys too), running each input once (cache).
local function substitute(value, defs, placeholder, cache)
  if type(value) == "table" then
    local out = {}
    for k, v in pairs(value) do
      out[substitute(k, defs, placeholder, cache)] = substitute(v, defs, placeholder, cache)
    end
    return setmetatable(out, getmetatable(value))
  end
  if type(value) ~= "string" or not value:find(placeholder, 1, true) then return value end
  local pattern = vim.pesc(placeholder) .. "([%w_%-]+)}"
  return (value:gsub(pattern, function(id)
    local def = defs[id]
    if not def then return nil end
    if cache[id] == nil then cache[id] = M.run(def) or false end
    return cache[id] or nil
  end))
end

-- Shell inputs of a parsed launch.json / tasks.json, by id.
local function shell_inputs(data)
  local defs = {}
  for _, input in ipairs(type(data) == "table" and data.inputs or {}) do
    if is_shell_input(input) then defs[input.id] = input end
  end
  return defs
end

-- ---------------------------------------------------------------- nvim-dap

local dap_defs = {}
local DAP_PLACEHOLDER = "${shellinput:"

local function resolve_dap_config(config)
  if vim.tbl_isempty(dap_defs) then return end
  local cache = {}
  for k, v in pairs(config) do
    config[k] = substitute(v, dap_defs, DAP_PLACEHOLDER, cache)
  end
end

-- Call after the adapters are defined (dap-python's setup).
function M.setup_dap()
  local dap = require("dap")
  local vscode = require("dap.ext.vscode")

  -- launch.json: take the shell inputs out, so nvim-dap neither warns about
  -- them nor tries to resolve them, and mark their uses with a placeholder
  -- that the adapter wrapper below fills in.
  vscode.json_decode = function(str)
    local data = decode(str)
    if type(data) ~= "table" then return data end
    dap_defs = shell_inputs(data)
    if vim.tbl_isempty(dap_defs) then return data end
    data.inputs = vim.tbl_filter(function(input) return not dap_defs[input.id] end, data.inputs)
    local function mark(value)
      if type(value) == "table" then
        local out = {}
        for k, v in pairs(value) do out[mark(k)] = mark(v) end
        return out
      end
      if type(value) ~= "string" then return value end
      return (value:gsub("%${input:([%w_%-]+)}", function(id)
        if dap_defs[id] then return DAP_PLACEHOLDER .. id .. "}" end
      end))
    end
    data.configurations = mark(data.configurations or {})
    return data
  end

  -- The adapter is started after the on_config listeners, which include
  -- overseer's preLaunchTask: the latest point to run the inputs. nvim-dap
  -- passes the same config table on to the session, so it is filled in place.
  for name, adapter in pairs(dap.adapters) do
    dap.adapters[name] = function(callback, config, parent)
      resolve_dap_config(config)
      if type(adapter) == "function" then
        return adapter(callback, config, parent)
      end
      callback(adapter)
    end
  end
end

-- ---------------------------------------------------------------- overseer

-- VS Code asks for every input when a task runs, with the default
-- preselected. overseer asks only for params without a default, so a
-- pickString / promptString with a default was used silently. Ask for each
-- one that no caller has set: a picker with the default first, or a prompt
-- prefilled with it. Escape cancels the task.
local function ask_params(schema, params, done)
  local names = vim.tbl_keys(schema)
  table.sort(names)
  local i = 0
  local function next_param()
    i = i + 1
    local name = names[i]
    if not name then return done(true) end
    local p = schema[name]
    if params[name] ~= nil then return next_param() end
    local prompt = p.desc or name
    if p.choices then
      -- enum: { "a", "b" }; namedEnum: { label = value }
      local items = {}
      if vim.islist(p.choices) then
        for _, v in ipairs(p.choices) do table.insert(items, { label = v, value = v }) end
      else
        for label, v in pairs(p.choices) do table.insert(items, { label = label, value = v }) end
        table.sort(items, function(a, b) return a.label < b.label end)
      end
      for idx, item in ipairs(items) do
        if p.default ~= nil and (item.value == p.default or item.label == p.default) then
          item.label = item.label .. "  (default)"
          table.insert(items, 1, table.remove(items, idx))
          break
        end
      end
      vim.ui.select(items, { prompt = prompt, format_item = function(it) return it.label end }, function(choice)
        if not choice then return done(false) end
        params[name] = choice.value
        vim.schedule(next_param)
      end)
    else
      vim.ui.input({ prompt = prompt .. ": ", default = p.default }, function(value)
        if value == nil then return done(false) end
        params[name] = value
        vim.schedule(next_param)
      end)
    end
  end
  next_param()
end

-- Call after overseer.setup().
function M.setup_overseer()
  local overseer = require("overseer")
  local template = require("overseer.template")

  overseer.add_template_hook({ module = "vscode" }, function(task_defn)
    M.resolve_task(task_defn)
  end)

  local build_task_args = template.build_task_args
  template.build_task_args = function(tmpl, opts, callback)
    local schema = tmpl.params
    if not (tmpl.module and tmpl.module:match("vscode")) or type(schema) ~= "table"
      or vim.tbl_isempty(schema) or opts.disallow_prompt then
      return build_task_args(tmpl, opts, callback)
    end
    opts.params = opts.params or {}
    ask_params(schema, opts.params, function(ok)
      if not ok then return callback() end -- cancelled
      build_task_args(tmpl, opts, callback)
    end)
  end
end

-- Template hook (setup_overseer): overseer leaves
-- "${input:<id>}" of shell inputs in the task; fill it in from tasks.json.
function M.resolve_task(task_defn)
  local dir = vim.fs.find(".vscode", { upward = true, type = "directory", path = vim.fn.getcwd() })[1]
  local data = dir and read_json(dir .. "/tasks.json")
  local defs = shell_inputs(data)
  if vim.tbl_isempty(defs) then return end
  local cache = {}
  for _, key in ipairs({ "cmd", "args", "cwd", "env", "name" }) do
    if task_defn[key] ~= nil then
      task_defn[key] = substitute(task_defn[key], defs, "${input:", cache)
    end
  end
end

return M
