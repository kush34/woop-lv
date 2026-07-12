local config = require("woop.config")

local M = {}

function M.open_project(path, name)
  vim.cmd("cd " .. vim.fn.fnameescape(path))
  vim.notify("Switched to: " .. name, vim.log.levels.INFO)

  if config.opts.action == "explore" then
    local ok, _ = pcall(vim.cmd, "NvimTreeOpen")
    if not ok then
      ok, _ = pcall(vim.cmd, "Neotree")
      if not ok then
        ok, _ = pcall(vim.cmd, "Oil")
        if not ok then
          vim.cmd("edit .")
        end
      end
    end
  end
end

return M
