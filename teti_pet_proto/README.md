# teti_pet_proto

`teti_pet_proto` is a first Usagi Engine experiment for a living desktop pet layer for Teti.

It is not a web dashboard. The runtime reads local JSON files from `data/`, drives a small state tree, and renders a box-shaped desktop companion with a screen face, mood, hunger, weather, speech bubbles, a clickable monitor log, and rate-limit recovery effects.

The pet is intentionally simple: rounded shell, inner screen, four short feet, pixel eyes, and a tiny status light. Most of the life comes from small timing changes, screen expression, weight shifts, and external status changes.

## Run

```sh
usagi dev teti_pet_proto
```

Use `usagi run teti_pet_proto` for a non-live-reload run.

## Hot reload loop

- Edit Lua files and save while `usagi dev` is running.
- Edit `data/status.json` to switch state, weather, time, hunger, or rate-limit data.
- Edit `data/history.json` and click the monitor in the scene to view the newest activity paper.
- Replace `sfx/bleep.wav` or `sfx/recover.wav` at any time.

## Quick state tests

Working:

```json
{ "state": "working", "rate_limit": { "active": false, "reset_in": 0 } }
```

Sleeping:

```json
{ "state": "sleeping", "time": { "phase": "night" } }
```

Rate limited:

```json
{
  "state": "rate_limited",
  "rate_limit": { "active": true, "reset_in": 18 },
  "hunger": 44
}
```

Recover by changing `rate_limit.active` to `false` and `state` back to `idle` or `working`.
