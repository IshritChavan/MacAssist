return function(ctx)
  local tap, timer, alertId

  local function hide()
    if timer then timer:stop() timer = nil end
    if alertId then hs.alert.closeSpecific(alertId) alertId = nil end
  end

  local function show()
    local byCat, order = {}, {}
    for _, f in ipairs(ctx.features) do
      if f.enabled and f._keyLabel then
        if not byCat[f.category] then
          byCat[f.category] = {}
          table.insert(order, f.category)
        end
        table.insert(byCat[f.category], string.format("%-5s %s", f._keyLabel, f.title))
      end
    end
    local lines = {}
    for _, cat in ipairs(order) do
      table.insert(lines, cat:upper())
      for _, l in ipairs(byCat[cat]) do table.insert(lines, "  " .. l) end
      table.insert(lines, "")
    end
    alertId = hs.alert.show(table.concat(lines, "\n"),
      { textFont = "Menlo", textSize = 15, radius = 12 }, hs.screen.mainScreen(), 30)
  end

  return {
    id = "cheatSheet",
    category = "Accessibility",
    title = "Hotkey cheat sheet (hold ⌃⌥)",
    description = "Hold Control + Option for a second to see every MacAssist shortcut.",
    enabledByDefault = true,

    start = function()
      local types = hs.eventtap.event.types
      tap = hs.eventtap.new({ types.flagsChanged, types.keyDown }, function(e)
        if e:getType() == types.keyDown then
          hide()
          return false
        end
        local f = e:getFlags()
        if f.ctrl and f.alt and not f.cmd and not f.shift then
          if not timer and not alertId then
            timer = hs.timer.doAfter(1, function() timer = nil show() end)
          end
        else
          hide()
        end
        return false
      end)
      tap:start()
    end,

    stop = function()
      if tap then tap:stop() tap = nil end
      hide()
    end,
  }
end
