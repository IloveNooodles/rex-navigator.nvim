---Neovim-side half of rex-navigator: seamless C-h/j/k/l between nvim splits and Rex panes.
---Pairs with rex/rex-navigator.lua loaded in ~/.config/rex/init.lua.
---Only activates inside Rex (REX_BLOCK set).
---@class RexNavNvim
local M = {}

---@type table<string, "left"|"down"|"up"|"right">
local dir = { h = "left", j = "down", k = "up", l = "right" }

---Whether Neovim is running inside a Rex pane.
---@return boolean
local function in_rex()
  return vim.env.REX_BLOCK ~= nil and vim.env.REX_BLOCK ~= ""
end

---Resolve the Rex CLI path.
---Override with `vim.g.rex_navigator_cmd` or `opts.rex_cmd`.
---@param opts? RexNavNvimOpts
---@return string
local function rex_exe(opts)
  local cmd = (opts and opts.rex_cmd) or vim.g.rex_navigator_cmd
  if cmd and cmd ~= "" then
    return cmd
  end
  if vim.env.REX_BIN_DIR and vim.env.REX_BIN_DIR ~= "" then
    local p = vim.env.REX_BIN_DIR .. "/rex"
    if vim.fn.executable(p) == 1 then
      return p
    end
  end
  local exe = vim.fn.exepath("rex")
  if exe ~= "" then
    return exe
  end
  local candidates = {
    "/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex",
    "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex",
    (vim.env.HOME or "")
      .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex",
  }
  for _, p in ipairs(candidates) do
    if vim.fn.executable(p) == 1 then
      return p
    end
  end
  return "rex"
end

---Default handoff adapter: ask Rex to focus the pane in `direction`.
---@param direction "left"|"down"|"up"|"right"
---@param opts? RexNavNvimOpts
local function cli_handoff(direction, opts)
  local exe = rex_exe(opts)
  local argv = {
    exe,
    "--autostart=false",
    "--timeout",
    "2s",
    "do",
    "-b",
    vim.env.REX_BLOCK,
    "-e",
    "rex.session.focus_direction({session_id=rex.session_id,direction=rex.args.d,wrap=true})",
    "d=" .. direction,
  }
  vim.system(argv, { text = true }, function(res)
    if res.code == 0 then
      return
    end
    local msg = vim.trim(res.stderr or "")
    if msg == "" then
      msg = "exit " .. tostring(res.code)
    end
    vim.schedule(function()
      vim.notify("rex-navigator: " .. msg, vim.log.levels.WARN)
    end)
  end)
end

---@class RexNavNvimOpts
---@field mappings? boolean Install default <C-h/j/k/l> mappings (default: true). No-op outside Rex.
---@field keys? table<string, string> Direction key ("h"/"j"/"k"/"l") -> lhs. Default: <C-h/j/k/l>.
---@field rex_cmd? string Rex CLI executable path.
---@field handoff? fun(direction: "left"|"down"|"up"|"right") Adapter: hand off focus to Rex at a Neovim edge.

---Move within Neovim; at an edge, hand off to Rex via the handoff adapter.
---@param key "h"|"j"|"k"|"l" Direction key (wincmd)
---@param opts? RexNavNvimOpts
function M.navigate(key, opts)
  local direction = assert(dir[key], "rex-navigator: invalid direction: " .. tostring(key))
  local before = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. key)
  if vim.api.nvim_get_current_win() ~= before or not in_rex() then
    return
  end

  local handoff = (opts and opts.handoff) or function(d)
    cli_handoff(d, opts)
  end
  handoff(direction)
end

---Install navigation keymaps (normal + terminal mode). Skips fzf terminal buffers.
---@param opts? RexNavNvimOpts
function M.setup(opts)
  opts = opts or {}
  if opts.mappings == false or not in_rex() then
    return
  end
  local keys = opts.keys or { h = "<C-h>", j = "<C-j>", k = "<C-k>", l = "<C-l>" }
  for key, lhs in pairs(keys) do
    local k = key
    vim.keymap.set("n", lhs, function()
      M.navigate(k, opts)
    end, { silent = true, desc = "Navigate " .. dir[key] .. " (nvim/rex)" })
    vim.keymap.set("t", lhs, function()
      if vim.bo.filetype == "fzf" then
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(lhs, true, false, true), "n", false)
        return
      end
      vim.cmd.stopinsert()
      M.navigate(k, opts)
    end, { silent = true, desc = "Navigate " .. dir[key] .. " (nvim/rex)" })
  end
end

return M
