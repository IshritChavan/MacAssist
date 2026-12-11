return function(ctx)
  return {
    id = "pastePlainText",
    category = "Keyboard & Clipboard",
    title = "Paste as plain text",
    description = "Pastes what you copied without fonts, colours or links.",
    hotkey = { {"ctrl", "alt"}, "v" },
    enabledByDefault = true,
    action = function()
      local text = hs.pasteboard.getContents()
      if not text then return end
      hs.pasteboard.setContents(text)
      hs.eventtap.keyStroke({"cmd"}, "v")
    end,
  }
end
