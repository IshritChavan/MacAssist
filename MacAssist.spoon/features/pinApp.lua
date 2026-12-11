return function(ctx)
  local KEY = "MacAssist.pinnedApps"

  local function toggle(id, name)
    local pinned = hs.settings.get(KEY) or {}
    if pinned[id] then
      pinned[id] = nil
      hs.alert.show("Unpinned " .. name)
    else
      pinned[id] = true
      hs.alert.show("📌 Pinned " .. name)
    end
    hs.settings.set(KEY, pinned)
  end

  return {
    id = "pinApp",
    category = "Focus",
    title = "Pin / unpin app",
    description = "Marks the current app to stay visible when apps get hidden. Or tick apps in the list below.",
    hotkey = { {"ctrl", "alt"}, "p" },
    enabledByDefault = true,

    action = function()
      local app = hs.application.frontmostApplication()
      if not app then return end
      toggle(app:bundleID() or app:name(), app:name())
    end,

    -- "📌 Pinned apps" submenu: tick any open app to pin it without switching to it
    menu = function()
      local pinned = hs.settings.get(KEY) or {}
      local apps, seen = {}, {}
      for _, app in ipairs(hs.application.runningApplications()) do
        if app:kind() == 1 and app:name() then table.insert(apps, app) end
      end
      table.sort(apps, function(a, b) return a:name():lower() < b:name():lower() end)

      local list, count = {}, 0
      for _, app in ipairs(apps) do
        local id, name = app:bundleID() or app:name(), app:name()
        seen[id] = true
        if pinned[id] then count = count + 1 end
        table.insert(list, { title = name, checked = pinned[id] == true, fn = function() toggle(id, name) end })
      end
      -- Pinned apps that aren't open right now
      for id in pairs(pinned) do
        if not seen[id] then
          count = count + 1
          local name = id:match("([^%.]+)$") or id
          table.insert(list, { title = name .. "  (not open)", checked = true, fn = function() toggle(id, name) end })
        end
      end
      if count > 0 then
        table.insert(list, { title = "-" })
        table.insert(list, { title = "Unpin all", fn = function()
          hs.settings.set(KEY, {})
          hs.alert.show("Unpinned all apps")
        end })
      end
      return { { title = "    📌 Pinned apps (" .. count .. ")", menu = list } }
    end,
  }
end
