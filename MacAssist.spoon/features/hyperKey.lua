return function(ctx)
  -- Caps Lock is remapped to F18 at the system level (hidutil), then while F18
  -- is held every key press gets ⌃⌥⇧⌘ added. Turning this off clears ALL
  -- hidutil key remaps, and the remap lasts until restart if Hammerspoon quits.
  local MAP_ON = [[hidutil property --set '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x70000006D}]}']]
  local MAP_OFF = [[hidutil property --set '{"UserKeyMapping":[]}']]
  local F18 = hs.keycodes.map["f18"]
  local tap, held = nil, false

  return {
    id = "hyperKey",
    category = "Keyboard & Clipboard",
    title = "Caps Lock as Hyper key (experimental)",
    description = "Holding Caps Lock acts as ⌃⌥⇧⌘, giving you shortcuts that never clash with other apps.",
    enabledByDefault = false,

    start = function()
      hs.execute(MAP_ON)
      local types = hs.eventtap.event.types
      tap = hs.eventtap.new({ types.keyDown, types.keyUp }, function(e)
        if e:getKeyCode() == F18 then
          held = (e:getType() == types.keyDown)
          return true
        end
        if held then
          e:setFlags({ ctrl = true, alt = true, shift = true, cmd = true })
        end
        return false
      end)
      tap:start()
    end,

    stop = function()
      if tap then tap:stop() tap = nil end
      held = false
      hs.execute(MAP_OFF)
    end,
  }
end
