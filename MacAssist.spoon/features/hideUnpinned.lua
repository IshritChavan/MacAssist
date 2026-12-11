return function(ctx)
  local KEY = "MacAssist.pinnedApps"
  return {
    id = "hideUnpinned",
    category = "Focus",
    title = "Hide unpinned apps",
    description = "Hides every app except pinned ones and the one you're using, and brings hidden pinned apps back.",
    hotkey = { {"ctrl", "alt"}, "h" },
    enabledByDefault = true,
    action = function()
      local pinned = hs.settings.get(KEY) or {}
      local front = hs.application.frontmostApplication()
      if next(pinned) == nil then
        hs.alert.show("Nothing pinned yet. Press ⌃⌥P in an app, or tick apps in 🪟 → Focus → Pinned apps")
      end
      local kept, hidden = {}, 0
      for _, app in ipairs(hs.application.runningApplications()) do
        if app:kind() == 1 then
          local id = app:bundleID() or app:name()
          local isFront = front and app:pid() == front:pid()
          if pinned[id] then
            if app:isHidden() then app:unhide() end
            table.insert(kept, app:name())
          elseif not isFront then
            app:hide()
            hidden = hidden + 1
          end
        end
      end
      if #kept > 0 then
        hs.alert.show("Hid " .. hidden .. " apps · Keeping " .. table.concat(kept, ", "), 2)
      end
    end,
  }
end
