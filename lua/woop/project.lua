local config = require("woop.config")

local M = {}

function M.get_projects()
  local dir = config.get_projects_dir()
  if not dir then
    return {}
  end

  local handle = vim.loop.fs_scandir(dir)
  if not handle then
    return {}
  end

  local projects = {}
  while true do
    local name, entry_type = vim.loop.fs_scandir_next(handle)
    if not name then
      break
    end
    if entry_type == "directory" and not name:match("^%.") then
      table.insert(projects, { name = name, path = dir .. "/" .. name })
    end
  end

  table.sort(projects, function(a, b)
    return a.name < b.name
  end)

  return projects
end

return M
