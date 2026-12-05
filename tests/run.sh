#!/bin/sh
# Run all tests. Needs only Neovim (both halves run under `nvim -l`).
set -eu
cd "$(dirname "$0")/.."

nvim --headless -u NONE -l tests/rex_test.lua
nvim --headless -u NONE -l tests/nvim_test.lua
