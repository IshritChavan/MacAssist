return function(ctx)
  local PIN_KEY = "MacAssist.pinnedApps"
  local LENGTH = 25 * 60   -- session length in seconds
  local menu, timer, endsAt

  local function finish(msg)
    if timer then timer:stop() timer = nil end
    if menu then menu:delete() menu = nil end
    endsAt = nil
    if msg then hs.alert.show(msg, 4) end
  end

  local function hideUnpinned()
    local pinned = hs.settings.get(PIN_KEY) or {}
    local front = hs.application.frontmostApplication()
    for _, app in ipairs(hs.application.runningApplications()) do
      local id = app:bundleID() or app:name()
      local isFront = front and app:pid() == front:pid()
      if app:kind() == 1 and not isFront and not pinned[id] then app:hide() end
    end
  end

  local function tick()
    if not endsAt or not menu then return end
    local left = math.max(0, math.floor(endsAt - hs.timer.secondsSinceEpoch()))
    menu:setTitle(string.format("🎯 %d:%02d", math.floor(left / 60), left % 60))
    if left <= 0 then finish("🎯 Focus session done. Take a break!") end
  end

  return {
    id = "focusSession",
    category = "Focus",
    title = "Focus session",
    description = "Hides unpinned apps and starts a 25-minute countdown in the menu bar. Press again to end it.",
    hotkey = { {"ctrl", "alt"}, "t" },
    enabledByDefault = true,
    action = function()
      if endsAt then finish("Focus session ended") return end
      hideUnpinned()
      endsAt = hs.timer.secondsSinceEpoch() + LENGTH
      menu = hs.menubar.new()
      menu:setMenu({ { title = "End focus session", fn = function() finish("Focus session ended") end } })
      tick()
      timer = hs.timer.doEvery(1, tick)
      hs.alert.show("🎯 Focus session started: 25 minutes")
    end,
    stop = function() finish() end,
  }
end
