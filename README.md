# WindowAssist

Small fixes for everyday macOS window annoyances, packaged as a [Hammerspoon](https://www.hammerspoon.org) Spoon.

## Features

| Feature | Hotkey | What it does |
| --- | --- | --- |
| Minimise to Dock | ⌘⌥M | Minimises the current window into the Dock even with Stage Manager on, instead of sending it to the side strip. |
| Stage Manager toggle | ⌘⌥S | Turns Stage Manager on/off. |

Turn features on or off from the 🪟 menu in the menu bar. Your choices are saved.

## Setup

1. `brew install --cask hammerspoon`, then allow it in System Settings → Privacy & Security → Accessibility.
2. Put `WindowAssist.spoon` in `~/.hammerspoon/Spoons/`.
3. Add to `~/.hammerspoon/init.lua`:
   ```lua
   hs.loadSpoon("WindowAssist")
   spoon.WindowAssist:start()
   ```
4. Reload Hammerspoon.

## Adding a feature

Drop a new file in `WindowAssist.spoon/features/`. It shows up in the menu automatically:

```lua
return function(ctx)
  return {
    id = "myFeature",
    title = "My Feature",
    hotkey = { {"cmd", "alt"}, "x" },  -- optional
    enabledByDefault = true,
    action = function() end,           -- runs on the hotkey
    start = function() end,            -- optional: background features
    stop  = function() end,
  }
end
```

## Troubleshooting

**Hotkeys do nothing:** Hammerspoon needs Accessibility permission. Open the Hammerspoon Console (🪟 → Open Console) and run `hs.accessibilityState()`. If it prints `false`, go to System Settings → Privacy & Security → Accessibility and turn Hammerspoon on. If it's already on, remove it with **−**, add it back with **+**, then restart Hammerspoon.
