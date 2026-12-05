## What

<!-- One or two lines: what does this change? -->

## Why

<!-- The problem or request behind it. Link issues: Closes #123 -->

## Checklist

- [ ] Both halves considered (`lua/rex-navigator/init.lua` and `rex/rex-navigator.lua`)
- [ ] `stylua --check .` and `selene .` pass
- [ ] `sh tests/run.sh` passes
- [ ] Behavior change covered by a test
- [ ] Tested by hand in Rex: `<C-h/j/k/l>` crosses nvim ↔ Rex in both directions
- [ ] README updated if an option or install step changed
