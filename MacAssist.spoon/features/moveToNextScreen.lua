return function(ctx)
  return {
    id = "moveToNextScreen",
    category = "Windows",
    title = "Move to next display",
    description = "Sends the current window to your other monitor, including full-screen windows.",
    hotkey = { {"ctrl", "alt"}, "n" },
    enabledByDefault = true,
    action = function()
      local w = hs.window.focusedWindow()
      if not w then return end
      local here = w:screen()
      local nextScreen = here:next()
      if nextScreen:id() == here:id() then
        hs.alert.show("Only one display connected")
        return
      end
      if w:isFullScreen() then
        -- Full-screen windows can't be moved directly: leave full screen,
        -- move, then go full screen again on the other display
        w:setFullScreen(false)
        ctx.after(0.9, function()
          w:moveToScreen(nextScreen, false, true)
          ctx.after(0.5, function() w:setFullScreen(true) end)
        end)
      else
        w:moveToScreen(nextScreen, false, true)
      end
    end,
  }
end
