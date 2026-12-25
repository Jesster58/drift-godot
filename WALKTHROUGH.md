# Watch one shot cross three languages

Open Drift II and press **N** at the title. The game is paused at tick zero. Press **Space** once. You should see a mint bolt one square above your ship. Tap **N** thirteen more times. The middle drone bursts, the score becomes 10 and the counter reads 14. Stay in that lane until tick 54. Your ship gains a shield and the score reaches 35. At any point P switches between real time and single steps.

![A live frame with four bolts, the shield, and the second pack](docs/flight.png)

The image shows tick 66 with automatic shots. The opening experiment uses just one shot. The tests reproduce the same hit and pickup without a window.

## Read these lessons in order

1. [Find your way around the scene](docs/01-scene.md). See the relationship between a node, a script, a material and a scene.
2. [Trace Space through GDScript](docs/02-input.md). See how a keyboard event becomes one frame of controls.
3. [Read the Rust simulation](docs/03-rust.md). Follow the projectile through the collision checks.
4. [Find the Blood rule behind the gold cell](docs/04-blood.md). Follow the compiled function through the native interface.
5. [Turn a snapshot into pixels](docs/05-rendering.md). Decode the packed array and inspect the sprite and shader pipeline.
6. [Use AI, Zed and Godot together](docs/06-editor.md). Inspect the live editor, verify a change, and understand the build.

## One frame, end to end

```text
InputEventKey (Space)
  Patrol._unhandled_input → advance(0, true)
    DriftFlight.advance → Flight.step
      bolt pool → impacts → score, burst, cell
    DriftFlight.snapshot → PackedInt32Array
  frame_changed.emit
    Field.accept   → draw ships, bolts, sparks, cells
    Console.accept → draw score, hull, shield and best
```

Blood runs at pack creation. It has already chosen the center drone’s lane and salvage flag before you fire. That timing is important. Crossing the native boundary once for each pattern decision keeps the per-frame rendering path independent of formation generation.

## Three ways to follow the implementation

For a visual tour, use the editor's 2D view and compare the title preview to F5. For a code tour, start in [patrol.gd](godot/scripts/patrol.gd) and use the function names above. For a test-first tour, open [smoke.gd](godot/tests/smoke.gd) and compare the assertions to the numbers on screen.

The Git history records the formation interface, Rust simulation, Godot layer and editor tools. These are implementation checkpoints. Use the current commit for a complete runnable game.
