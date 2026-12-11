return function(ctx)
  local KEY = "MacAssist.savedLayout"
  return {
    id = "saveLayout",
    category = "Windows",
    title = "Save window layout",
    description = "Remembers where all your windows are, so you can restore them later.",
    hotkey = { {"ctrl", "alt"}, "1" },
    enabledByDefault = true,
    action = function()
      local layout = {}
      for _, w in ipairs(hs.window.allWindows()) do
        local app = w:application()
        if app and w:isStandard() and not w:isMinimized() then
          local f = w:frame()
          table.insert(layout, {
            app = app:bundleID() or app:name(),
            title = w:title() or "",
            x = f.x, y = f.y, w = f.w, h = f.h,
          })
        end
      end
      hs.settings.set(KEY, layout)
      hs.alert.show("💾 Saved layout of " .. #layout .. " windows")
    end,
  }
end
