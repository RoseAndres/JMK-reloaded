# Sticks and triggers

## Sticks

Configure each stick under `sticks`, keyed by `Left Thumbstick` or `Right Thumbstick`:

```json
"sticks": {
  "Left Thumbstick": {
    "mode": "scroll",
    "deadzone": 0.15,
    "outerDeadzone": 0.95,
    "sensitivity": 1.0,
    "scrollSpeed": 5.0,
    "responseCurve": { "type": "linear" }
  },
  "Right Thumbstick": {
    "mode": "mouse",
    "deadzone": 0.1,
    "outerDeadzone": 0.95,
    "sensitivity": 1.5,
    "responseCurve": { "type": "quadratic" }
  }
}
```

| Mode | Behavior |
|---|---|
| `mouse` | Moves the cursor. Speed grows with how far you push. |
| `scroll` | Scrolls. `scrollSpeed` (default 5) sets the speed. |
| `wasd` | Holds W, A, S or D when pushed past halfway. |
| `arrows` | Holds the arrow keys when pushed past halfway. |
| `disabled` | Does nothing. |

- `deadzone`: how far the stick must move before anything happens, from 0 to 1. Raise it if the cursor drifts when you let go.
- `outerDeadzone`: the point that counts as fully pushed.
- `sensitivity`: multiplies cursor speed in `mouse` mode. Full speed is `max_speed` in [`config.json`](Global-Settings.md) times `global_sensitivity` times this.
- `reverseScroll`: set to `true` to scroll the other way in `scroll` mode. By default, pushing the stick up moves the content up, like natural scrolling on a trackpad. The macOS natural scrolling setting doesn't affect this, and changing it would also flip your trackpad and mouse. The profile editor has a **Reverse Scroll Direction** toggle for it.
- `responseCurve`: how stick position maps to speed. `linear`, `quadratic` and `cubic` give progressively finer control near the center; `sCurve` is gentle at both ends; `custom` uses your own points, for example `{ "type": "custom", "customPoints": [[0, 0], [0.5, 0.2], [1, 1]] }`. The profile editor draws the curve.

The cursor stays within your displays, including across multiple monitors, and starts from wherever the real cursor is, so the stick and a trackpad can be used together.

## Triggers

Triggers can be used two ways:

- **As buttons in bindings**, like any other element. Use [press thresholds](Bindings-and-Actions.md#press-thresholds) to choose how far to pull. This works inside [layers](Layers.md) too.
- **Under `triggers`**, with their own mode and threshold:

```json
"triggers": {
  "Right Trigger": {
    "mode": "digital",
    "threshold": 0.3,
    "action": { "type": "mouseClick", "button": "left" }
  }
}
```

| Mode | The action is pressed when the trigger is… |
|---|---|
| `digital` | Pulled to `threshold` (default 0.3) or further. |
| `analog` | Pulled at all. |
| `mouseScroll` | Pulled past 0.05. |
| `disabled` | Never. |

The action is released when the trigger falls back. A trigger configured under `triggers` takes precedence over a binding for the same element.
