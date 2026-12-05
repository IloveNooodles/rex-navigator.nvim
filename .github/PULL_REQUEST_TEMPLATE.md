## What

<!-- One or two lines: what does this change? -->

## Why

<!-- The problem or request behind it. Link issues: Closes #123 -->

## Checklist

- [ ] Both halves considered (`lua/rex-navigator/init.lua` and `rex/rex-navigator.lua`)
- [ ] `luac -p rex/rex-navigator.lua` passes
- [ ] `nvim --headless -u NONE "+lua dofile('lua/rex-navigator/init.lua')" +q` passes
- [ ] Tested by hand in Rex: `<C-h/j/k/l>` crosses nvim ↔ Rex in both directions
- [ ] README updated if an option or install step changed
