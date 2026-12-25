// Fixed-size pools keep update costs bounded. One lane spans 32 display pixels.
use crate::patterns::formation;
const GAP: u32 = 48;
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
// Each missile commits to a lane at launch. Its path cannot track a dodge.
#[derive(Default, Clone, Copy)]
pub struct Missile {
    pub x: i32,
    pub y: i32,
    pub target: i32,
    pub active: bool,
    start: i32,
    row: i32,
}
impl Missile {
    fn launch(d: Body, target: i32) -> Self {
        Self {
            x: d.x,
            y: d.y,
            target,
            active: true,
            start: d.x,
            row: d.y,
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
    pub missiles: [Missile; 6],
    pub grace: u32,
    homes: [i32; 15],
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
            missiles: Default::default(),
            grace: 0,
            homes: Default::default(),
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
        self.packs += 1;
        self.fly();
    }

    // Each member follows the same bend three ticks behind its leader,
    // then peels off toward its own home lane. Never recreate a killed slot.
    fn fly(&mut self) {
        for index in 0..self.packs * 5 {
            let (pack, slot) = (index / 5, index % 5);
            let right = (pack + self.wave).is_multiple_of(2);
            let arrival = GAP * pack + 3 * if right { slot } else { 4 - slot };
            let Some(age) = self.tick.checked_sub(arrival) else {
                continue;
            };
            let i = index as usize;
            let d = &mut self.drones[i];
            if age == 0 {
                let (home, armor, cell) = formation(self.wave, pack, slot);
                self.homes[i] = home;
                d.drop_cell = cell;
                d.hp = if self.wave == 5 && i == 12 {
                    6
                } else {
                    1 + i32::from(armor)
                };
            }
            if d.hp == 0 {
                continue;
            }
            let row = 1 + 2 * pack as i32;
            let home = self.homes[i];
            let t = age as i32;
            (d.x, d.y) = if age <= 12 {
                let bend = [0, 1, 2, 3, 3, 3, 2, 2, 1, 1, 2, 3, 4];
                (if right { 16 - t } else { t }, row - 1 + bend[age as usize])
            } else if age < 24 {
                let from = if right { 4 } else { 12 };
                (
                    (from * (24 - t) + home * (t - 12) + 6) / 12,
                    row + (24 - t) / 3,
                )
            } else {
                let sway = [0, 1, 0, -1][(self.tick / 16 % 4) as usize];
                (home + sway, row)
            };
        }
    }

    fn barrage(&mut self) {
        self.grace = self.grace.saturating_sub(1);
        if self.tick.is_multiple_of(2) {
            for b in self.missiles.iter_mut().filter(|b| b.active) {
                b.y += 1;
                let span = FLOOR - b.row;
                b.x = (b.start * (FLOOR - b.y) + b.target * (b.y - b.row) + span / 2) / span;
                if b.y == FLOOR {
                    b.active = false;
                    if b.x == self.x && self.grace == 0 {
                        if self.shield {
                            self.shield = false;
                        } else {
                            self.lives -= 1;
                        }
                        self.grace = 12;
                    }
                }
            }
        }
        // Rotate the shooter. Later waves add a straight shot from a wingman.
        let period = 36 - 4 * self.wave;
        if self.tick < 40 || !(self.tick - 40).is_multiple_of(period) || self.lives == 0 {
            return;
        }
        let volley = (self.tick - 40) / period;
        let mut count = 0;
        for offset in 0..15 {
            let d = self.drones[((volley * 7 + offset) % 15) as usize];
            if d.hp == 0 {
                continue;
            }
            let Some(b) = self.missiles.iter_mut().find(|b| !b.active) else {
                break;
            };
            *b = Missile::launch(d, if count == 0 { self.x } else { d.x });
            count += 1;
            if self.wave < 3 || count == 2 {
                break;
            }
        }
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
        // Resolve hits both before and after a formation moves.
        self.impacts();
        if self.packs < 3 && self.tick.is_multiple_of(GAP) {
            self.spawn()
        } else {
            self.fly()
        }
        self.impacts();
        self.barrage();
        if self.lives == 0 {
            return;
        }
        // Wait for the last trailing fighter, even if the leader died early.
        if self.packs == 3
            && self.tick >= GAP * 2 + 12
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
            self.missiles = Default::default();
            self.grace = 0;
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
        assert_eq!(f.lives, 0);
        let end = f.tick;
        f.step(1, true);
        assert_eq!(f.tick, end);
    }
    #[test]
    fn pilot_can_win() {
        let mut f = Flight::default();
        for _ in 0..4000 {
            let x = f.drones.iter().find(|b| b.hp > 0).map_or(f.x, |b| b.x);
            // Avoid an imminent impact using the same warning shown on screen.
            let unsafe_lane = |x: i32| {
                f.missiles
                    .iter()
                    .any(|b| b.active && b.y >= 13 && b.target == x)
            };
            let mut dir = (x - f.x).signum();
            if unsafe_lane(f.x + dir) {
                dir = if f.x > 0 && !unsafe_lane(f.x - 1) {
                    -1
                } else {
                    1
                };
            }
            f.step(dir, true);
        }
        assert!(
            f.won && f.score >= 750,
            "wave {} score {} tick {} lives {}",
            f.wave,
            f.score,
            f.tick,
            f.lives
        );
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
    fn squads_trail_then_hold_formation() {
        let mut f = Flight::default();
        assert_eq!(f.drones.iter().filter(|d| d.hp > 0).count(), 1);
        for _ in 0..39 {
            f.step(0, false);
        }
        assert!(f.drones[..5].iter().all(|d| d.hp == 1 && d.y == 1));
        assert_eq!(f.lives, 3);
    }
    #[test]
    fn aimed_rounds_can_be_dodged_and_shields_absorb_one_hit() {
        let mut f = Flight::default();
        for _ in 0..40 {
            f.step(0, false);
        }
        assert_eq!(f.missiles[0].target, 8);
        f.step(1, false);
        for _ in 0..27 {
            f.step(0, false);
        }
        assert_eq!(f.lives, 3);
        f.shield = true;
        for _ in 0..32 {
            f.step(0, false);
        }
        assert!(!f.shield && f.lives == 3);
    }
    #[test]
    fn shield_doubles_damage_on_the_real_final_pack() {
        let mut f = Flight {
            wave: 5,
            packs: 2,
            tick: 2 * GAP + 6,
            shield: true,
            ..Default::default()
        };
        f.spawn();
        assert_eq!(f.drones[12].hp, 6);
        f.shots[0] = Body::new(f.drones[12].x, f.drones[12].y + 1, 1);
        f.step(0, false);
        assert_eq!(f.drones[12].hp, 4);
    }
}
