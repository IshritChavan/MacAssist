# MacAssist

Small fixes for everyday macOS annoyances, plus accessibility helpers, packaged as a [Hammerspoon](https://www.hammerspoon.org) Spoon.

Everything lives in one 🪟 menu bar icon. Open a category to see what each feature does and tick it on or off. Your choices are saved. Hold **⌃⌥** for a second to see every shortcut.

## Features

### Windows
| Feature | Hotkey | What it does |
| --- | --- | --- |
| Minimise to Dock | ⌥⌘M | Minimises into the Dock even when Stage Manager is on |
| Stage Manager toggle | ⌥⌘S | Turns Stage Manager on/off |
| Unminimise last window | ⌃⌥U | Brings back the window you minimised most recently |
| Center window | ⌃⌥C | Moves the window to the middle of the screen |
| Reading mode | ⌃⌥W | Resizes the window to a comfortable reading width |
| Move to next display | ⌃⌥N | Sends the window to your other monitor |
| Window search | ⌃⌥J | Type to find any window, including minimised ones |
| Save / restore layout | ⌃⌥1 / ⌃⌥2 | Remembers where windows are; restores automatically when a monitor is plugged back in |
| Lost window rescue | ⌃⌥L | Brings off-screen windows back; runs automatically when a monitor is unplugged |

### Focus
| Feature | Hotkey | What it does |
| --- | --- | --- |
| Pin / unpin app | ⌃⌥P | Marks an app to stay visible |
| Hide unpinned apps | ⌃⌥H | Hides everything except pinned apps and the one you're in |
| Spotlight focus | ⌃⌥O | Dims everything except the active window |
| Focus session | ⌃⌥T | Hides unpinned apps and starts a 25-minute countdown |
| Focus border | auto | Coloured outline around the active window *(off by default)* |
| Auto-hide idle apps | auto | Hides apps unused for 30 minutes *(off by default)* |
| Eye break reminders | auto | 20-20-20 reminders that skip while your camera is on *(off by default)* |

### Accessibility
| Feature | Hotkey | What it does |
| --- | --- | --- |
| Find cursor | ⌃⌥F | Flashes a circle around the mouse pointer |
| Reading ruler | ⌃⌥G | Dims the screen except a strip that follows your mouse |
| Extra dim | ⌃⌥D | Dims below the lowest brightness (30% → 50% → 70% → off) |
| Read aloud | ⌃⌥R | Reads the highlighted text out loud |
| Hotkey cheat sheet | hold ⌃⌥ | Shows every MacAssist shortcut |
| Cursor follows focus | auto | Moves the mouse to the window you switch to *(off by default)* |

### Keyboard & Clipboard
| Feature | Hotkey | What it does |
| --- | --- | --- |
| Clipboard history | ⌃⌥B | Pick from your last 25 copies (passwords are skipped) |
| Paste as plain text | ⌃⌥V | Pastes without formatting |
| Quit protection | ⌘Q | Press ⌘Q twice to quit *(off by default)* |
| Caps Lock as Hyper key | Caps Lock | Caps Lock acts as ⌃⌥⇧⌘ *(experimental, off by default)* |

### Sound
| Feature | Hotkey | What it does |
| --- | --- | --- |
| Mic mute | ⌃⌥A | Mutes your mic everywhere, with a red badge while muted |
| Volume safety | auto | Lowers the volume when sound switches to the speakers |
| Mute away from home | auto | Mutes on any Wi-Fi except home *(off by default, needs Location access)* |

### Power
| Feature | Hotkey | What it does |
| --- | --- | --- |
| Keep awake for apps | auto | Keeps the screen on while Keynote, PowerPoint, Zoom or QuickTime is open *(off by default)* |
| Unplug at 80% reminder | auto | Reminds you to unplug at 80% *(off by default)* |

Everything is hotkey- or event-driven, so MacAssist uses almost no battery while idle.

## Setup

1. `brew install --cask hammerspoon`, then allow it in System Settings → Privacy & Security → **Accessibility**.
2. Put `MacAssist.spoon` in `~/.hammerspoon/Spoons/` (or double-click it).
3. Add to `~/.hammerspoon/init.lua`:
   ```lua
   hs.loadSpoon("MacAssist")
   spoon.MacAssist:start()
   ```
4. Reload Hammerspoon.

To change a hotkey, pass your own:
```lua
spoon.MacAssist:start({ minimizeToDock = { {"ctrl", "alt"}, "m" } })
```

## Adding a feature

Drop a new file in `MacAssist.spoon/features/`. It shows up in the menu automatically:

```lua
return function(ctx)
  return {
    id = "myFeature",
    category = "Windows",
    title = "My Feature",
    description = "One line about what it does.",
    hotkey = { {"ctrl", "alt"}, "x" },  -- optional
    enabledByDefault = true,
    action = function() end,           -- runs on the hotkey
    start = function() end,            -- optional: background features
    stop  = function() end,
  }
end
```

## Troubleshooting

**Hotkeys do nothing:** Hammerspoon needs Accessibility permission. Open the Console (🪟 → Open Console) and run `hs.accessibilityState()`. If it prints `false`, go to System Settings → Privacy & Security → Accessibility and turn Hammerspoon on. If it's already on, remove it with **−**, add it back with **+**, then restart Hammerspoon.

**A feature doesn't work:** 🪟 → Open Console shows an error for any feature that failed. The others keep working.

## License

MIT, see [LICENSE](LICENSE).
