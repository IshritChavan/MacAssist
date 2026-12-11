local obj = {}
obj.__index = obj
obj.name = "WindowAssist"
obj.version = "0.4.0"
obj.features = {}

local spoonPath = hs.spoons.scriptPath()
local timers = {}

local function after(s, fn)
  local t; t = hs.timer.doAfter(s, function() timers[t] = nil; fn() end)
  timers[t] = true
end

local ctx = {
  after = after,
  stageManager = dofile(spoonPath .. "lib/stageManager.lua"),
}

local function settingKey(id) return "WindowAssist." .. id end

-- Turn a hotkey spec like { {"cmd","alt"}, "m" } into "⌥⌘M"
local symbols = { ctrl = "⌃", alt = "⌥", shift = "⇧", cmd = "⌘" }
local function keyLabel(spec)
  if not spec then return nil end
  local s = ""
  for _, m in ipairs({ "ctrl", "alt", "shift", "cmd" }) do
    for _, used in ipairs(spec[1]) do
      if used == m then s = s .. symbols[m] end
    end
  end
  return s .. tostring(spec[2]):upper()
end

-- Small grey text used for descriptions in the menu
local function greyText(text)
  return hs.styledtext.new(text, {
    font = { size = 11 },
    color = { white = 0.5 },
  })
end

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

-- Pop-up listing every feature, its hotkey and what it does
function obj:showHelp()
  local lines = {}
  for _, f in ipairs(self.features) do
    local keys = f._keyLabel and ("  (" .. f._keyLabel .. ")") or ""
    local state = f.enabled and "On" or "Off"
    table.insert(lines, string.format("%s%s, %s\n%s", f.title, keys, state, f.description or ""))
  end
  table.insert(lines, "Turn features on or off by clicking them in the 🪟 menu.")
  hs.focus()
  hs.dialog.blockAlert("WindowAssist " .. self.version, table.concat(lines, "\n\n"), "OK")
end

function obj:buildMenu()
  self.menu = hs.menubar.new()
  self.menu:setTitle("🪟")
  self.menu:setTooltip("WindowAssist")
  self.menu:setMenu(function()
    local items = { { title = "WindowAssist " .. obj.version, disabled = true }, { title = "-" } }
    for _, f in ipairs(self.features) do
      local title = f.title
      if f._keyLabel then title = title .. "     " .. f._keyLabel end
      -- The feature itself: click to turn on/off, hover for tooltip
      table.insert(items, {
        title = title,
        checked = f.enabled,
        tooltip = f.description,
        fn = function() self:setFeature(f, not f.enabled) end,
      })
      -- Grey description line underneath (not clickable)
      if f.description then
        table.insert(items, { title = greyText("    " .. f.description), disabled = true })
      end
    end
    table.insert(items, { title = "-" })
    table.insert(items, { title = "How to use…", fn = function() self:showHelp() end })
    table.insert(items, { title = "Open Console", fn = hs.openConsole })
    table.insert(items, { title = "Reload", fn = hs.reload })
    return items
  end)
end

function obj:bindHotkeys(mapping)
  mapping = mapping or {}
  self:loadFeatures()
  for _, f in ipairs(self.features) do
    local spec = mapping[f.id] or f.hotkey
    if f.action and spec then
      f._hotkey = hs.hotkey.new(spec[1], spec[2], f.action)
      f._keyLabel = keyLabel(spec)
    end
  end
  self:apply()
  self:buildMenu()
  return self
end

obj.start = obj.bindHotkeys
return obj
