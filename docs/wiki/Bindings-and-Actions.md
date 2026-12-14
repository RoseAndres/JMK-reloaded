# Bindings and actions

A binding connects an input to an action:

```json
{
  "input": { "type": "single", "element": "Button A" },
  "action": { "type": "keyPress", "keyCode": 36, "modifiers": [], "key": "Return" },
  "holdBehavior": { "type": "onPress" }
}
```

`holdBehavior` is optional and defaults to `onPress`.

## Inputs

| Type | Example | Meaning |
|---|---|---|
| `single` | `{ "type": "single", "element": "Button A" }` | One control. Element names are listed in [Profiles](Profiles.md#controller-element-names). |
| `chord` | `{ "type": "chord", "elements": ["Left Shoulder", "Right Shoulder"] }` | Several controls pressed together, within 50 ms of each other. |

## Actions

| Type | Fields | Example |
|---|---|---|
| `keyPress` | `keyCode`, `modifiers`, optional `key` label | `{ "type": "keyPress", "keyCode": 49, "modifiers": ["command"], "key": "Cmd+Space" }` |
| `mouseClick` | `button`: `left`, `right` or `middle` | `{ "type": "mouseClick", "button": "left" }` |
| `mouseMove` | `dx`, `dy` | `{ "type": "mouseMove", "dx": 10, "dy": 0 }` |
| `scroll` | `dx`, `dy` | `{ "type": "scroll", "dx": 0, "dy": -3 }` |
| `macro` | `steps`, optional `repeatCount` and `name` | See [Macros](#macros). |
| `shell` | `command` (absolute path), optional `arguments` | `{ "type": "shell", "command": "/usr/bin/open", "arguments": ["-a", "Safari"] }` |
| `profileSwitch` | `profileName` | `{ "type": "profileSwitch", "profileName": "games" }` |
| `layerToggle` | `layerName` | `{ "type": "layerToggle", "layerName": "square-move" }` |
| `none` | | Does nothing. Useful to block a control in one profile. |

`modifiers` can include `command`, `option`, `control`, `shift` and `fn`. Use `[]` for none. A `shell` command must be an absolute path to an existing executable; it runs on press.

### Key codes

`keyCode` is a macOS virtual key code. Common ones:

| Key | Code | Key | Code |
|---|---|---|---|
| Return | 36 | Left / Right arrow | 123 / 124 |
| Tab | 48 | Down / Up arrow | 125 / 126 |
| Space | 49 | Page Up / Page Down | 116 / 121 |
| Delete (Backspace) | 51 | Home / End | 115 / 119 |
| Escape | 53 | Forward Delete | 117 |
| 1 / 2 / 3 / 4 / 5 | 18 / 19 / 20 / 21 / 23 | Minus / Equal | 27 / 24 |
| W / A / S / D | 13 / 0 / 1 / 2 | Command / Shift / Option / Control | 55 / 56 / 58 / 59 |

The profile editor's key picker fills in codes for you. To find any other key, search for "macOS virtual key codes".

### Macros

```json
{
  "type": "macro",
  "name": "save and close",
  "repeatCount": 1,
  "steps": [
    { "action": { "type": "keyPress", "keyCode": 1, "modifiers": ["command"] }, "delayMs": 200 },
    { "action": { "type": "keyPress", "keyCode": 13, "modifiers": ["command"] }, "delayMs": 0, "holdMs": 50 }
  ]
}
```

Each step presses its action, holds it for `holdMs` (default 0), releases it, then waits `delayMs` before the next step. Delays and holds are capped at 10 seconds, and `repeatCount` at 1000.

## Hold behaviors

| Type | Behavior |
|---|---|
| `onPress` | Default. The action is pressed when the input is pressed and released when it's released, so a held key stays held. |
| `onRelease` | The action fires when the input is released. |
| `whileHeld` | The action repeats every `repeatIntervalMs` while the input is held. |
| `toggle` | The first press turns the action on and the next turns it off. |

For `whileHeld`, add `repeatDelayMs` to wait before the first repeat, like keyboard auto-repeat, so a short tap fires only once:

```json
"holdBehavior": { "type": "whileHeld", "repeatIntervalMs": 50, "repeatDelayMs": 300 }
```

Without `repeatDelayMs`, the first repeat comes one interval after the press.

## Held modifier buttons

To make a button act as Command, Shift, Option, Control or Fn, bind it to that modifier's key code with an empty `modifiers` array:

```json
{
  "input": { "type": "single", "element": "Right Shoulder" },
  "action": { "type": "keyPress", "keyCode": 55, "modifiers": [], "key": "Command" }
}
```

While the button is held, the modifier applies to other key presses and to clicks. Holding a Command button and a Shift button and pressing a D-pad button bound to Left Arrow sends Command+Shift+Left. Two buttons can hold the same modifier; it stays active until both are released. Use `toggle` to make the modifier sticky.

Key codes: Command `55` (right `54`), Shift `56` (right `60`), Option `58` (right `61`), Control `59` (right `62`), Fn `63`. A modifier key with a non-empty `modifiers` array is sent as an ordinary shortcut instead. Held modifiers are released when the profile changes, mapping stops, or the controller disconnects.

## Press thresholds

A binding counts an input as pressed once its value passes 0.1. For analog controls such as triggers, set a different point per element:

```json
"pressThresholds": { "Left Trigger": 0.3, "Right Trigger": 0.3 }
```

A press fires when the value rises above the threshold and releases when it falls back to it or below. Values are clamped to 0–0.99. This applies to triggers used in bindings, including in layers. Triggers configured under `triggers` use their own `threshold` instead.

## Turbo

Set `turboButton` to an element name in the profile. Hold that button and press another to turn turbo on or off for it. While turbo is on, holding the button fires its action repeatedly, every `turboRateMs` (default 80).
