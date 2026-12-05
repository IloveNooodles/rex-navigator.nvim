-- Tiny test helper: zero dependencies, works in plain Lua and in `nvim -l`.
local t = { count = 0, failures = 0 }

local current = nil

function t.test(name, fn)
  current = name
  local ok, err = pcall(fn)
  t.count = t.count + 1
  if not ok then
    t.failures = t.failures + 1
    io.write(("FAIL %s\n  %s\n"):format(name, tostring(err)))
  end
  current = nil
end

function t.ok(value, message)
  if not value then
    error((message or "expected truthy") .. (current and (" in " .. current) or ""), 2)
  end
end

function t.eq(got, want, message)
  if got ~= want then
    error(
      ("%sexpected %s, got %s"):format(
        message and (message .. ": ") or "",
        vim.inspect and vim.inspect(want) or tostring(want),
        vim.inspect and vim.inspect(got) or tostring(got)
      ),
      2
    )
  end
end

function t.run()
  if t.failures > 0 then
    io.write(("%d of %d tests failed\n"):format(t.failures, t.count))
    return false
  end
  print(("%d tests passed"):format(t.count))
  return true
end

return t
