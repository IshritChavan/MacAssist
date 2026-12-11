return function(ctx)
  local chooser

  local function choices()
    local out = {}
    for _, w in ipairs(hs.window.allWindows()) do
      local app = w:application()
      if app and w:isStandard() then
        local title = w:title()
        if not title or title == "" then title = app:name() end
        local bundle = app:bundleID()
        table.insert(out, {
          text = title,
          subText = app:name() .. (w:isMinimized() and "  ·  minimised" or ""),
          image = bundle and hs.image.imageFromAppBundle(bundle) or nil,
          id = w:id(),
        })
      end
    end
    return out
  end

  local function pick(choice)
    if not choice then return end
    local w = hs.window.get(choice.id)
    if not w then return end
    if w:isMinimized() then w:unminimize() end
    w:focus()
  end

  return {
    id = "windowSearch",
    category = "Windows",
    title = "Window search",
    description = "Type to find any open window, including minimised ones, and jump to it.",
    hotkey = { {"ctrl", "alt"}, "j" },
    enabledByDefault = true,
    action = function()
      chooser = chooser or hs.chooser.new(pick)
      chooser:placeholderText("Search windows…")
      chooser:searchSubText(true)
      chooser:choices(choices())
      chooser:show()
    end,
  }
end
