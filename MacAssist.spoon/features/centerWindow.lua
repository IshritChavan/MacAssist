return function(ctx)
  return {
    id = "centerWindow",
    category = "Windows",
    title = "Center window",
    description = "Moves the current window to the middle of the screen.",
    hotkey = { {"ctrl", "alt"}, "c" },
    enabledByDefault = true,
    action = function()
      local w = hs.window.focusedWindow()
      if w then w:centerOnScreen() end
    end,
  }
end
