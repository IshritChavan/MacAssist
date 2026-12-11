return function(ctx)
  local WIDTH = 900   -- comfortable reading width in points

  return {
    id = "readingMode",
    category = "Windows",
    title = "Reading mode",
    description = "Resizes the window to a comfortable reading width and centres it.",
    hotkey = { {"ctrl", "alt"}, "w" },
    enabledByDefault = true,
    action = function()
      local w = hs.window.focusedWindow()
      if not w then return end
      local s = w:screen():frame()
      local width = math.min(WIDTH, s.w * 0.9)
      local height = s.h * 0.92
      w:setFrame(hs.geometry.rect(s.x + (s.w - width) / 2, s.y + (s.h - height) / 2, width, height))
    end,
  }
end
