# Installation

JMK-reloaded needs macOS 13 or later. There are no prebuilt downloads yet, so build it from source. The release downloads on the upstream JoyMapKit page don't include this fork's changes.

## Build and install

You need Xcode, or its command line tools with Swift 5.9 or later.

```bash
git clone https://github.com/RoseAndres/JMK-reloaded.git
cd JMK-reloaded
make install-app
```

`make install-app` builds `JoyMapKit.app`, signs it for local use, and copies it to `/Applications`. Use `make app` to build the bundle without installing it. Quit JoyMapKit before installing over a running copy.

If the build fails because the active developer directory is the command line tools, point it at Xcode for the one command:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer make install-app
```

Run the tests with `make test`.

## Permissions

JoyMapKit sends key presses and mouse events, so it needs Accessibility access:

1. Open JoyMapKit. It runs in the menu bar (gamepad icon).
2. When prompted, allow it in **System Settings → Privacy & Security → Accessibility**.

Each build is signed ad hoc, and macOS ties the permission to the signature. **After every rebuild, remove JoyMapKit from the Accessibility list and add `/Applications/JoyMapKit.app` again.** Turning the existing entry off and on isn't enough. If buttons stop doing anything after an update, this is almost always why.

Keep only one copy of the app installed. With an upstream release and this build both on disk, it's easy to grant permission to the wrong one.

## First run

1. Connect a controller over USB or Bluetooth. MFi, Xbox, DualSense, DualShock and Nintendo Pro controllers are supported.
2. JoyMapKit creates `~/.config/joymapkit/profiles/default.json` if no profile exists. It maps A to Return and B to Escape, with the sticks as mouse and scroll and the triggers as clicks.
3. Use the menu bar menu to switch profiles, open the profile editor, or test the controller.

Next: [Profiles](Profiles.md).
