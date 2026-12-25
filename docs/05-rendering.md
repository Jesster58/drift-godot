# 05 · From data to pixels

Read [snapshot](../rust/src/lib.rs) next to [field.gd](../godot/scripts/field.gd). Think of the packed array as a message with a schema.

| Index | Meaning |
|---|---|
| 0, 1, 2 | Player lane, hull, score |
| 3, 4, 5 | Wave, tick within wave, shield flag |
| 6, 7, 8, 9 | Victory flag, packs spawned, cooldown, remaining protection ticks |
| 10 onward | Groups of four integers for active objects |

Each object is **kind, lane, row, strength**. Kinds 0–4 mean drone, bolt, salvage, burst and flagship. Kind 5 is a hostile missile. Its fourth field contains the locked landing lane, used to draw the warning marker. The opening snapshot has 14 integers, ten for the header and four for the squad leader. The buffer holds up to 230 integers. Rust fills a stack buffer and copies the used prefix to a Godot packed array once per update.

The center ship is drawn at x = 56 + 8 × 32 = 312 and y = 76 + 15 × 32 = 556. The same coordinates place bolts directly above it. The left field is 624 pixels wide. The [console](../godot/scripts/console.gd) begins at x = 624.

## Pixel art and motion

The ship is a small array of rows. Dots leave transparent pixels. Digits choose colors. `_sprite` creates reusable textures when Field enters the scene. The sprite texture stays the same while exhaust length, background stars and title hover vary with visual time.

The [horizon shader](../godot/shaders/horizon.gdshader) computes an image from coordinates. It quantizes the surface into two-pixel blocks, uses distance from a center for the planet, then applies bands, a ring and a mountain silhouette. It requires no downloaded textures.

Pause freezes the visual clock. The simulation still accepts individual steps. The view draws directly from the new snapshot on those steps. This keeps what you see aligned with the test assertions.

[Next · Editor and AI](06-editor.md)
