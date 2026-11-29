# Surf Game

A multiplayer surf contest game: real heats, real judging, and waves you have to time.
Built with [Godot 4.7](https://godotengine.org).

The first milestone is the **sandbox surfer**: one surfer, one wave, and the timing that makes surfing feel like surfing.

## Run it

1. Open Godot 4.7 and choose **Import**, then pick this folder's `project.godot`.
2. Press **F5** (Run Project).

## Run the tests

```
godot --headless --import
godot --headless --script res://tests/run_tests.gd
```

The first line is only needed once after a fresh clone, so Godot learns the class names. Every test file in `tests/` named `test_*.gd` runs; the command exits with code 1 if any test fails.

## Layout

| Folder | What lives there |
| --- | --- |
| `src/core/` | The shared vocabulary every system speaks: wave specs, surfer intents, timing zones |
| `src/wave/` | The deterministic wave model and the set generator |
| `scenes/` | Godot scenes |
| `tests/` | Unit tests and the tiny test runner |
