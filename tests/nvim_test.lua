-- Neovim-side tests. Run with: nvim --headless -u NONE -l tests/nvim_test.lua

local src = debug.getinfo(1, "S").source:sub(2)
local root = src:match("^(.*)/tests/") or "."
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. root .. "/tests/?.lua;" .. package.path

local nav = require("rex-navigator")
local t = require("t")

local function sorted_by(axis)
  local wins = vim.api.nvim_tabpage_list_wins(0)
  table.sort(wins, function(a, b)
    return vim.api.nvim_win_get_position(a)[axis] < vim.api.nvim_win_get_position(b)[axis]
  end)
  return wins
end

local function two_columns()
  vim.cmd("silent! only")
  vim.cmd("vsplit")
  local wins = sorted_by(2)
  return wins[1], wins[2] -- left, right
end

local function two_rows()
  vim.cmd("silent! only")
  vim.cmd("split")
  local wins = sorted_by(1)
  return wins[1], wins[2] -- top, bottom
end

local function spy()
  local got = {}
  return got, function(direction)
    got[#got + 1] = direction
  end
end

t.test("moves between columns without handing off", function()
  vim.env.REX_BLOCK = "block:test"
  local left, right = two_columns()
  local got, handoff = spy()
  vim.api.nvim_set_current_win(left)
  nav.navigate("l", { handoff = handoff })
  t.eq(vim.api.nvim_get_current_win(), right)
  t.eq(#got, 0)
end)

t.test("hands off at the right edge", function()
  vim.env.REX_BLOCK = "block:test"
  local _, right = two_columns()
  local got, handoff = spy()
  vim.api.nvim_set_current_win(right)
  nav.navigate("l", { handoff = handoff })
  t.eq(#got, 1)
  t.eq(got[1], "right")
end)

t.test("hands off at the left edge", function()
  vim.env.REX_BLOCK = "block:test"
  local left = two_columns()
  local got, handoff = spy()
  vim.api.nvim_set_current_win(left)
  nav.navigate("h", { handoff = handoff })
  t.eq(#got, 1)
  t.eq(got[1], "left")
end)

t.test("hands off at the bottom edge", function()
  vim.env.REX_BLOCK = "block:test"
  local _, bottom = two_rows()
  local got, handoff = spy()
  vim.api.nvim_set_current_win(bottom)
  nav.navigate("j", { handoff = handoff })
  t.eq(got[1], "down")
end)

t.test("hands off at the top edge", function()
  vim.env.REX_BLOCK = "block:test"
  local top = two_rows()
  local got, handoff = spy()
  vim.api.nvim_set_current_win(top)
  nav.navigate("k", { handoff = handoff })
  t.eq(got[1], "up")
end)

t.test("does nothing outside Rex", function()
  vim.env.REX_BLOCK = ""
  local _, right = two_columns()
  local got, handoff = spy()
  vim.api.nvim_set_current_win(right)
  nav.navigate("l", { handoff = handoff })
  t.eq(#got, 0, "no handoff outside Rex")
end)

t.test("setup installs normal and terminal mappings inside Rex", function()
  vim.env.REX_BLOCK = "block:test"
  nav.setup({ keys = { l = "<C-F12>" } })
  t.ok(vim.fn.maparg("<C-F12>", "n") ~= "", "normal-mode mapping")
  t.ok(vim.fn.maparg("<C-F12>", "t") ~= "", "terminal-mode mapping")
end)

t.test("setup does nothing outside Rex", function()
  vim.env.REX_BLOCK = ""
  nav.setup({ keys = { l = "<C-F11>" } })
  t.eq(vim.fn.maparg("<C-F11>", "n"), "")
end)

t.test("setup can be disabled with mappings = false", function()
  vim.env.REX_BLOCK = "block:test"
  nav.setup({ mappings = false, keys = { l = "<C-F10>" } })
  t.eq(vim.fn.maparg("<C-F10>", "n"), "")
end)

t.test("rejects unknown directions", function()
  t.ok(not pcall(nav.navigate, "x", {}))
end)

vim.env.REX_BLOCK = nil
if not t.run() then
  error("nvim tests failed")
end
