# Surf Game: notes for Claude

John's multiplayer surf contest game, built in Godot 4.7 with typed GDScript.

## Plans
- Architecture plan: https://claude.ai/artifact/NifdEjFGJZQLCatDChFwE8
- Sandbox surfer build plan: https://claude.ai/artifact/1mcxFuhn5XTT7WykQY6qE9
- Maneuver catalog (John's review): https://claude.ai/artifact/6b6SEZEBgWY8rDaMqUvNgU

## Rules of the code
- **Determinism first.** Anything a heat depends on (waves, sets, scoring) is a pure
  function of a seed and the heat clock. No `randf()` from the global generator, no
  frame-rate-dependent math in the model. Every PC must compute the same wave.
- **Model apart from view.** `src/core` and `src/wave` are plain `RefCounted` or
  `Resource` classes with no nodes, so they test headless. Scenes only read them.
- **Controls are intents.** Input maps to a `SurferIntent` (turn_left, turn_right,
  drive, back, compress, tuck; releasing compress is the extension). Maneuvers are recognized from combinations plus location and
  timing; never bind a maneuver to a key. All keys are remappable.
- **Typed GDScript**, `##` doc comments on every class and public function, names in
  plain surfing words (pocket, peel, shoulder), units in names or docs (`_m`, `_s`, `_deg`).
- Not in the sandbox: announcers, networking, judges, AI surfers (there are never AI surfers).

## Tests
```
godot --headless --import
godot --headless --script res://tests/run_tests.gd
```
Add a `tests/test_<thing>.gd` that `extends TestCase` with `test_*` methods.
