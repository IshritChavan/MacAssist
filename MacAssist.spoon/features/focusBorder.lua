return function(ctx)
  local wf, c, active = nil, nil, false
  local PAD = 3

  local function draw()
    if not active then return end
    local win = hs.window.focusedWindow()
    -- No border for full-screen windows or non-standard windows
    if not win or not win:isStandard() or win:isFullScreen() then
      if c then c:hide() end
      return
    end
    local f = win:frame()
    local frame = { x = f.x - PAD, y = f.y - PAD, w = f.w + PAD * 2, h = f.h + PAD * 2 }
    local inner = { x = 2, y = 2, w = frame.w - 4, h = frame.h - 4 }
    if not c then
      c = hs.canvas.new(frame)
      c:appendElements({
        type = "rectangle", action = "stroke", frame = inner,
        strokeWidth = 4, strokeColor = { red = 0.2, green = 0.6, blue = 1, alpha = 0.9 },
        roundedRectRadii = { xRadius = 12, yRadius = 12 },
      })
      c:level(hs.canvas.windowLevels.floating)
      c:behavior({ "canJoinAllSpaces", "stationary" })
    else
      c:frame(frame)
      c:elementAttribute(1, "frame", inner)
    end
    c:show()
  end

  return {
    id = "focusBorder",
    category = "Focus",
    title = "Focus border",
    description = "Draws a coloured outline around the active window (not in full screen).",
    enabledByDefault = false,

    start = function()
      active = true
      wf = hs.window.filter.new()
      wf:subscribe({
        hs.window.filter.windowFocused, hs.window.filter.windowUnfocused,
        hs.window.filter.windowMoved, hs.window.filter.windowMinimized,
        hs.window.filter.windowDestroyed,
        hs.window.filter.windowFullscreened, hs.window.filter.windowUnfullscreened,
      }, function() ctx.after(0.05, draw) end)
      draw()
    end,

    stop = function()
      active = false
      if wf then wf:unsubscribeAll() wf = nil end
      if c then c:delete() c = nil end
    end,
  }
end
