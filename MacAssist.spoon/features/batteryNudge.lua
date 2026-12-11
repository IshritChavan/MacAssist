return function(ctx)
  local TARGET = 80
  local watcher, nudged = nil, false

  local function check()
    local pct = hs.battery.percentage()
    if not pct then return end   -- no battery (desktop Mac)
    if hs.battery.powerSource() ~= "AC Power" then
      nudged = false
      return
    end
    if pct >= TARGET and not nudged then
      nudged = true
      hs.alert.show("🔋 Battery at " .. math.floor(pct) .. "%, you can unplug", 5)
    end
  end

  return {
    id = "batteryNudge",
    category = "Power",
    title = "Unplug at 80% reminder",
    description = "Reminds you to unplug at 80% to help your battery last longer.",
    enabledByDefault = false,

    start = function()
      watcher = hs.battery.watcher.new(check)
      watcher:start()
      check()
    end,

    stop = function()
      if watcher then watcher:stop() watcher = nil end
    end,
  }
end
