use godot::prelude::*;
mod patterns;
mod sim;
struct DriftExtension;
// SAFETY: the library has a single Godot entry point and no global game state.
#[gdextension]
unsafe impl ExtensionLibrary for DriftExtension {}
#[derive(GodotClass)]
#[class(init,base=RefCounted)]
struct DriftFlight {
    flight: sim::Flight,
}
#[godot_api]
impl DriftFlight {
    #[func]
    fn advance(&mut self, dir: i32, fire: bool) {
        self.flight.step(dir, fire);
    }
    // One packed snapshot per tick avoids per-object Godot calls. The first
    // ten integers are the HUD, followed by (kind, lane, row, strength).
    #[func]
    fn snapshot(&self) -> PackedInt32Array {
        let f = &self.flight;
        let mut data = [0i32; 10 + (49 + 6) * 4];
        data[..10].copy_from_slice(&[
            f.x,
            f.lives,
            f.score,
            f.wave as i32,
            f.tick as i32,
            f.shield.into(),
            f.won.into(),
            f.packs as i32,
            f.cooldown as i32,
            f.grace as i32,
        ]);
        let mut end = 10;
        for (kind, pool) in [
            (0, &f.drones[..]),
            (1, &f.shots[..]),
            (2, &f.cells[..]),
            (3, &f.bursts[..]),
        ] {
            for (index, b) in pool.iter().enumerate().filter(|(_, b)| b.hp > 0) {
                let kind = if kind == 0 && f.wave == 5 && index == 12 {
                    4
                } else {
                    kind
                };
                data[end..end + 4].copy_from_slice(&[kind, b.x, b.y, b.hp]);
                end += 4;
            }
        }
        for b in f.missiles.iter().filter(|b| b.active) {
            data[end..end + 4].copy_from_slice(&[5, b.x, b.y, b.target]);
            end += 4;
        }
        PackedInt32Array::from(&data[..end])
    }
}
