# woop-lv

A LazyVim project switcher with a command-bar style floating picker.

## Setup

```lua
require("woop").setup({
  keymap = "<leader>p",  -- default keymap
  action = "dir",        -- "dir" = cd only, "explore" = cd + open file explorer
})
```

### LazyVim

```lua
-- lua/plugins/woop.lua
return {
  "your-username/woop-lv",
  config = function()
    require("woop").setup({
      action = "explore",
    })
  end,
}
```

## Usage

1. `:WoopSetDir` - Set the root directory where all your projects live
2. `<leader>p` - Open the project picker (or `:WoopOpen`)
3. Type to filter, use `<C-n>`/`<C-p>` or `<C-j>`/`<C-k>` to navigate
4. `<CR>` to open, `<Esc>` or `q` to close

The selected project's directory is persisted and remembered across sessions.
