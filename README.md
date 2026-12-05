# rex-navigator.nvim

https://github.com/user-attachments/assets/f557cddf-d83a-4c94-aca5-d465393fa973

Move between Neovim splits and [Rex](https://www.superlogical.com/rex) panes with `<C-h/j/k/l>`. Inspired by vim-tmux-navigator

It uses two small pieces:

- **Rex** (`rex/rex-navigator.lua`): when `<C-h/j/k/l>` is pressed, pass the key to Neovim if the focused pane is running `nvim`; otherwise move Rex focus.
- **Neovim** (`lua/rex-navigator/init.lua`): try `wincmd` first; when Neovim is at an edge, ask Rex to move focus.

## Install

### Neovim (lazy.nvim)

```lua
{
  "IloveNooodles/rex-navigator.nvim",
  opts = {},
}
```

Options:

```lua
opts = {
  mappings = true, -- false = don't create keymaps
  keys = { h = "<C-h>", j = "<C-j>", k = "<C-k>", l = "<C-l>" },
  rex_cmd = nil,   -- Rex CLI path (or vim.g.rex_navigator_cmd)
  handoff = nil,   -- fun(direction): custom handoff (for tests)
}
```

### Rex (`~/.config/rex/init.lua`)

```lua
local path = (os.getenv("HOME") or "") .. "/.local/share/nvim/lazy/rex-navigator.nvim/rex/rex-navigator.lua"
local ok, nav = pcall(dofile, path)
if ok and type(nav) == "table" and nav.setup then
  nav.setup()
end
```

Options:

```lua
nav.setup({
  keys = { h = "ctrl+h", j = "ctrl+j", k = "ctrl+k", l = "ctrl+l" },
  wrap = true,   -- wrap at layout edges
  is_nvim = nil, -- fun(ctx): boolean (custom nvim detection)
})
```

Reload Rex config (`rex config reload`) and restart Neovim.

## Notes

- Needs the `rex` CLI (on `PATH`, `$REX_BIN_DIR`, or the Rex app bundle).
- Active only inside Rex (`$REX_BLOCK` set); outside Rex it does nothing.
- When moving from a Rex pane into Neovim, focus lands on the last active Neovim window.

## Development

```sh
stylua .        # format
selene .        # lint
sh tests/run.sh # tests (Neovim only, Rex runtime stubbed)
```

See [CONTRIBUTING.md](CONTRIBUTING.md). CI runs all three.

## License

MIT
