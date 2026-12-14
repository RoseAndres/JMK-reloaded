# Global settings

Settings that apply to every profile live in `~/.config/joymapkit/config.json`. The file is optional, every section and field in it is optional, and changes apply as soon as you save. Keys use `snake_case`.

```json
{
  "profiles": { "default_profile": "default" },
  "input": { "poll_rate_hz": 120 },
  "mouse": { "global_sensitivity": 1.0, "max_speed": 1500 },
  "game_mode": { "enabled": true }
}
```

| Setting | Default | Meaning |
|---|---|---|
| `profiles.default_profile` | `default` | The profile used at startup. If none has this name, a `"*"` profile is used. See [Profiles](Profiles.md#which-profile-is-used). |
| `input.poll_rate_hz` | `120` | How many times a second the sticks are read and the cursor or scroll is updated. |
| `mouse.max_speed` | `1500` | Cursor speed, in points per second, with a stick fully pushed and sensitivity 1. |
| `mouse.global_sensitivity` | `1.0` | Multiplies cursor speed in every profile. |
| `game_mode` | | See [Game mode](Game-Mode.md#settings). |

The file also accepts `general` settings (`log_level`, `launch_at_login`, notification toggles) and `input.chord_window_ms`, `input.background_monitoring`, `mouse.acceleration_enabled` and `mouse.natural_scrolling`, but the app doesn't act on them yet.

If you save a `config.json` that can't be read, the previous settings stay active and the menu shows a warning until the file is fixed.
