return function(ctx)
  local EVERY = 20 * 60   -- seconds between reminders
  local timer

  local function cameraInUse()
    if not hs.camera then return false end
    for _, cam in ipairs(hs.camera.allCameras()) do
      if cam:isInUse() then return true end
    end
    return false
  end

  return {
    id = "eyeBreaks",
    category = "Focus",
    title = "Eye break reminders",
    description = "Every 20 minutes, reminds you to look 20 feet away for 20 seconds. Skips while your camera is on.",
    enabledByDefault = false,

    start = function()
      timer = hs.timer.doEvery(EVERY, function()
        if cameraInUse() then return end
        hs.alert.show("👀 Eye break: look at something 20 feet away for 20 seconds", 6)
      end)
    end,

    stop = function()
      if timer then timer:stop() timer = nil end
    end,
  }
end
