-- Rex-side tests. Run with: nvim --headless -u NONE -l tests/rex_test.lua
-- The Rex runtime is stubbed, so this runs anywhere Neovim runs.

local script = arg and arg[0] or "tests/rex_test.lua"
local root = script:match("^(.*)/tests/") or "."
package.path = root .. "/tests/?.lua;" .. package.path

local t = require("t")

---Fresh module + stubbed Rex runtime for one test.
local function fresh()
  local calls = {}
  local state = {
    nvim = false,
    focus_block = "block:src",
    active_block = "block:src",
  }
  rex = {
    log = function() end,
    bind = function(key, fn)
      calls[#calls + 1] = { kind = "bind", key = key, fn = fn }
    end,
    action = function(spec)
      calls[#calls + 1] = { kind = "action", spec = spec }
    end,
    block = {
      call = function(terminal, method)
        if terminal ~= "com.superlogical.terminal" or method ~= "process" then
          error("unexpected block.call: " .. tostring(terminal) .. "/" .. tostring(method))
        end
        return { foreground = { name = state.nvim and "/usr/bin/nvim" or "/bin/zsh" } }
      end,
    },
    session = {
      focus_direction = function(args)
        calls[#calls + 1] = { kind = "focus", args = args }
        return { moved = true }
      end,
      view = function()
        return {
          active_window_id = "w1",
          windows = {
            { window_id = "w1", focused_block_id = state.active_block },
            { window_id = "w2", focused_block_id = "block:other" },
          },
        }
      end,
    },
  }
  local M = dofile(root .. "/rex/rex-navigator.lua")
  return M, calls, state
end

local ctx = { session_id = "s1", block_id = "block:src" }

local function last(kind, calls)
  for i = #calls, 1, -1 do
    if calls[i].kind == kind then
      return calls[i]
    end
  end
end

local function action_of(calls)
  local a = last("action", calls)
  return a and a.spec
end

t.test("passes the key through when the focused block runs nvim", function()
  local M, calls, state = fresh()
  state.nvim = true
  t.eq(M.navigate(ctx, "l"), false)
  t.eq(last("focus", calls), nil, "must not move Rex focus")
end)

t.test("moves Rex focus when the focused block is not nvim", function()
  local M, calls = fresh()
  t.eq(M.navigate(ctx, "h"), true)
  local focus = last("focus", calls)
  t.eq(focus.args.direction, "left")
  t.eq(focus.args.session_id, "s1")
  t.eq(focus.args.wrap, true)
end)

t.test("maps all four direction keys", function()
  local directions = { h = "left", j = "down", k = "up", l = "right" }
  for key, want in pairs(directions) do
    local M, calls = fresh()
    M.navigate(ctx, key)
    t.eq(last("focus", calls).args.direction, want)
  end
end)

t.test("ignores unknown keys", function()
  local M, calls = fresh()
  t.eq(M.navigate(ctx, "x"), false)
  t.eq(last("focus", calls), nil)
end)

t.test("honors wrap=false", function()
  local M, calls = fresh()
  M.navigate(ctx, "l", { wrap = false })
  t.eq(last("focus", calls).args.wrap, false)
end)

t.test("honors a custom is_nvim adapter", function()
  local M, calls = fresh()
  t.eq(
    M.navigate(ctx, "l", {
      is_nvim = function()
        return true
      end,
    }),
    false
  )
  t.eq(last("focus", calls), nil)
end)

t.test("setup binds the four keys", function()
  local M, calls = fresh()
  M.setup()
  local keys = {}
  for _, c in ipairs(calls) do
    if c.kind == "bind" then
      keys[c.key] = true
    end
  end
  t.eq(keys["ctrl+h"], true)
  t.eq(keys["ctrl+j"], true)
  t.eq(keys["ctrl+k"], true)
  t.eq(keys["ctrl+l"], true)
end)

t.test("setup registers the handoff action once", function()
  local M, calls = fresh()
  M.setup()
  M.setup()
  local n = 0
  for _, c in ipairs(calls) do
    if c.kind == "action" then
      n = n + 1
    end
  end
  t.eq(n, 1)
end)

t.test("bound key moves focus through the Rex API", function()
  local M, calls, state = fresh()
  state.nvim = false
  M.setup()
  local bound
  for _, c in ipairs(calls) do
    if c.kind == "bind" and c.key == "ctrl+l" then
      bound = c.fn
    end
  end
  t.ok(bound, "ctrl+l should be bound")
  t.eq(bound(ctx), true)
  t.eq(last("focus", calls).args.direction, "right")
end)

t.test("handoff action refuses to steal focus after the user switched panes", function()
  local M, calls, state = fresh()
  M.setup()
  local action = action_of(calls)
  t.ok(action, "action registered")
  t.eq(action.name, "rex_navigator_focus")

  state.active_block = "block:other"
  local res = action.run(ctx, { direction = "left" })
  t.eq(res.moved, false)
  t.eq(res.reason, "focus_changed")
  t.eq(last("focus", calls), nil)
end)

t.test("handoff action moves focus for the focused block", function()
  local M, calls = fresh()
  M.setup()
  local action = action_of(calls)
  local res = action.run(ctx, { direction = "down", wrap = false })
  t.eq(res.moved, true)
  local focus = last("focus", calls)
  t.eq(focus.args.direction, "down")
  t.eq(focus.args.wrap, false)
end)

t.test("handoff action requires a direction", function()
  local M, calls = fresh()
  M.setup()
  local action = action_of(calls)
  local res = action.run(ctx, {})
  t.eq(res.moved, false)
  t.eq(res.reason, "missing_direction")
  t.eq(last("focus", calls), nil)
end)

if not t.run() then
  error("rex tests failed")
end
