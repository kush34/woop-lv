local project = require("woop.project")
local actions = require("woop.actions")

local M = {}

local state = {
  buf = nil,
  win = nil,
  prompt_win = nil,
  prompt_buf = nil,
  projects = {},
  filtered = {},
  selected = 1,
  on_select = nil,
}

local function close()
  if state.prompt_win and vim.api.nvim_win_is_valid(state.prompt_win) then
    vim.api.nvim_win_close(state.prompt_win, true)
  end
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  if state.prompt_buf and vim.api.nvim_buf_is_valid(state.prompt_buf) then
    vim.api.nvim_buf_delete(state.prompt_buf, { force = true })
  end
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    vim.api.nvim_buf_delete(state.buf, { force = true })
  end
  state.buf = nil
  state.win = nil
  state.prompt_buf = nil
  state.prompt_win = nil
end

local function render_list()
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    return
  end

  local lines = {}
  for i, p in ipairs(state.filtered) do
    local marker = (i == state.selected) and "> " or "  "
    table.insert(lines, marker .. p.name)
  end

  vim.bo[state.buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
  vim.bo[state.buf].modifiable = false
end

local function filter_list(query)
  state.filtered = {}
  query = query:lower()
  for _, p in ipairs(state.projects) do
    if query == "" or p.name:lower():find(query, 1, true) then
      table.insert(state.filtered, p)
    end
  end
  state.selected = 1
  render_list()
end

local function select_project()
  if #state.filtered == 0 then
    return
  end
  local chosen = state.filtered[state.selected]
  close()
  actions.open_project(chosen.path, chosen.name)
end

local function move_selection(delta)
  if #state.filtered == 0 then
    return
  end
  state.selected = state.selected + delta
  if state.selected < 1 then
    state.selected = #state.filtered
  end
  if state.selected > #state.filtered then
    state.selected = 1
  end
  render_list()
end

function M.open(on_select)
  state.projects = project.get_projects()

  if #state.projects == 0 then
    vim.notify("No projects found. Set a projects directory first with :WoopSetDir", vim.log.levels.WARN)
    return
  end

  state.filtered = state.projects
  state.selected = 1
  state.on_select = on_select

  local width = math.min(60, vim.o.columns - 4)
  local list_height = math.min(#state.filtered, 15)
  local row = 2

  -- prompt window
  state.prompt_buf = vim.api.nvim_create_buf(false, true)
  vim.bo[state.prompt_buf].buftype = "prompt"
  vim.bo[state.prompt_buf].bufhidden = "wipe"
  vim.fn.prompt_setprompt(state.prompt_buf, " project> ")

  state.prompt_win = vim.api.nvim_open_win(state.prompt_buf, true, {
    relative = "editor",
    width = width,
    height = 1,
    row = row,
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    focusable = true,
  })
  vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#1e1e2e" })

  -- list window
  state.buf = vim.api.nvim_create_buf(false, true)
  vim.bo[state.buf].modifiable = false

  state.win = vim.api.nvim_open_win(state.buf, false, {
    relative = "editor",
    width = width,
    height = list_height,
    row = row + 2,
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    focusable = false,
  })

  render_list()

  -- prompt change -> filter
  vim.fn.prompt_setcallback(state.prompt_buf, function()
    select_project()
  end)

  vim.api.nvim_create_autocmd("TextChangedI", {
    buffer = state.prompt_buf,
    callback = function()
      local line = vim.api.nvim_buf_get_lines(state.prompt_buf, 0, 1, false)[1] or ""
      local query = line:gsub("^%s*project>%s*", "")
      filter_list(query)
    end,
  })

  -- keymaps on prompt buffer
  local opts = { buffer = state.prompt_buf, nowait = true, noremap = true }

  vim.keymap.set("i", "<C-n>", function()
    move_selection(1)
  end, opts)
  vim.keymap.set("i", "<C-p>", function()
    move_selection(-1)
  end, opts)
  vim.keymap.set("i", "<C-j>", function()
    move_selection(1)
  end, opts)
  vim.keymap.set("i", "<C-k>", function()
    move_selection(-1)
  end, opts)
  vim.keymap.set("i", "<CR>", function()
    select_project()
  end, opts)
  vim.keymap.set("i", "<Esc>", function()
    close()
  end, opts)
  vim.keymap.set("n", "<Esc>", function()
    close()
  end, opts)
  vim.keymap.set("n", "q", function()
    close()
  end, opts)

  -- start insert
  vim.cmd("startinsert")
end

return M
