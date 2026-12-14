# Profiles

A profile is a JSON file that says what each control on the controller does. Profiles live in `~/.config/joymapkit/profiles/`, one per file. Edit them in the app's profile editor or in any text editor. The easiest way to start a new one is to copy a file from [`Examples/profiles/`](../../Examples/profiles) and change it.

## Structure

```json
{
  "id": "3F2504E0-4F89-11D3-9A0C-0305E82C3301",
  "name": "my-profile",
  "version": 1,
  "metadata": { "author": "me", "description": "What this profile is for" },
  "appBundleIDs": ["com.apple.Safari"],
  "controllerTypes": ["dualSense"],
  "bindings": [
    {
      "input": { "type": "single", "element": "Button A" },
      "action": { "type": "keyPress", "keyCode": 36, "modifiers": [], "key": "Return" }
    }
  ],
  "layers": [],
  "sticks": {},
  "triggers": {},
  "pressThresholds": { "Left Trigger": 0.3 },
  "turboButton": "Button Home",
  "turboRateMs": 80
}
```

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | A UUID. Run `uuidgen` to make one. |
| `name` | yes | The name shown in the menu. |
| `version` | yes | Use `1`. |
| `appBundleIDs` | yes | Apps this profile is for, or `["*"]` for all apps. |
| `bindings` | yes | Button bindings. See [Bindings and actions](Bindings-and-Actions.md). |
| `layers` | yes | Extra binding sets. See [Layers](Layers.md). Use `[]` for none. |
| `sticks`, `triggers` | yes | See [Sticks and triggers](Sticks-and-Triggers.md). Use `{}` for none. |
| `controllerTypes` | no | Limit the profile to `xbox`, `dualSense`, `dualShock`, `nintendoPro` or `generic` controllers. |
| `metadata` | no | `author` and `description`. |
| `pressThresholds` | no | See [Press thresholds](Bindings-and-Actions.md#press-thresholds). |
| `turboButton`, `turboRateMs` | no | See [Turbo](Bindings-and-Actions.md#turbo). |

## Which profile is used

When you switch apps, JoyMapKit picks the first profile that matches, checking in this order:

1. A profile that lists the app's bundle ID and the connected controller's type.
2. A profile that lists the app's bundle ID and has no `controllerTypes`.
3. A profile with `"*"` in `appBundleIDs`.

At startup it uses the profile named by `default_profile` in [`config.json`](Global-Settings.md), or a `"*"` profile if there's no profile with that name.

To find an app's bundle ID, run `osascript -e 'id of app "App Name"'`.

Picking a profile from the menu turns off switching by app, so the profile you picked stays active. Press **Reload**, or turn mapping off and on, to go back to switching by app.

While a game is in front, no profile is active. See [Game mode](Game-Mode.md).

## Controller element names

Bindings name controls the way macOS's Game Controller framework does. Use the **Controller Test** window, or **Assign Button** in the Profile Editor, to see the name of any control.

| Element | Xbox | DualSense / DualShock | Nintendo Pro |
|---|---|---|---|
| `Button A` | A | Cross ✕ | B |
| `Button B` | B | Circle ○ | A |
| `Button X` | X | Square □ | Y |
| `Button Y` | Y | Triangle △ | X |
| `Left Shoulder`, `Right Shoulder` | LB, RB | L1, R1 | L, R |
| `Left Trigger`, `Right Trigger` | LT, RT | L2, R2 | ZL, ZR |
| `Left Thumbstick Button`, `Right Thumbstick Button` | LS, RS | L3, R3 | stick clicks |
| `Direction Pad Up`, `Down`, `Left`, `Right` | D-pad | D-pad | D-pad |
| `Button Menu` | Menu ≡ | Options ☰ | + |
| `Button Options` | View | Create / Share | − |
| `Button Home` | Xbox | PS | Home |
| `Touchpad Button` | | Touchpad click | |

The sticks are `Left Thumbstick` and `Right Thumbstick`. Nintendo layouts follow the button's position, not its printed letter.

## Auto-reload

JoyMapKit watches its settings folder. When you save a profile or `config.json`, or a script or file copy changes one, the change applies within about half a second. You don't need to restart the app.

- If a changed file can't be read, for example a JSON typo while you're midway through an edit, the previous mapping stays active and the menu names the file with the problem. Fix the file and it reloads.
- Saving a file without changing it doesn't reload.
- A profile you picked from the menu stays selected across reloads.
- The **Reload** button in the menu reloads everything on demand.
