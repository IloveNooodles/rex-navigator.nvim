# Security

## Supported versions

Only the latest `main` is supported.

## Reporting a vulnerability

Please report privately through GitHub Security Advisories:

https://github.com/IloveNooodles/rex-navigator.nvim/security/advisories/new

Do not open a public issue for security problems. You'll get a response as soon
as reasonably possible; this is a personal project, so there is no SLA and no
bug bounty.

## Scope

This plugin runs the local `rex` CLI to move pane focus. It does not make
network requests, does not write files, and does not execute anything beyond:

- the `rex` binary you already have installed (resolved from `PATH`,
  `$REX_BIN_DIR`, or the Rex app bundle), and
- the Rex config action `rex_navigator_focus` defined in `rex/rex-navigator.lua`.

Reports about Rex itself belong to Rex, not this plugin.
