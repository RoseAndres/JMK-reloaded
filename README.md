# JMK-reloaded

A macOS menu bar app that maps a gamepad to the keyboard, mouse and macros. Connect an MFi, Xbox, DualSense, DualShock or Nintendo Pro controller and use it to drive your whole desktop.

JMK-reloaded is a fork of **[JoyMapKit](https://github.com/manaporkun/JoyMapKit) by [Orkun Manap](https://github.com/manaporkun)**, who created the app and nearly everything in it. This fork fixes bugs, which are also offered back upstream, and adds features for daily desktop use. The app is still called JoyMapKit and reads the same settings folder, so existing profiles keep working.

Requires macOS 13 or later.

📖 **Full documentation is in the [wiki](https://github.com/RoseAndres/JMK-reloaded/wiki).** Its source is in this repository under [`docs/wiki/`](docs/wiki/Home.md).

## What's new in this fork

- **Modifier and click fixes.** Simulated keys and clicks no longer pick up leftover modifiers, so a click can't turn into a Control-click.
- **The cursor stays on screen**, across multiple monitors, and works alongside a real mouse or trackpad.
- **Auto-reload.** Profile and settings changes apply as soon as you save. A broken file keeps the last working mapping and shows a warning. There's also a **Reload** button.
- **Game mode.** Mapping pauses while a game is in front, so the controller acts as a normal gamepad there. Steam games are detected automatically.
- **Layer tap actions and tap-repeat.** A layer button can do one thing when tapped and another when held, and can repeat its tap action.
- **Repeat delay.** Held buttons can wait before repeating, like keyboard auto-repeat.
- **Press thresholds.** Choose how far a trigger must be pulled to count as pressed.

Details, and the upstream pull requests for the fixes, are in [What's new in this fork](docs/wiki/Changes-from-JoyMapKit.md).

## Features

- Map buttons to keyboard shortcuts, mouse clicks, scrolling, macros, shell commands and profile switches.
- Hold buttons as Command, Shift, Option, Control or Fn, and combine them with other buttons.
- Analog sticks as mouse, scroll, WASD or arrow keys, with deadzones and response curves.
- Chords, layers, turbo, and hold behaviors (on press, on release, while held, toggle).
- Per-app profiles that switch automatically with the frontmost app, optionally per controller type.
- A profile editor with press-to-assign, a response curve visualizer, and a controller test window.

## Install

There are no prebuilt downloads of this fork yet. Build it from source with Xcode, or its command line tools with Swift 5.9 or later:

```bash
git clone https://github.com/RoseAndres/JMK-reloaded.git
cd JMK-reloaded
make install-app
```

Then open JoyMapKit from Applications and allow it in **System Settings → Privacy & Security → Accessibility**.

> **After every rebuild**, remove JoyMapKit from the Accessibility list and add `/Applications/JoyMapKit.app` again. macOS ties the permission to the build's signature.

See [Installation](docs/wiki/Installation.md) for details.

## Quick start

1. Open JoyMapKit. It runs in the menu bar (gamepad icon).
2. Connect a controller.
3. The starter profile maps A to Return and B to Escape, one stick to the mouse and the other to scrolling, and the triggers to clicks.

Profiles are JSON files in `~/.config/joymapkit/profiles/`. Edit them in the app's profile editor or in a text editor; changes apply when you save. A binding looks like this:

```json
{
  "input": { "type": "single", "element": "Button A" },
  "action": { "type": "keyPress", "keyCode": 36, "modifiers": [], "key": "Return" }
}
```

Start from the [default profile example](docs/wiki/Example-Default-Profile.md).

## Documentation

- [Installation](docs/wiki/Installation.md)
- [Profiles](docs/wiki/Profiles.md): structure, per-app switching, button names, auto-reload
- [Bindings and actions](docs/wiki/Bindings-and-Actions.md): actions, key codes, hold behaviors, held modifiers, press thresholds, turbo
- [Layers](docs/wiki/Layers.md): hold layers, tap actions, tap-repeat
- [Sticks and triggers](docs/wiki/Sticks-and-Triggers.md)
- [Game mode](docs/wiki/Game-Mode.md)
- [Global settings](docs/wiki/Global-Settings.md)
- [Use cases](docs/wiki/Use-Cases.md)
- [Troubleshooting](docs/wiki/Troubleshooting.md)

## Credits

JoyMapKit was created by [Orkun Manap](https://github.com/manaporkun). The original project is at [manaporkun/JoyMapKit](https://github.com/manaporkun/JoyMapKit); the controller handling, mapping engine, profiles, menu bar app and profile editor are their work. Please support the original project too.

The bug fixes in this fork are submitted upstream: see [What's new in this fork](docs/wiki/Changes-from-JoyMapKit.md#bug-fixes).

## License

MIT, as in the original project. See [LICENSE](LICENSE).
