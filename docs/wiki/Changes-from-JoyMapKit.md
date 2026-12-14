# What's new in this fork

JMK-reloaded starts from [JoyMapKit](https://github.com/manaporkun/JoyMapKit) by [Orkun Manap](https://github.com/manaporkun) and keeps all of its features. Bug fixes are offered back upstream as pull requests. Everything else exists only in this fork for now.

## Bug fixes

| Fix | Details | Upstream |
|---|---|---|
| Modifiers no longer leak between events | A simulated key press could pick up modifiers left over from an earlier one, so a plain key arrived as a shortcut. Every key event now carries exactly the modifiers it asks for. | [Issue #3](https://github.com/manaporkun/JoyMapKit/issues/3), [PR #4](https://github.com/manaporkun/JoyMapKit/pull/4) |
| Clicks no longer carry modifiers | The same problem affected mouse events: after a shortcut using Control, a click could arrive as Control-click and open a context menu. Mouse events now carry no modifiers unless a held-modifier button is down. | Included in [PR #4](https://github.com/manaporkun/JoyMapKit/pull/4) |
| The cursor stays on screen | Stick movement could push the tracked cursor position past the edge of the screen, so it took as long to come back as it had spent off screen. The cursor now starts from its real position and stops at the edges of your displays, with multiple monitors supported. Moving the real mouse or trackpad no longer fights the stick. | [Issue #5](https://github.com/manaporkun/JoyMapKit/issues/5), [PR #6](https://github.com/manaporkun/JoyMapKit/pull/6) |

## New features

| Feature | What it does | Docs |
|---|---|---|
| Auto-reload | Profile and `config.json` changes apply within about half a second of saving. A file that can't be read keeps the previous mapping and shows a warning in the menu. | [Profiles](Profiles.md#auto-reload) |
| Reload button | Reloads profiles and settings from the menu. | [Profiles](Profiles.md#auto-reload) |
| Game mode | Pauses all mapping while a game is in front, so the controller works as a normal gamepad there. Detects Steam games automatically, plus apps in the App Store games category and folders or apps you list. | [Game mode](Game-Mode.md) |
| Layer tap actions | A layer's button can also do something when tapped, for example Backspace when tapped and a window-management layer when held. | [Layers](Layers.md#tap-actions) |
| Tap-repeat | Tap a layer button, then hold it, to repeat its tap action. | [Layers](Layers.md#tap-repeat) |
| Repeat delay | `whileHeld` bindings can wait before repeating, like keyboard auto-repeat, so a short press fires once. | [Bindings and actions](Bindings-and-Actions.md#hold-behaviors) |
| Press thresholds | Set how far a trigger must be pulled to count as pressed. | [Bindings and actions](Bindings-and-Actions.md#press-thresholds) |

Every feature is covered by unit tests, and the existing tests still pass.
