return function(ctx)
  local MAX = 25
  local history = {}
  local watcher, chooser, lastCount

  -- Remember new text copies (skip passwords and empty text)
  local function onCopy()
    for _, t in ipairs(hs.pasteboard.contentTypes() or {}) do
      if t == "org.nspasteboard.ConcealedType" or t == "org.nspasteboard.TransientType" then return end
    end
    local text = hs.pasteboard.readString()
    if not text or text:match("^%s*$") then return end
    for i, v in ipairs(history) do
      if v == text then table.remove(history, i) break end
    end
    table.insert(history, 1, text)
    if #history > MAX then table.remove(history) end
  end

  local function shorten(text)
    local one = text:gsub("%s+", " ")
    local cut = utf8.offset(one, 81)
    if cut and cut <= #one then one = one:sub(1, cut - 1) .. "…" end
    return one
  end

  local function choices()
    local out = {}
    for i, text in ipairs(history) do
      table.insert(out, { text = shorten(text), subText = (i == 1) and "Current clipboard" or nil, index = i })
    end
    if #history > 0 then
      table.insert(out, { text = "🗑 Clear clipboard history", clear = true })
    end
    return out
  end

  local function pick(choice)
    if not choice then return end
    if choice.clear then history = {} hs.alert.show("Clipboard history cleared") return end
    hs.pasteboard.setContents(history[choice.index])
    ctx.after(0.1, function() hs.eventtap.keyStroke({"cmd"}, "v") end)
  end

  return {
    id = "clipboardHistory",
    category = "Keyboard & Clipboard",
    title = "Clipboard history",
    description = "Remembers your last 25 copied texts. Press the hotkey to pick one and paste it.",
    hotkey = { {"ctrl", "alt"}, "b" },
    enabledByDefault = true,

    start = function()
      if hs.pasteboard.watcher then
        watcher = hs.pasteboard.watcher.new(onCopy)
        watcher:start()
      else
        -- Older Hammerspoon: check for new copies once a second (very cheap)
        lastCount = hs.pasteboard.changeCount()
        watcher = hs.timer.doEvery(1, function()
          local c = hs.pasteboard.changeCount()
          if c ~= lastCount then lastCount = c onCopy() end
        end)
      end
    end,

    stop = function()
      if watcher then watcher:stop() watcher = nil end
      history = {}
    end,

    action = function()
      if #history == 0 then hs.alert.show("Nothing copied yet") return end
      chooser = chooser or hs.chooser.new(pick)
      chooser:placeholderText("Search clipboard history…")
      chooser:choices(choices())
      chooser:show()
    end,
  }
end
