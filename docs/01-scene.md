# 01 · Inspect the scene

Open [patrol.tscn](../godot/scenes/patrol.tscn) in Godot. Pick **2D** above the viewport. The Scene dock shows this tree.

```text
Patrol       Node2D       input, game mode, clock
├─ Horizon   ColorRect    the planet shader
├─ Field     Node2D       ships, stars and projectiles
└─ Console   Node2D       instrument panel
```

A node is one object with a job. A scene saves a tree of nodes and links to its resources. Here, the scene file references three scripts and one shader. The shader material belongs to Horizon. Godot draws the siblings in order at their common depth, so the field sits on top of the planet.

Select Field. The Inspector exposes **Star Count** because [field.gd](../godot/scripts/field.gd) declares an exported integer with a range of 0 to 300. Its setter requests a redraw. The default is 112. The script has an `@tool` annotation, which allows this preview to run in the editor. The preview does not start a real flight.

Press F5 to run the main scene. Godot creates children before calling the parent's `_ready`. That lets Patrol connect to Field and Console and immediately send the opening snapshot. Press F8 to stop the game.

A conventional introductory shooter often creates a separate node for every projectile. Here the objects live in bounded Rust arrays and the two drawing nodes share one snapshot. This is compact and makes replay tests straightforward. The tradeoff is that you inspect bolts in the snapshot, rather than selecting individual bolt nodes in the scene tree.

[Next · Input and timing](02-input.md)
