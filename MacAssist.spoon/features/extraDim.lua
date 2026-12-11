return function(ctx)
  local LEVELS = { 0, 0.3, 0.5, 0.7 }   -- how dark each step is
  local idx = 1
  local canvases = {}

  local function clear()
    for _, c in ipairs(canvases) do c:delete() end
    canvases = {}
  end

  local function draw()
    clear()
    local a = LEVELS[idx]
    if a == 0 then return end
    for _, s in ipairs(hs.screen.allScreens()) do
      local c = hs.canvas.new(s:fullFrame())
      c:appendElements({ type = "rectangle", action = "fill", fillColor = { white = 0, alpha = a } })
      c:level(hs.canvas.windowLevels.screenSaver)
      c:behavior({ "canJoinAllSpaces", "stationary" })
      c:show()
      table.insert(canvases, c)
    end
  end

  return {
    id = "extraDim",
    category = "Accessibility",
    title = "Extra dim",
    description = "Dims the screen below the lowest brightness. Press repeatedly: 30%, 50%, 70%, off.",
    hotkey = { {"ctrl", "alt"}, "d" },
    enabledByDefault = true,
    action = function()
      idx = idx % #LEVELS + 1
      draw()
      local a = LEVELS[idx]
      hs.alert.show(a == 0 and "Extra dim off" or ("Extra dim " .. math.floor(a * 100) .. "%"), 0.8)
    end,
    stop = function()
      idx = 1
      clear()
    end,
  }
end
