return function(ctx)
  local pill, savedVolume

  local function showPill(show)
    if pill then pill:delete() pill = nil end
    if not show then return end
    local sf = hs.screen.mainScreen():frame()
    local w, h = 150, 30
    pill = hs.canvas.new({ x = sf.x + sf.w - w - 12, y = sf.y + 8, w = w, h = h })
    pill:appendElements(
      { type = "rectangle", action = "fill",
        fillColor = { red = 0.85, green = 0.15, blue = 0.15, alpha = 0.92 },
        roundedRectRadii = { xRadius = 15, yRadius = 15 } },
      { type = "text", text = "🎙 Mic muted", textSize = 14, textColor = { white = 1 },
        textAlignment = "center", frame = { x = 0, y = 6, w = w, h = h - 6 } }
    )
    pill:level(hs.canvas.windowLevels.overlay)
    pill:behavior({ "canJoinAllSpaces", "stationary" })
    pill:show()
  end

  local function isMuted(dev)
    return dev:inputMuted() == true or savedVolume ~= nil
  end

  -- Some microphones can't be muted directly, so fall back to volume 0
  local function setMuted(dev, muted)
    if dev:setInputMuted(muted) then
      savedVolume = nil
      return
    end
    if muted then
      savedVolume = dev:inputVolume() or 75
      dev:setInputVolume(0)
    else
      dev:setInputVolume(savedVolume or 75)
      savedVolume = nil
    end
  end

  return {
    id = "micMute",
    category = "Sound",
    title = "Mic mute",
    description = "Mutes or unmutes your microphone everywhere. Shows a red badge while muted.",
    hotkey = { {"ctrl", "alt"}, "a" },
    enabledByDefault = true,
    action = function()
      local dev = hs.audiodevice.defaultInputDevice()
      if not dev then hs.alert.show("No microphone found") return end
      local muted = not isMuted(dev)
      setMuted(dev, muted)
      showPill(muted)
      hs.alert.show(muted and "🎙 Mic muted" or "🎙 Mic on", 0.8)
    end,
    stop = function()
      local dev = hs.audiodevice.defaultInputDevice()
      if dev and isMuted(dev) then setMuted(dev, false) end
      showPill(false)
    end,
  }
end
