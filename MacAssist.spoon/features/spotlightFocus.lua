return function(ctx)
  local on, wf, screenWatcher = false, nil, nil
  local canvases = {}
  local DIM = { white = 0, alpha = 0.55 }

  local function clear()
    for _, c in ipairs(canvases) do c:delete() end
    canvases = {}
  end

  -- Rectangles (in screen-local coordinates) covering screen sf except window w
  local function rectsAround(sf, w)
    local x1, y1 = math.max(w.x, sf.x), math.max(w.y, sf.y)
    local x2, y2 = math.min(w.x + w.w, sf.x + sf.w), math.min(w.y + w.h, sf.y + sf.h)
    if x2 <= x1 or y2 <= y1 then
      return { { x = 0, y = 0, w = sf.w, h = sf.h } }
    end
    return {
      { x = 0, y = 0, w = sf.w, h = y1 - sf.y },
      { x = 0, y = y2 - sf.y, w = sf.w, h = sf.y + sf.h - y2 },
      { x = 0, y = y1 - sf.y, w = x1 - sf.x, h = y2 - y1 },
      { x = x2 - sf.x, y = y1 - sf.y, w = sf.x + sf.w - x2, h = y2 - y1 },
    }
  end

  local function draw()
    clear()
    if not on then return end
    local win = hs.window.focusedWindow()
    if not win then return end
    local wfr = win:frame()
    for _, s in ipairs(hs.screen.allScreens()) do
      local sf = s:fullFrame()
      local c = hs.canvas.new(sf)
      for _, r in ipairs(rectsAround(sf, wfr)) do
        c:appendElements({ type = "rectangle", action = "fill", fillColor = DIM, frame = r })
      end
      c:level(hs.canvas.windowLevels.floating)
      c:behavior({ "canJoinAllSpaces", "stationary" })
      c:show()
      table.insert(canvases, c)
    end
  end

  local function turnOff()
    on = false
    if wf then wf:unsubscribeAll() wf = nil end
    if screenWatcher then screenWatcher:stop() screenWatcher = nil end
    clear()
  end

  local function turnOn()
    on = true
    local redraw = function() ctx.after(0.05, draw) end
    wf = hs.window.filter.new()
    wf:subscribe({
      hs.window.filter.windowFocused, hs.window.filter.windowMoved,
      hs.window.filter.windowMinimized, hs.window.filter.windowUnminimized,
      hs.window.filter.windowDestroyed,
    }, redraw)
    screenWatcher = hs.screen.watcher.new(redraw)
    screenWatcher:start()
    draw()
  end

  return {
    id = "spotlightFocus",
    category = "Focus",
    title = "Spotlight focus",
    description = "Dims everything except the window you're working in. Press again to turn off.",
    hotkey = { {"ctrl", "alt"}, "o" },
    enabledByDefault = true,
    action = function()
      if on then turnOff() else turnOn() end
    end,
    stop = turnOff,
  }
end
