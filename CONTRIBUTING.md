# Contributing

Issues and pull requests are welcome.

## Before you change code

- The plugin has two halves that must stay in sync: `lua/rex-navigator/init.lua`
  (Neovim) and `rex/rex-navigator.lua` (Rex). A change to the handoff contract
  usually touches both.
- Keep the interfaces small: `setup()` and `navigate()`. Prefer an adapter over
  new options when something only varies for tests.
- Document exported functions and option tables with LuaLS annotations
  (`---@class`, `---@param`, `---@return`), matching the existing style.

## Checks

There is no build step. Before opening a PR:

```sh
sh tests/run.sh
```

That runs both halves under Neovim with the Rex runtime stubbed (no Rex needed).
Add or update a test for any behavior change.

Then test by hand inside Rex: open Neovim next to a shell pane and confirm
`<C-h/j/k/l>` crosses both directions.

## Commits

Small, focused commits with a plain message (`fix: ...`, `docs: ...`,
`feat: ...`).
