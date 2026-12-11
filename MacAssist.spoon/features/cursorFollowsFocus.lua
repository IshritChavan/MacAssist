return function(ctx)
  local wf
  local COOLDOWN = 1.5      -- seconds to ignore focus changes after moving the pointer
  local lastMove = 0
  local lastWindowId = nil

  -- Flash a ring where the pointer landed so you can see it moved
  local function flash(x, y)
    local r = 40
    local c = hs.canvas.new({ x = x - r, y = y - r, w = r * 2, h = r * 2 })
    c:appendElements({
      type = "circle", action = "stroke",
      center = { x = r, y = r }, radius = r - 4,
      strokeWidth = 5, strokeColor = { red = 0.2, green = 0.6, blue = 1, alpha = 0.9 },
    })
    c:level(hs.canvas.windowLevels.overlay)
    c:show(0.1)
    ctx.after(0.6, function() c:hide(0.3) end)
    ctx.after(1.0, function() c:delete() end)
  end

  local function inside(p, f)
    return p.x >= f.x and p.x <= f.x + f.w and p.y >= f.y and p.y <= f.y + f.h
  end

  local function onFocus(win)
    if not win or not win:isStandard() or win:isFullScreen() then return end
    local now = hs.timer.secondsSinceEpoch()

    -- Loop guard: moving the pointer can make macOS change focus by itself
    -- (especially across monitors). Ignore anything right after our own move.
    if now - lastMove < COOLDOWN then return end
    if win:id() == lastWindowId then return end
    lastWindowId = win:id()

    local f = win:frame()
    local p = hs.mouse.absolutePosition()
    if inside(p, f) then return end   -- pointer already there (e.g. you clicked it)

    -- Aim for the middle of the part of the window that's on its own screen
    local sf = win:screen():frame()
    local x1, y1 = math.max(f.x, sf.x), math.max(f.y, sf.y)
    local x2, y2 = math.min(f.x + f.w, sf.x + sf.w), math.min(f.y + f.h, sf.y + sf.h)
    if x2 <= x1 or y2 <= y1 then return end
    local x, y = (x1 + x2) / 2, (y1 + y2) / 2

    lastMove = now
    hs.mouse.absolutePosition({ x = x, y = y })
    flash(x, y)
  end

  return {
    id = "cursorFollowsFocus",
    category = "Accessibility",
    title = "Cursor follows focus",
    description = "When you switch windows with the keyboard (⌘Tab), the mouse pointer jumps into the new window and flashes.",
    enabledByDefault = false,

    start = function()
      lastMove, lastWindowId = 0, nil
      wf = hs.window.filter.new()
      wf:subscribe(hs.window.filter.windowFocused, onFocus)
    end,

    stop = function()
      if wf then wf:unsubscribeAll() wf = nil end
    end,
  }
end
