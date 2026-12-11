local obj = {}
obj.__index = obj
obj.name = "WindowAssist"
obj.version = "0.1.0"

obj.stageManagerOffDelay = 0.4    -- raise if the window still goes to the side strip
obj.minimizeAnimationDelay = 0.7  -- raise if the animation gets cut off

local timers, busy = {}, false
local function after(s, fn)
  local t; t = hs.timer.doAfter(s, function() timers[t] = nil; fn() end)
  timers[t] = true
end

function obj:isStageManagerOn()
  local out = hs.execute("defaults read com.apple.WindowManager GloballyEnabled 2>/dev/null")
  return out ~= nil and out:match("1") ~= nil
end

function obj:setStageManager(on)
  hs.execute("defaults write com.apple.WindowManager GloballyEnabled -bool " .. tostring(on == true))
end

function obj:toggleStageManager()
  self:setStageManager(not self:isStageManagerOn())
end

function obj:minimizeToDock()
  if busy then return end
  local win = hs.window.focusedWindow()
  if not win then return end
  if not self:isStageManagerOn() then win:minimize() return end
  busy = true
  self:setStageManager(false)
  after(self.stageManagerOffDelay, function()
    win:minimize()
    after(self.minimizeAnimationDelay, function()
      self:setStageManager(true)
      busy = false
    end)
  end)
end

function obj:bindHotkeys(mapping)
  hs.spoons.bindHotkeysToSpec({
    minimizeToDock = function() self:minimizeToDock() end,
    toggleStageManager = function() self:toggleStageManager() end,
  }, mapping)
  return self
end

return obj
