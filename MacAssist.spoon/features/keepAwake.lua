return function(ctx)
  -- Apps that keep the screen awake while open. Add your own bundle IDs here
  -- (find one with: osascript -e 'id of app "AppName"')
  local APPS = {
    ["com.apple.iWork.Keynote"] = true,
    ["com.microsoft.Powerpoint"] = true,
    ["us.zoom.xos"] = true,
    ["com.apple.QuickTimePlayerX"] = true,
  }
  local watcher

  local function update()
    local any = false
    for _, app in ipairs(hs.application.runningApplications()) do
      if APPS[app:bundleID() or ""] then any = true break end
    end
    hs.caffeinate.set("displayIdle", any)
  end

  return {
    id = "keepAwake",
    category = "Power",
    title = "Keep awake for apps",
    description = "Stops the screen sleeping while Keynote, PowerPoint, Zoom or QuickTime is open.",
    enabledByDefault = false,

    start = function()
      watcher = hs.application.watcher.new(function(_, event)
        if event == hs.application.watcher.launched or event == hs.application.watcher.terminated then
          ctx.after(1, update)
        end
      end)
      watcher:start()
      update()
    end,

    stop = function()
      if watcher then watcher:stop() watcher = nil end
      hs.caffeinate.set("displayIdle", false)
    end,
  }
end
