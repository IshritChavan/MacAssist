-- Shared Stage Manager helpers that any feature can use
local M = {}

function M.isOn()
  local out = hs.execute("defaults read com.apple.WindowManager GloballyEnabled 2>/dev/null")
  return out ~= nil and out:match("1") ~= nil
end

function M.set(on)
  hs.execute("defaults write com.apple.WindowManager GloballyEnabled -bool " .. tostring(on == true))
end

function M.toggle() M.set(not M.isOn()) end

return M
