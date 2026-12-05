---Rex-side half of rex-navigator: seamless C-h/j/k/l between nvim splits and Rex panes.
---Load from ~/.config/rex/init.lua:
---  local ok, nav = pcall(dofile, "/path/to/rex/rex-navigator.lua")
---  if ok then nav.setup() end
---@class RexNavigator
local M = {}

---@type table<string, "left"|"down"|"up"|"right">
local dir = { h = "left", j = "down", k = "up", l = "right" }

local action_registered = false
local default_wrap = true

---Default adapter: detect Neovim by the focused block's foreground process name.
---@param ctx {session_id: string, block_id: string} Rex action context
---@return boolean
local function default_is_nvim(ctx)
  local ok, proc = pcall(rex.block.call, "com.superlogical.terminal", "process", {
    session_id = ctx.session_id,
    block_id = ctx.block_id,
  })
  if not ok or type(proc) ~= "table" then
    return false
  end
  local fg = proc.foreground or proc.child or {}
  local name = tostring(fg.name or ""):match("([^/\\]+)$") or ""
  return name == "nvim" or name == "nvim.exe"
end

---@class RexNavigatorNavigateOpts
---@field is_nvim? fun(ctx: {session_id: string, block_id: string}): boolean  Adapter: is the focused block nvim?
---@field wrap? boolean  Wrap at layout edges (default: true)

---Navigate: pass key to nvim when focused, otherwise move Rex focus.
---@param ctx {session_id: string, block_id: string} Rex action context
---@param key "h"|"j"|"k"|"l" Direction key
---@param opts? RexNavigatorNavigateOpts
---@return boolean handled  false lets Rex deliver the key to the focused pane
function M.navigate(ctx, key, opts)
  opts = opts or {}
  local is_nvim = opts.is_nvim or default_is_nvim
  local wrap = opts.wrap
  if wrap == nil then
    wrap = true
  end

  if is_nvim(ctx) then
    return false
  end -- let nvim handle it
  local direction = dir[key]
  if not direction then
    return false
  end
  pcall(rex.session.focus_direction, {
    session_id = ctx.session_id,
    direction = direction,
    wrap = wrap,
  })
  return true
end

---@class RexNavigatorOpts
---@field keys? table<string, string> Direction key ("h"/"j"/"k"/"l") -> Rex key chord. Default: ctrl+h/j/k/l.
---@field is_nvim? fun(ctx: {session_id: string, block_id: string}): boolean  Adapter: is the focused block nvim?
---@field wrap? boolean  Wrap at layout edges (default: true)

---Register the handoff action and bind navigation keys in Rex.
---@param opts? RexNavigatorOpts
function M.setup(opts)
  opts = opts or {}
  local keys = opts.keys or { h = "ctrl+h", j = "ctrl+j", k = "ctrl+k", l = "ctrl+l" }
  local is_nvim = opts.is_nvim or default_is_nvim
  local wrap = opts.wrap
  if wrap == nil then
    wrap = true
  end
  default_wrap = wrap

  if not action_registered then
    rex.action({
      name = "rex_navigator_focus",
      title = "Focus Rex pane (rex-navigator handoff)",
      category = "Navigation",
      args = { direction = "string", wrap = "boolean?" },
      run = function(ctx, args)
        local direction = args.direction
        if not direction then
          return { moved = false, reason = "missing_direction" }
        end
        local w = args.wrap
        if w == nil then
          w = default_wrap
        end
        -- only move if the source block was the focused block in its active window
        local ok, view = pcall(rex.session.view, { session_id = ctx.session_id })
        if ok and type(view) == "table" then
          for _, window in ipairs(view.windows or {}) do
            if window.window_id == view.active_window_id then
              if window.focused_block_id ~= ctx.block_id then
                return { moved = false, reason = "focus_changed" }
              end
              break
            end
          end
        end
        local fok, result = pcall(rex.session.focus_direction, {
          session_id = ctx.session_id,
          direction = direction,
          wrap = w,
        })
        if not fok then
          return { moved = false, reason = tostring(result) }
        end
        return result
      end,
    })
    action_registered = true
  end

  for key, lhs in pairs(keys) do
    local k = key
    rex.bind(lhs, function(ctx)
      return M.navigate(ctx, k, { is_nvim = is_nvim, wrap = wrap })
    end)
  end
end

return M
