// Fixed-size pools keep update costs bounded. One lane spans 32 display pixels.
use crate::patterns::formation;
pub const FLOOR: i32 = 15;
#[derive(Default, Clone, Copy)]
pub struct Body {
    pub x: i32,
    pub y: i32,
    pub hp: i32,
    drop_cell: bool,
}
impl Body {
    fn new(x: i32, y: i32, hp: i32) -> Self {
        Self {
            x,
            y,
            hp,
            drop_cell: false,
        }
    }
}
pub struct Flight {
    pub x: i32,
    pub lives: i32,
    pub wave: u32,
    pub tick: u32,
    pub score: i32,
    pub shield: bool,
    pub won: bool,
    pub packs: u32,
    pub cooldown: u32,
    pub drones: [Body; 15],
    pub shots: [Body; 4],
    pub cells: [Body; 15],
    pub bursts: [Body; 15],
}
impl Default for Flight {
    fn default() -> Self {
        let mut f = Self {
            x: 8,
            lives: 3,
            wave: 1,
            score: 0,
            shield: false,
            won: false,
            packs: 0,
            tick: 0,
            cooldown: 0,
            drones: Default::default(),
            shots: Default::default(),
            cells: Default::default(),
            bursts: Default::default(),
        };
        f.spawn();
        f
    }
}
impl Flight {
    fn spawn(&mut self) {
        for i in 0..5 {
            let (x, armored, drop_cell) = formation(self.wave, self.packs, i);
            self.drones[(self.packs * 5 + i) as usize] = Body {
                x,
                y: 0,
                // The last pack escorts a six-hit flagship.
                hp: if self.wave == 5 && self.packs == 2 && i == 2 {
                    6
                } else {
                    1 + i32::from(armored)
                },
                drop_cell,
            };
        }
        self.packs += 1;
    }
    fn impacts(&mut self) {
        for shot in self.shots.iter_mut().filter(|s| s.hp > 0) {
            for (i, d) in self.drones.iter_mut().enumerate() {
                if d.hp == 0 || shot.x != d.x || shot.y != d.y {
                    continue;
                }
                shot.hp = 0;
                // A charged shield doubles as a cannon upgrade.
                d.hp = (d.hp - if self.shield { 2 } else { 1 }).max(0);
                if d.hp == 0 {
                    self.score += 10;
                    self.bursts[i] = Body::new(d.x, d.y, 5);
                    if d.drop_cell {
                        self.cells[i] = Body::new(d.x, d.y, 1);
                    }
                }
                break;
            }
        }
    }
    pub fn step(&mut self, dir: i32, fire: bool) {
        if self.lives == 0 || self.won {
            return;
        }
        self.tick += 1;
        self.x = (self.x + dir.signum()).clamp(0, 16);
        self.cooldown = self.cooldown.saturating_sub(1);
        for b in &mut self.bursts {
            b.hp = (b.hp - 1).max(0);
        }
        for cell in self.cells.iter_mut().filter(|c| c.hp > 0) {
            if self.tick.is_multiple_of(3) {
                cell.y += 1;
            }
            if cell.y == FLOOR {
                if cell.x == self.x {
                    self.score += 25;
                    self.shield = true;
                }
                cell.hp = 0;
            }
        }
        for b in self.shots.iter_mut().filter(|b| b.hp > 0) {
            b.y -= 1;
            if b.y < 0 {
                b.hp = 0;
            }
        }
        if fire
            && self.cooldown == 0
            && let Some(b) = self.shots.iter_mut().find(|b| b.hp == 0)
        {
            *b = Body::new(self.x, FLOOR - 1, 1);
            self.cooldown = 4;
        }
        // Check on both sides of a descent so objects cannot exchange places.
        self.impacts();
        let period = 11 - self.wave;
        if self.tick.is_multiple_of(period) {
            for (index, d) in self.drones.iter_mut().enumerate().filter(|(_, d)| d.hp > 0) {
                d.y += 1;
                if d.y == FLOOR {
                    if self.wave == 5 && index == 12 {
                        self.lives = 0;
                        return;
                    }
                    d.hp = 0;
                    if self.shield {
                        self.shield = false
                    } else {
                        self.lives -= 1;
                    }
                    if self.lives == 0 {
                        return;
                    }
                }
            }
            if self.packs < 3 && self.tick.is_multiple_of(period * 6) {
                self.spawn();
            }
            self.impacts();
        }
        if self.packs == 3
            && self
                .drones
                .iter()
                .chain(&self.cells)
                .chain(&self.bursts)
                .all(|b| b.hp == 0)
        {
            if self.wave == 5 {
                self.won = true;
                return;
            }
            self.wave += 1;
            self.tick = 0;
            self.packs = 0;
            self.cooldown = 0;
            self.shots = Default::default();
            self.spawn();
        }
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn all_blood_packs_have_five_distinct_lanes() {
        for wave in 1..=5 {
            for pack in 0..3 {
                let lanes = (0..5)
                    .map(|i| formation(wave, pack, i).0)
                    .collect::<std::collections::HashSet<_>>();
                assert_eq!(lanes.len(), 5);
            }
        }
    }
    #[test]
    fn idle_loss_stays_terminal() {
        let mut f = Flight::default();
        for _ in 0..200 {
            f.step(0, false);
        }
        assert_eq!((f.lives, f.tick), (0, 150));
    }
    #[test]
    fn pilot_can_win() {
        let mut f = Flight::default();
        for _ in 0..1600 {
            let x = f.drones.iter().find(|b| b.hp > 0).map_or(f.x, |b| b.x);
            f.step(x - f.x, x == f.x);
        }
        assert!(f.won && f.score >= 750);
    }
    #[test]
    fn walls_and_shot_cadence() {
        let mut f = Flight::default();
        for _ in 0..17 {
            f.step(-1, true);
        }
        assert_eq!(f.x, 0);
        assert_eq!(f.shots[0].y, 14);
        for _ in 0..20 {
            f.step(1, false);
        }
        assert_eq!(f.x, 16);
    }
}

#[cfg(test)]
mod boss_tests {
    use super::*;
    #[test]
    fn flagship_ignores_shields_on_breach() {
        let mut f = Flight {
            wave: 5,
            tick: 5,
            shield: true,
            ..Default::default()
        };
        f.drones[12] = Body::new(7, 14, 6);
        f.step(0, false);
        assert_eq!(f.lives, 0);
    }

    #[test]
    fn shield_doubles_damage_on_the_real_final_pack() {
        let mut f = Flight {
            wave: 5,
            packs: 2,
            shield: true,
            ..Default::default()
        };
        f.spawn();
        assert_eq!(f.drones[12].hp, 6);
        f.shots[0] = Body::new(f.drones[12].x, 1, 1);
        f.step(0, false);
        assert_eq!(f.drones[12].hp, 4);
    }
}
