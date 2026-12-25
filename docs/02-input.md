# 02 · Input and timing

Open [patrol.gd](../godot/scripts/patrol.gd). GDScript uses indentation to group statements. `var` binds a value and `:=` asks the compiler to infer its type. A leading underscore on a callback such as `_ready` identifies an engine callback in this example.

## Follow a press

1. `_bind` associates the action named blast with Space and the controller's A button. The bindings are built at runtime, so the scripts contain the authoritative list.
2. `_unhandled_input` ignores keyboard repeat events. A short press can begin and end before a physics update. The pending fields remember that press.
3. In live play, `_physics_process` adds elapsed seconds to the accumulator. Each 0.05 seconds, it consumes one tick. At 60 physics callbacks per second this is roughly one tick per three callbacks.
4. In pause mode, a movement or fire key directly advances the flight once. N advances without movement. F toggles continuous fire, including on manual ticks.
5. `advance` asks Rust to step, then `refresh` emits the new snapshot. The two receivers schedule their own redraws.

A long stall contributes at most three ticks. That lets the simulation recover from brief scheduling delays without making the player absorb a long series of unseen breaches. Losing application focus pauses the game.

The high score uses a Godot ConfigFile at `user://flight.cfg`. A normal flight saves when it pauses, finishes or exits. Test scenes set `persist = false` before entering the tree, keeping their scores separate.

[Next · Rust](03-rust.md)
