return function(ctx)
  local synth
  return {
    id = "readAloud",
    category = "Accessibility",
    title = "Read aloud",
    description = "Reads the highlighted text out loud. Press again to stop.",
    hotkey = { {"ctrl", "alt"}, "r" },
    enabledByDefault = true,
    action = function()
      if synth and synth:isSpeaking() then synth:stop() return end
      local old = hs.pasteboard.getContents()
      local count = hs.pasteboard.changeCount()
      hs.eventtap.keyStroke({"cmd"}, "c")
      ctx.after(0.2, function()
        if hs.pasteboard.changeCount() == count then
          hs.alert.show("Select some text first")
          return
        end
        local text = hs.pasteboard.getContents()
        if old then hs.pasteboard.setContents(old) end
        if not text or text == "" then hs.alert.show("Select some text first") return end
        synth = synth or hs.speech.new()
        synth:speak(text)
      end)
    end,
  }
end
