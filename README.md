 compile.nvim

Run a shell command asynchronously and send its output to the quickfix list.
Simple implementation of Emacs Compile Command in nvim

Developed with Claude Sonnet 5.5

## Requirements

- Neovim >= 0.10

## Installation

### lazy.nvim

```lua
{
  "Gokhan-Zengin/compile.nvim",
  cmd = { "Compile", "Recompile" },
  opts = {},
}
```

### packer.nvim

```lua
use({
  "Gokhan-Zengin/compile.nvim",
  config = function()
    require("compile").setup()
  end,
})
```

## Configuration

Defaults:

```lua
require("compile").setup({
  focus = false,
  open_cmd = "botright copen",
  efm = nil,
})
```

| Option     | Type             | Description                                                              |
| ---------- | ---------------- | ------------------------------------------------------------------------ |
| `focus`    | `boolean`        | Focus the quickfix window after the command finishes.                    |
| `open_cmd` | `string`         | Command used to open the quickfix window.                                |
| `efm`      | `string \| nil`  | Custom `errorformat`. Uses the global `errorformat` when `nil`.          |

## Commands

| Command             | Description                                         |
| ------------------- | --------------------------------------------------- |
| `:Compile [cmd]`    | Run `cmd`, or open a prompt if no argument is given |
| `:Recompile`        | Re-run the last command                             |

## Lua API

```lua
require("compile").run("make -j4")
require("compile").prompt()
require("compile").rerun()
```

## Example keymaps

```lua
vim.keymap.set("n", "<leader>cc", "<cmd>Compile<cr>", { desc = "Compile" })
vim.keymap.set("n", "<leader>cr", "<cmd>Recompile<cr>", { desc = "Recompile" })
```

## License

MIT
