--- === MacAssist ===
---
--- Small fixes for everyday macOS annoyances, plus accessibility helpers.
--- Each feature lives in its own file in features/. Turn them on/off from the 🪟 menu.

local obj = {}
obj.__index = obj
obj.name = "MacAssist"
obj.version = "0.7.0"
obj.features = {}

-- Menu order for categories (anything else goes at the end)
local CATEGORY_ORDER = { "Windows", "Focus", "Accessibility", "Keyboard & Clipboard", "Sound", "Power" }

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
  features = obj.features,
}

local function settingKey(id) return "MacAssist." .. id end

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
  return hs.styledtext.new(text, { font = { size = 11 }, color = { white = 0.5 } })
end

local function categoryRank(cat)
  for i, c in ipairs(CATEGORY_ORDER) do
    if c == cat then return i end
  end
  return #CATEGORY_ORDER + 1
end

-- Load every .lua file in features/
function obj:loadFeatures()
  local files = {}
  for file in hs.fs.dir(spoonPath .. "features") do
    if file:match("%.lua$") then table.insert(files, file) end
  end
  for _, file in ipairs(files) do
    local ok, f = pcall(function() return dofile(spoonPath .. "features/" .. file)(ctx) end)
    if ok and type(f) == "table" and f.id then
      f.category = f.category or "Other"
      local saved = hs.settings.get(settingKey(f.id))
      if saved == nil then f.enabled = (f.enabledByDefault ~= false) else f.enabled = saved end
      table.insert(self.features, f)
    else
      print("MacAssist: couldn't load " .. file .. ": " .. tostring(f))
    end
  end
  -- Sort by category, then by title
  table.sort(self.features, function(a, b)
    local ra, rb = categoryRank(a.category), categoryRank(b.category)
    if ra ~= rb then return ra < rb end
    return a.title < b.title
  end)
end

local function safely(what, f, fn)
  local ok, err = pcall(fn)
  if not ok then print("MacAssist: " .. f.id .. " " .. what .. " failed: " .. tostring(err)) end
  return ok
end

-- Make hotkeys and background features match each feature's on/off setting
function obj:apply()
  for _, f in ipairs(self.features) do
    if f._hotkey then
      if f.enabled then f._hotkey:enable() else f._hotkey:disable() end
    end
    if f.enabled and not f._running and f.start then
      f._running = safely("start", f, f.start)
    elseif not f.enabled and f._running and f.stop then
      safely("stop", f, f.stop)
      f._running = false
    end
  end
end

function obj:setFeature(f, on)
  f.enabled = on
  hs.settings.set(settingKey(f.id), on)
  self:apply()
end

-- Group features by category, keeping the sorted order
local function groups(features)
  local byCat, order = {}, {}
  for _, f in ipairs(features) do
    if not byCat[f.category] then
      byCat[f.category] = {}
      table.insert(order, f.category)
    end
    table.insert(byCat[f.category], f)
  end
  return byCat, order
end

-- Pop-up listing every feature and its hotkey
function obj:showHelp()
  local byCat, order = groups(self.features)
  local lines = {}
  for _, cat in ipairs(order) do
    table.insert(lines, cat:upper())
    for _, f in ipairs(byCat[cat]) do
      local keys = f._keyLabel and ("  " .. f._keyLabel) or ""
      table.insert(lines, string.format("%s %s%s", f.enabled and "✓" or "  ", f.title, keys))
    end
    table.insert(lines, "")
  end
  table.insert(lines, "Open a category in the 🪟 menu to see what each feature does and turn it on or off.")
  hs.focus()
  hs.dialog.blockAlert("MacAssist " .. self.version, table.concat(lines, "\n"), "OK")
end

function obj:buildMenu()
  self.menu = hs.menubar.new()
  self.menu:setTitle("🪟")
  self.menu:setTooltip("MacAssist")
  -- Rebuilt every time it's opened, so the checkmarks are always current
  self.menu:setMenu(function()
    local items = { { title = "MacAssist " .. obj.version, disabled = true }, { title = "-" } }
    local byCat, order = groups(self.features)
    for _, cat in ipairs(order) do
      local sub, onCount = {}, 0
      for _, f in ipairs(byCat[cat]) do
        if f.enabled then onCount = onCount + 1 end
        local title = f.title
        if f._keyLabel then title = title .. "     " .. f._keyLabel end
        table.insert(sub, {
          title = title,
          checked = f.enabled,
          tooltip = f.description,
          fn = function() self:setFeature(f, not f.enabled) end,
        })
        if f.description then
          table.insert(sub, { title = greyText("    " .. f.description), disabled = true })
        end
        -- Features can add their own extra menu items (e.g. a list of pinned apps)
        if f.menu and f.enabled then
          local ok, extra = pcall(f.menu)
          if ok and type(extra) == "table" then
            for _, item in ipairs(extra) do table.insert(sub, item) end
          elseif not ok then
            print("MacAssist: " .. f.id .. " menu failed: " .. tostring(extra))
          end
        end
      end
      table.insert(items, {
        title = string.format("%s  (%d/%d on)", cat, onCount, #byCat[cat]),
        menu = sub,
      })
    end
    table.insert(items, { title = "-" })
    table.insert(items, { title = "How to use…", fn = function() self:showHelp() end })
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
      f._hotkey = hs.hotkey.new(spec[1], spec[2], function()
        safely("action", f, f.action)
      end)
      f._keyLabel = keyLabel(spec)
    end
  end
  self:apply()
  self:buildMenu()
  return self
end

obj.start = obj.bindHotkeys
return obj
