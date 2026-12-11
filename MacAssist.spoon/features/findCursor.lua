return function(ctx)
  return {
    id = "findCursor",
    category = "Accessibility",
    title = "Find cursor",
    description = "Flashes a circle around the mouse pointer so you can find it.",
    hotkey = { {"ctrl", "alt"}, "f" },
    enabledByDefault = true,
    action = function()
      local p, r = hs.mouse.absolutePosition(), 60
      local c = hs.canvas.new({ x = p.x - r, y = p.y - r, w = r * 2, h = r * 2 })
      c:appendElements({
        type = "circle", action = "stroke",
        center = { x = r, y = r }, radius = r - 5,
        strokeWidth = 6, strokeColor = { red = 1, green = 0.25, blue = 0.2, alpha = 0.9 },
      })
      c:level(hs.canvas.windowLevels.overlay)
      c:show(0.1)
      ctx.after(1.0, function() c:hide(0.4) end)
      ctx.after(1.5, function() c:delete() end)
    end,
  }
end
