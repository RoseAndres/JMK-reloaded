# Troubleshooting

## Buttons do nothing

- **Accessibility permission.** After every rebuild or update, remove JoyMapKit from **System Settings → Privacy & Security → Accessibility** and add `/Applications/JoyMapKit.app` again. See [Installation](Installation.md#permissions).
- **Mapping is paused for a game.** The menu says "Paused while *game* is in front". See [Game mode](Game-Mode.md).
- **Mapping is turned off**, or no controller is connected. Check the menu.
- **A profile can't be read.** The menu names the file. Fix the JSON and it reloads.

## A key arrives with the wrong modifiers

Upstream JoyMapKit could leak modifiers between simulated events, for example turning a click into a Control-click. This fork fixes that. If you still see it, check for a [held modifier button](Bindings-and-Actions.md#held-modifier-buttons) that's stuck on in `toggle` mode.

## The wrong profile is active

If you picked a profile from the menu, switching by app is off until you press **Reload**. See [Which profile is used](Profiles.md#which-profile-is-used).

## A button's name

Open **Controller Test** from the menu and press it.

## Seeing what JoyMapKit is doing

Run it from Terminal to see its log:

```bash
osascript -e 'quit app "JoyMapKit"'; /Applications/JoyMapKit.app/Contents/MacOS/JoyMapKit
```

The menu bar app's own messages, such as auto-reloads, are in the system log:

```bash
/usr/bin/log stream --predicate 'subsystem == "com.joymapkit.app"'
```

In zsh, type `/usr/bin/log` in full: plain `log` is a shell built-in.
