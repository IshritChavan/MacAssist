return function(ctx)
  local PIN_KEY = "MacAssist.pinnedApps"
  local IDLE = 30 * 60   -- hide apps unused for this many seconds
  local lastUsed, watcher = {}, nil

  local function idOf(app) return app:bundleID() or app:name() or "" end

  -- Checked only when you switch apps, so nothing runs in the background
  local function sweep()
    local now = hs.timer.secondsSinceEpoch()
    local pinned = hs.settings.get(PIN_KEY) or {}
    local front = hs.application.frontmostApplication()
    for _, app in ipairs(hs.application.runningApplications()) do
      local id = idOf(app)
      local isFront = front and app:pid() == front:pid()
      if app:kind() == 1 and not isFront and not pinned[id] and not app:isHidden() then
        if not lastUsed[id] then
          lastUsed[id] = now
        elseif now - lastUsed[id] > IDLE then
          app:hide()
        end
      end
    end
  end

  return {
    id = "autoHideIdle",
    category = "Focus",
    title = "Auto-hide idle apps",
    description = "Hides apps you haven't used for 30 minutes (pinned apps stay).",
    enabledByDefault = false,

    start = function()
      watcher = hs.application.watcher.new(function(_, event, app)
        if event == hs.application.watcher.activated and app then
          lastUsed[idOf(app)] = hs.timer.secondsSinceEpoch()
          sweep()
        end
      end)
      watcher:start()
      sweep()
    end,

    stop = function()
      if watcher then watcher:stop() watcher = nil end
      lastUsed = {}
    end,
  }
end
