return function(ctx)
  local on, tap, c, screenId = false, nil, nil, nil
  local BAND = 56                               -- height of the clear strip
  local DIM = { white = 0, alpha = 0.45 }

  local function place()
    local p = hs.mouse.absolutePosition()
    local s = hs.mouse.getCurrentScreen() or hs.screen.mainScreen()
    local sf = s:fullFrame()
    if not c or s:id() ~= screenId then
      if c then c:delete() end
      screenId = s:id()
      c = hs.canvas.new(sf)
      c:appendElements(
        { type = "rectangle", action = "fill", fillColor = DIM, frame = { x = 0, y = 0, w = sf.w, h = 0 } },
        { type = "rectangle", action = "fill", fillColor = DIM, frame = { x = 0, y = 0, w = sf.w, h = 0 } }
      )
      c:level(hs.canvas.windowLevels.overlay)
      c:behavior({ "canJoinAllSpaces", "stationary" })
      c:show()
    end
    local top = p.y - sf.y - BAND / 2
    c:elementAttribute(1, "frame", { x = 0, y = 0, w = sf.w, h = math.max(0, top) })
    c:elementAttribute(2, "frame", { x = 0, y = top + BAND, w = sf.w, h = math.max(0, sf.h - top - BAND) })
  end

  local function turnOff()
    on = false
    if tap then tap:stop() tap = nil end
    if c then c:delete() c = nil end
    screenId = nil
  end

  local function turnOn()
    on = true
    local types = hs.eventtap.event.types
    tap = hs.eventtap.new({ types.mouseMoved, types.leftMouseDragged }, function()
      place()
      return false
    end)
    tap:start()
    place()
  end

  return {
    id = "readingRuler",
    category = "Accessibility",
    title = "Reading ruler",
    description = "Dims the screen except a strip that follows your mouse, to help you keep your place. Press again to turn off.",
    hotkey = { {"ctrl", "alt"}, "g" },
    enabledByDefault = true,
    action = function()
      if on then turnOff() else turnOn() end
    end,
    stop = turnOff,
  }
end
