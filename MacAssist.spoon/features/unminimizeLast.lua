return function(ctx)
  local wf
  local stack = {}   -- ids of windows, most recently minimised last

  return {
    id = "unminimizeLast",
    category = "Windows",
    title = "Unminimise last window",
    description = "Brings back the window you minimised most recently.",
    hotkey = { {"ctrl", "alt"}, "u" },
    enabledByDefault = true,

    start = function()
      wf = hs.window.filter.new()
      wf:subscribe(hs.window.filter.windowMinimized, function(win)
        if win and win:id() then table.insert(stack, win:id()) end
      end)
    end,

    stop = function()
      if wf then wf:unsubscribeAll() wf = nil end
      stack = {}
    end,

    action = function()
      while #stack > 0 do
        local w = hs.window.get(table.remove(stack))
        if w and w:isMinimized() then
          w:unminimize()
          w:focus()
          return
        end
      end
      local any = hs.window.minimizedWindows()[1]
      if any then
        any:unminimize()
        any:focus()
      else
        hs.alert.show("No minimised windows")
      end
    end,
  }
end
