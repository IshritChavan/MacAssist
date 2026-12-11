return function(ctx)
  local KEY = "MacAssist.savedLayout"
  local watcher, lastCount, active = nil, 0, false

  local function restore(quiet)
    local layout = hs.settings.get(KEY)
    if not layout or #layout == 0 then
      if not quiet then hs.alert.show("No saved layout yet. Press ⌃⌥1 to save one") end
      return
    end
    local used, moved = {}, 0
    for _, w in ipairs(hs.window.allWindows()) do
      local app = w:application()
      if app and w:isStandard() and not w:isMinimized() then
        local id, title = app:bundleID() or app:name(), w:title() or ""
        local match
        -- Best match: same app and same window title; otherwise same app
        for i, e in ipairs(layout) do
          if not used[i] and e.app == id and e.title == title then match = i break end
        end
        if not match then
          for i, e in ipairs(layout) do
            if not used[i] and e.app == id then match = i break end
          end
        end
        if match then
          used[match] = true
          local e = layout[match]
          w:setFrame(hs.geometry.rect(e.x, e.y, e.w, e.h), 0)
          moved = moved + 1
        end
      end
    end
    if not quiet or moved > 0 then hs.alert.show("Restored " .. moved .. " windows") end
  end

  return {
    id = "restoreLayout",
    category = "Windows",
    title = "Restore window layout",
    description = "Puts windows back where you saved them. Runs by itself when you plug a monitor back in.",
    hotkey = { {"ctrl", "alt"}, "2" },
    enabledByDefault = true,
    action = function() restore(false) end,

    start = function()
      active = true
      lastCount = #hs.screen.allScreens()
      watcher = hs.screen.watcher.new(function()
        local count = #hs.screen.allScreens()
        if count > lastCount then
          ctx.after(2, function() if active then restore(true) end end)
        end
        lastCount = count
      end)
      watcher:start()
    end,

    stop = function()
      active = false
      if watcher then watcher:stop() watcher = nil end
    end,
  }
end
