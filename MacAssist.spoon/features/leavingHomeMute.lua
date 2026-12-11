return function(ctx)
  local KEY = "MacAssist.homeWifi"
  local watcher

  local function check()
    local ssid = hs.wifi.currentNetwork()
    if not ssid then return end
    local home = hs.settings.get(KEY)
    if not home then
      hs.settings.set(KEY, ssid)
      hs.alert.show("🏠 Saved \"" .. ssid .. "\" as your home Wi-Fi")
      return
    end
    if ssid ~= home then
      local dev = hs.audiodevice.defaultOutputDevice()
      if dev and not dev:outputMuted() then
        dev:setOutputMuted(true)
        hs.alert.show("🔇 Not on home Wi-Fi: sound muted")
      end
    end
  end

  return {
    id = "leavingHomeMute",
    category = "Sound",
    title = "Mute away from home",
    description = "Mutes your Mac on any Wi-Fi except home. Turn it on while at home to set your home Wi-Fi.",
    enabledByDefault = false,

    start = function()
      if not hs.wifi.currentNetwork() then
        -- macOS hides Wi-Fi names from apps without Location access
        hs.location.start()
        hs.location.stop()
        hs.alert.show("Can't read your Wi-Fi name. Allow Hammerspoon in System Settings → Privacy & Security → Location Services", 6)
      end
      watcher = hs.wifi.watcher.new(check)
      watcher:start()
      check()
    end,

    stop = function()
      if watcher then watcher:stop() watcher = nil end
      hs.settings.clear(KEY)
    end,
  }
end
