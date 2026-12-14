-- Task runner: run pytest or any shell command from a picker, with output in
-- a panel while you keep editing. Other spec files can add templates with an
-- opts function that extends opts.templates_extra.
return {
  "stevearc/overseer.nvim",
  cmd = { "OverseerRun", "OverseerToggle", "OverseerTaskAction", "OverseerQuickAction", "OverseerRunCmd", "OverseerInfo" },
  keys = {
    { "<leader>or", "<cmd>OverseerRun<CR>",         desc = "Run task (picker)" },
    { "<leader>oc", "<cmd>OverseerRunCmd<CR>",      desc = "Run shell command" },
    { "<leader>ot", "<cmd>OverseerToggle<CR>",      desc = "Toggle task panel" },
    { "<leader>oa", "<cmd>OverseerTaskAction<CR>",  desc = "Task action (restart, open, dispose...)" },
    { "<leader>oq", "<cmd>OverseerQuickAction<CR>", desc = "Quick action on last task" },
    { "<leader>ol", function()
        local overseer = require("overseer")
        local tasks = overseer.list_tasks({ recent_first = true })
        if vim.tbl_isempty(tasks) then
          vim.notify("No tasks have been run yet", vim.log.levels.WARN)
        else
          overseer.run_action(tasks[1], "restart")
        end
      end, desc = "Re-run last task" },
  },
  opts = {
    task_list = { direction = "bottom", min_height = 12 },
    -- Keep the output of finished tasks around so you can read it. (The
    -- task list shows duration and output summary by itself; the old
    -- display_duration / on_output_summarize components are deprecated.)
    component_aliases = {
      default = {
        "on_exit_set_status",
        { "on_complete_notify", system = "unfocused" },
        "on_complete_dispose",
      },
    },
  },
  config = function(_, opts)
    local overseer = require("overseer")
    local extra = opts.templates_extra or {}
    opts.templates_extra = nil
    overseer.setup(opts)

    overseer.register_template({
      name = "pytest",
      desc = "Run pytest in the cwd (neotest is nicer for single tests)",
      builder = function()
        return { cmd = { "pytest" }, components = { "default" } }
      end,
      condition = { filetype = "python" },
    })

    for _, template in ipairs(extra) do
      overseer.register_template(template)
    end

    -- .vscode/tasks.json inputs that run a shell command (Tasks Shell Input,
    -- e.g. whoami); see config/vscode_inputs.lua
    overseer.add_template_hook({ module = "vscode" }, function(task_defn)
      require("config.vscode_inputs").resolve_task(task_defn)
    end)
  end,
}
