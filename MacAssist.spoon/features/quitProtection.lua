return function(ctx)
  local lastPress = 0
  return {
    id = "quitProtection",
    category = "Keyboard & Clipboard",
    title = "Quit protection",
    description = "Stops accidental quits: press ⌘Q twice quickly to quit an app.",
    hotkey = { {"cmd"}, "q" },
    enabledByDefault = false,
    action = function()
      local app = hs.application.frontmostApplication()
      if not app then return end
      local now = hs.timer.secondsSinceEpoch()
      if now - lastPress < 1.0 then
        lastPress = 0
        app:kill()
      else
        lastPress = now
        hs.alert.show("Press ⌘Q again to quit " .. app:name(), 1)
      end
    end,
  }
end
