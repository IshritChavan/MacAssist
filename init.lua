local obj = {}
obj.__index = obj
obj.name = "WindowAssist"
obj.version = "0.3.0"
obj.features = {}

local spoonPath = hs.spoons.scriptPath()
local timers = {}

-- Run fn after s seconds (keeps the timer alive until it fires)
local function after(s, fn)
  local t; t = hs.timer.doAfter(s, function() timers[t] = nil; fn() end)
  timers[t] = true
end

-- Everything a feature file is given
local ctx = {
  after = after,
  stageManager = dofile(spoonPath .. "lib/stageManager.lua"),
}

local function settingKey(id) return "WindowAssist." .. id end

-- Load every .lua file in features/, in alphabetical order
function obj:loadFeatures()
  local files = {}
  for file in hs.fs.dir(spoonPath .. "features") do
    if file:match("%.lua$") then table.insert(files, file) end
  end
  table.sort(files)
  for _, file in ipairs(files) do
    local ok, f = pcall(function() return dofile(spoonPath .. "features/" .. file)(ctx) end)
    if ok and type(f) == "table" and f.id then
      local saved = hs.settings.get(settingKey(f.id))
      if saved == nil then f.enabled = (f.enabledByDefault ~= false) else f.enabled = saved end
      table.insert(self.features, f)
    else
      print("WindowAssist: couldn't load " .. file .. ": " .. tostring(f))
    end
  end
end

-- Make hotkeys and background features match each feature's on/off setting
function obj:apply()
  for _, f in ipairs(self.features) do
    if f._hotkey then
      if f.enabled then f._hotkey:enable() else f._hotkey:disable() end
    end
    if f.enabled and not f._running and f.start then
      f.start(); f._running = true
    elseif not f.enabled and f._running and f.stop then
      f.stop(); f._running = false
    end
  end
end

function obj:setFeature(f, on)
  f.enabled = on
  hs.settings.set(settingKey(f.id), on)
  self:apply()
end

function obj:buildMenu()
  self.menu = hs.menubar.new()
  self.menu:setTitle("🪟")
  self.menu:setTooltip("WindowAssist")
  self.menu:setMenu(function()
    local items = { { title = "WindowAssist " .. obj.version, disabled = true }, { title = "-" } }
    for _, f in ipairs(self.features) do
      table.insert(items, {
        title = f.title,
        checked = f.enabled,
        fn = function() self:setFeature(f, not f.enabled) end,
      })
    end
    table.insert(items, { title = "-" })
    table.insert(items, { title = "Open Console", fn = hs.openConsole })
    table.insert(items, { title = "Reload", fn = hs.reload })
    return items
  end)
end

-- Optional `mapping` overrides a feature's default hotkey, e.g.
-- { minimizeToDock = { {"ctrl","alt"}, "m" } }
function obj:bindHotkeys(mapping)
  mapping = mapping or {}
  self:loadFeatures()
  for _, f in ipairs(self.features) do
    local spec = mapping[f.id] or f.hotkey
    if f.action and spec then
      f._hotkey = hs.hotkey.new(spec[1], spec[2], f.action)
    end
  end
  self:apply()
  self:buildMenu()
  return self
end

obj.start = obj.bindHotkeys
return obj
