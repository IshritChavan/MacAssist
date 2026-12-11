return function(ctx)
  local SAFE = 20       -- volume to drop to
  local LIMIT = 25      -- only lower it if it's above this
  local active = false

  local function check()
    if not active then return end
    local dev = hs.audiodevice.defaultOutputDevice()
    if not dev then return end
    local isSpeakers = dev:transportType() == "Built-in" and (dev:name() or ""):match("Speaker")
    if isSpeakers and (dev:outputVolume() or 0) > LIMIT then
      dev:setOutputVolume(SAFE)
      hs.alert.show("🔉 Switched to speakers: volume lowered to " .. SAFE .. "%")
    end
  end

  return {
    id = "volumeSafety",
    category = "Sound",
    title = "Volume safety",
    description = "When headphones disconnect and sound moves to the speakers, lowers the volume so it doesn't blast.",
    enabledByDefault = true,

    start = function()
      active = true
      hs.audiodevice.watcher.setCallback(function(event)
        if event == "dOut" then ctx.after(0.5, check) end
      end)
      hs.audiodevice.watcher.start()
    end,

    stop = function()
      active = false
      hs.audiodevice.watcher.stop()
    end,
  }
end
