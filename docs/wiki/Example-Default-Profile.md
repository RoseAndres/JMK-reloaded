# Example: the default profile

[`Examples/profiles/default.json`](../../Examples/profiles/default.json) is JoyMapKit's original starter profile, and the best place to start. It works in every app (`"appBundleIDs": ["*"]`), needs nothing else installed, and turns the controller into a basic keyboard and mouse.

| Control | Action |
|---|---|
| A (Cross) | Return |
| B (Circle) | Escape |
| X (Square) | Space |
| Y (Triangle) | Tab |
| Left Shoulder | Shift+Tab |
| Right Shoulder | Tab |
| D-pad | Arrow keys |
| Menu (Options ☰) | Escape |
| Right stick | Mouse cursor, quadratic curve, sensitivity 1.5 |
| Left stick | Scroll |
| Right Trigger | Left click |
| Left Trigger | Right click |

To use it, copy it into your profiles folder. JoyMapKit picks it up within a second. This replaces any `default.json` already there, so back that up first if you've changed it:

```bash
cp Examples/profiles/default.json ~/.config/joymapkit/profiles/
```

## Making it yours

Small additions that use this fork's features. Each goes into the matching part of the profile, and takes effect as soon as you save.

**Repeat the arrow keys when a D-pad button is held**, like holding a keyboard key. Add `holdBehavior` to each D-pad binding:

```json
{
  "input": { "type": "single", "element": "Direction Pad Down" },
  "action": { "type": "keyPress", "keyCode": 125, "modifiers": [], "key": "Down Arrow" },
  "holdBehavior": { "type": "whileHeld", "repeatIntervalMs": 50, "repeatDelayMs": 300 }
}
```

**Give Square a second job.** Remove the Button X binding, then add a layer: tapping Square still sends Space, and holding it turns the shoulder buttons into browser tab switching.

```json
"layers": [
  {
    "name": "tabs",
    "activator": { "type": "single", "element": "Button X" },
    "tapAction": { "type": "keyPress", "keyCode": 49, "modifiers": [], "key": "Space" },
    "bindings": [
      {
        "input": { "type": "single", "element": "Left Shoulder" },
        "action": { "type": "keyPress", "keyCode": 48, "modifiers": ["control", "shift"], "key": "Ctrl+Shift+Tab" }
      },
      {
        "input": { "type": "single", "element": "Right Shoulder" },
        "action": { "type": "keyPress", "keyCode": 48, "modifiers": ["control"], "key": "Ctrl+Tab" }
      }
    ]
  }
]
```

**Pause it in games.** Nothing to add: [game mode](Game-Mode.md) is on by default.

See [Bindings and actions](Bindings-and-Actions.md), [Layers](Layers.md) and [Sticks and triggers](Sticks-and-Triggers.md) for everything else.

## Other examples

`Examples/profiles/` also has:

- `claude-code.json` and `ghostty-terminal.json`: terminal profiles for coding from the couch. See [Use cases](Use-Cases.md).
- `dualsense-omniwm.json`: an advanced desktop setup for the OmniWM tiling window manager. It relies on OmniWM and its keyboard shortcuts, so it's a reference rather than a starting point.
