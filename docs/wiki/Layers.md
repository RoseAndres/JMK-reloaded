# Layers

A layer is a second set of bindings that's active while you hold a button, its activator. It works like a Shift key for the controller: the D-pad can switch workspaces normally and send arrow keys while Triangle is held.

```json
"layers": [
  {
    "name": "square-move",
    "activator": { "type": "single", "element": "Button X" },
    "bindings": [
      {
        "input": { "type": "single", "element": "Left Shoulder" },
        "action": { "type": "keyPress", "keyCode": 123, "modifiers": ["control", "option", "command", "shift"], "key": "Hyper+Shift+Left" }
      }
    ]
  }
]
```

While the layer is on, its bindings replace the base bindings for the same inputs. Inputs the layer doesn't bind keep their base behavior. A `layerToggle` action turns a layer on or off without holding anything. See [Bindings and actions](Bindings-and-Actions.md).

## Tap actions

The activator can also do something of its own when tapped. Add `tapAction`, which can be any action, and optionally `tapTermMs` (default 200):

```json
{
  "name": "square-move",
  "activator": { "type": "single", "element": "Button X" },
  "tapAction": { "type": "keyPress", "keyCode": 51, "modifiers": [], "key": "Backspace" },
  "tapTermMs": 200,
  "bindings": [ ... ]
}
```

Holding the activator turns the layer on immediately. The tap action fires when you release the activator, but only if you held it for no longer than `tapTermMs` and pressed nothing else meanwhile. Using the layer never also triggers the tap.

This is the same idea as "mod-tap" or "tap-hold" keys on programmable keyboards.

## Tap-repeat

To repeat the tap action, add `tapRepeat`. All its fields are optional:

```json
"tapRepeat": { "quickTapMs": 200, "delayMs": 250, "intervalMs": 50 }
```

Tap the activator, then press and hold it again within `quickTapMs`. The tap action fires immediately, starts repeating after `delayMs`, then repeats every `intervalMs` until you let go. During that second press the layer stays off. A press that doesn't follow a tap closely enough is a normal layer hold.

With the example above, tapping Square sends Backspace once, and tapping then holding Square deletes repeatedly, like holding the key.
