return function(ctx)
  local screenWatcher, wf, active = nil, nil, false
  local MIN_VISIBLE = 0.6   -- rescue windows with less than 60% on screen
  local windowScreen = {}   -- window id -> id of the screen it was last seen on
  local knownScreens = {}   -- screen ids currently connected
  local screenCount = 0     -- while this differs from reality, screens are changing

  local function log(...) print("MacAssist rescue: " .. string.format(...)) end

  -- Find a window by id on any desktop or full-screen space
  local function findWindow(id)
    local w = hs.window.get(id)
    if w then return w end
    if wf then
      for _, win in ipairs(wf:getWindows()) do
        if win:id() == id then return win end
      end
    end
    return nil
  end

  local function currentScreenIds()
    local ids = {}
    for _, s in ipairs(hs.screen.allScreens()) do ids[s:id()] = true end
    return ids
  end

  local function remember(w)
    -- Ignore moves while displays are changing, so we keep the old positions
    if #hs.screen.allScreens() ~= screenCount then return end
    if w and w:id() and w:screen() then windowScreen[w:id()] = w:screen():id() end
  end

  local function rememberAll()
    windowScreen = {}
    local list = wf and wf:getWindows() or hs.window.allWindows()
    for _, w in ipairs(list) do
      if w:isStandard() then remember(w) end
    end
  end

  -- How much of the window (0 to 1) is on some screen
  local function visibleFraction(w)
    local f = w:frame()
    local area = f.w * f.h
    if area <= 0 then return 1 end
    local seen = 0
    for _, s in ipairs(hs.screen.allScreens()) do
      local sf = s:frame()
      local ix = math.max(0, math.min(f.x + f.w, sf.x + sf.w) - math.max(f.x, sf.x))
      local iy = math.max(0, math.min(f.y + f.h, sf.y + sf.h) - math.max(f.y, sf.y))
      seen = seen + ix * iy
    end
    return seen / area
  end

  -- The middle of the title bar must be on a screen, or you can't drag it
  local function titleBarVisible(w)
    local f = w:frame()
    local x, y = f.x + f.w / 2, f.y + 15
    for _, s in ipairs(hs.screen.allScreens()) do
      local sf = s:frame()
      if x >= sf.x and x <= sf.x + sf.w and y >= sf.y and y <= sf.y + sf.h then return true end
    end
    return false
  end

  local function rescue(quiet)
    local count = 0
    for _, w in ipairs(hs.window.allWindows()) do
      if w:isStandard() and not w:isMinimized() and not w:isFullScreen() then
        local fraction = visibleFraction(w)
        if fraction == 0 then
          w:moveToScreen(hs.screen.mainScreen(), false, true)
          count = count + 1
        elseif fraction < MIN_VISIBLE or not titleBarVisible(w) then
          w:ensureIsInScreenBounds()
          count = count + 1
        end
      end
    end
    if count > 0 then
      hs.alert.show("Rescued " .. count .. " window" .. (count == 1 and "" or "s"))
    elseif not quiet then
      hs.alert.show("All windows are already on screen")
    end
  end

  -- A monitor was unplugged: bring the windows that were on it to the front
  local function bringBackFrom(goneScreens)
    local moved, tracked = {}, 0
    for id, screenId in pairs(windowScreen) do
      tracked = tracked + 1
      if goneScreens[screenId] then
        local w = findWindow(id)
        log("window %s was on the unplugged display -> %s", tostring(id), w and (w:title() or "?") or "not found")
        if w and not w:isMinimized() then table.insert(moved, w) end
      end
    end
    log("tracking %d windows, bringing back %d", tracked, #moved)
    if #moved == 0 then return end
    for _, w in ipairs(moved) do w:raise() end
    moved[1]:focus()
    hs.alert.show("🖥 Brought back " .. #moved .. " window" .. (#moved == 1 and "" or "s") .. " from the unplugged display")
  end

  local function onScreensChanged()
    local now = currentScreenIds()
    local gone = {}
    local anyGone = false
    for id in pairs(knownScreens) do
      if not now[id] then gone[id] = true anyGone = true end
    end
    knownScreens = now
    local goneList = {}
    for id in pairs(gone) do table.insert(goneList, tostring(id)) end
    log("displays changed, unplugged: %s", anyGone and table.concat(goneList, ", ") or "none")
    ctx.after(2, function()
      if not active then return end
      if anyGone then bringBackFrom(gone) end
      rescue(true)
      screenCount = #hs.screen.allScreens()
      rememberAll()
    end)
  end

  return {
    id = "lostWindowRescue",
    category = "Windows",
    title = "Lost window rescue",
    description = "When you unplug a monitor, brings its windows to the front. Press the hotkey to pull off-screen windows back into view.",
    hotkey = { {"ctrl", "alt"}, "l" },
    enabledByDefault = true,
    action = function() rescue(false) end,

    start = function()
      active = true
      knownScreens = currentScreenIds()
      screenCount = #hs.screen.allScreens()
      -- Keep track of which screen each window is on (only when windows change)
      -- setCurrentSpace(nil) = watch windows on every desktop and full-screen space
      wf = hs.window.filter.new():setCurrentSpace(nil)
      wf:subscribe({
        hs.window.filter.windowCreated, hs.window.filter.windowMoved,
        hs.window.filter.windowFocused,
      }, remember)
      rememberAll()
      log("started, tracking windows on %d display(s)", screenCount)
      screenWatcher = hs.screen.watcher.new(onScreensChanged)
      screenWatcher:start()
    end,

    stop = function()
      active = false
      if screenWatcher then screenWatcher:stop() screenWatcher = nil end
      if wf then wf:unsubscribeAll() wf = nil end
      windowScreen = {}
    end,
  }
end
