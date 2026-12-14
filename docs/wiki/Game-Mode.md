# Game mode

While a game is the frontmost app, JoyMapKit pauses all mapping: buttons, sticks and triggers. The controller then works as a normal gamepad in the game, without also sending keys and moving the cursor. Mapping resumes when you switch to another app, and the menu shows "Paused while *game* is in front" in the meantime.

## What counts as a game

No setup is needed for most games. An app counts as a game if any of these is true:

- **It's installed in a Steam library**: anywhere under a `steamapps/common/` folder, including libraries on other drives. Many Mac ports declare nothing else that identifies them, so this is how Steam games are caught.
- **It declares the App Store games category** in its `Info.plist`: `public.app-category.games` or a subcategory such as `public.app-category.action-games`.
- **You list it** in `config.json`, by bundle ID or by folder. See below.

Some games, Steam ports in particular, keep their executable outside the usual place inside the app, and macOS then reports no bundle for them. JoyMapKit finds the enclosing `.app` from the executable's path, so these are detected too.

## Overlays and helpers don't end the pause

While you play, background apps sometimes take focus for a moment: a window manager such as OmniWM, Steam's helper and overlay, menu bar apps. These have no Dock icon, and their activations are ignored, so the pause holds. Only switching to a regular app, one with a Dock icon, resumes mapping. The Steam client window itself is a regular app, so bringing it to the front resumes mapping until you return to the game.

## Settings

Add a `game_mode` section to `~/.config/joymapkit/config.json`. Every field is optional:

```json
{
  "game_mode": {
    "enabled": true,
    "detect_steam_games": true,
    "game_folders": ["/Users/Shared/Epic Games", "~/Games"],
    "extra_games": ["com.example.SomeGame"],
    "not_games": ["com.apple.Chess"]
  }
}
```

| Field | Default | Meaning |
|---|---|---|
| `enabled` | `true` | Set to `false` to turn game mode off. |
| `detect_steam_games` | `true` | Set to `false` to stop treating apps in Steam libraries as games. |
| `game_folders` | `[]` | Every app inside these folders is a game. Use this for other launchers. `~` is expanded. |
| `extra_games` | `[]` | Bundle IDs that are always games. |
| `not_games` | `[]` | Bundle IDs that are never games, even if they'd otherwise match. |

Changes apply as soon as you save. To find an app's bundle ID, run `osascript -e 'id of app "App Name"'`.

## Checking detection

If mapping doesn't pause in a game, run JoyMapKit from Terminal to see its decisions:

```bash
osascript -e 'quit app "JoyMapKit"'; /Applications/JoyMapKit.app/Contents/MacOS/JoyMapKit
```

Switch to the game and look for `Paused mapping: … is a game` or `Resumed mapping: … is in front`. If the game isn't recognized, add its bundle ID to `extra_games` or its folder to `game_folders`.
