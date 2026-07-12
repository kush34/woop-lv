local M = {}

function M.setup(opts)
  local config = require("woop.config")

  opts = opts or {}
  for k, v in pairs(opts) do
    config.opts[k] = v
  end

  config.load_persisted()

  vim.api.nvim_create_user_command("WoopSetDir", function()
    vim.ui.input({ prompt = "Projects directory: ", default = config.get_projects_dir() or "" }, function(dir)
      if dir and dir ~= "" then
        config.persist_projects_dir(dir)
        vim.notify("Projects directory set to: " .. dir, vim.log.levels.INFO)
      end
    end)
  end, { desc = "Set the projects directory for Woop" })

  vim.api.nvim_create_user_command("WoopOpen", function()
    M.open()
  end, { desc = "Open project picker" })

  vim.keymap.set("n", config.opts.keymap, function()
    M.open()
  end, { desc = "Woop: Switch project" })
end

function M.open()
  local config = require("woop.config")

  if not config.get_projects_dir() then
    vim.ui.input({ prompt = "Projects directory not set. Enter path: " }, function(dir)
      if dir and dir ~= "" then
        config.persist_projects_dir(dir)
        vim.notify("Projects directory set to: " .. dir, vim.log.levels.INFO)
        require("woop.picker").open()
      end
    end)
    return
  end

  require("woop.picker").open()
end

return M
