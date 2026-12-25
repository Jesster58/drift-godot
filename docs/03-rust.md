# 03 · Rust owns the flight

Start in [lib.rs](../rust/src/lib.rs). The GodotClass derive registers DriftFlight as a reference-counted Godot object. The two functions marked `#[func]` are callable from GDScript. The wrapper owns a [Flight](../rust/src/sim.rs). There is no shared global match.

`advance(&mut self, ...)` borrows the flight exclusively to apply a change. `snapshot(&self)` borrows it for reading. Rust checks that those borrows do not conflict. The snapshot returns its own packed values, so Godot never holds a pointer into the simulation's arrays.

## Follow tick 14

The board has 17 lanes numbered 0 through 16 and a floor at row 15. The center is lane 8. On tick 1 a shot starts on row 14. On tick 10 the first wave advances one row. On tick 13 the shot is on row 2. Tick 14 moves it to row 1, matching the drone at (8, 1).

`impacts` consumes the shot, decrements the target's hit points and gives ten points on destruction. It uses the same index in the drone, flash and cell arrays. This acts like a join on a shared key with an array lookup. Each index has a fixed lifetime within the wave.

Collisions run after bolts move and again when drones move. Otherwise two objects could exchange rows without ever sharing a checked position. Power cells move before breaches. A shield picked up just in time can prevent a loss.

## Why four bolts?

A bolt occupies up to 15 ticks. There are four ticks between shots. Shots on 1, 5, 9 and 13 can coexist. By tick 17 the first has expired. A four-element array therefore covers sustained fire without growing during play.

Wave five's third pack includes a six-hit flagship at index 12. A shield doubles your damage until it absorbs a breach. The flagship itself ends the flight if it reaches the bottom. The simulated pilot test uses ordinary steering and firing controls to complete the campaign.

[Next · Blood](04-blood.md)
