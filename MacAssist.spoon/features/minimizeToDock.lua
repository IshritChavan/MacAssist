return function(ctx)
  local sm, after = ctx.stageManager, ctx.after
  local busy = false

  local f = {
    id = "minimizeToDock",
    category = "Windows",
    title = "Minimise to Dock",
    description = "Minimises the current window into the Dock, even when Stage Manager is on.",
    hotkey = { {"cmd", "alt"}, "m" },
    enabledByDefault = true,
    stageManagerOffDelay = 0.4,     -- raise if window still goes to the side strip
    minimizeAnimationDelay = 0.7,   -- raise if the animation gets cut off
  }

  function f.action()
    if busy then return end
    local win = hs.window.focusedWindow()
    if not win then return end
    if not sm.isOn() then win:minimize() return end
    busy = true
    sm.set(false)
    after(f.stageManagerOffDelay, function()
      win:minimize()
      after(f.minimizeAnimationDelay, function()
        sm.set(true)
        busy = false
      end)
    end)
  end

  return f
end
