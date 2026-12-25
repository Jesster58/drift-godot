// Only this module crosses the C boundary. No pointers or strings change hands.
unsafe extern "C" {
    fn drift_lane(wave: u32, pack: u32, slot: u32) -> u32;
    fn drift_traits(wave: u32, pack: u32, slot: u32) -> u32;
    fn blood_last_trap_code() -> i32;
}

pub fn formation(wave: u32, pack: u32, slot: u32) -> (i32, bool, bool) {
    // SAFETY: signatures follow patterns.h. Both exports use bounded scalar
    // arithmetic and never allocate. Check the thread-local trap after each.
    unsafe {
        let lane = drift_lane(wave, pack, slot);
        assert_eq!(blood_last_trap_code(), 0);
        assert!((1..=15).contains(&lane));
        let flags = drift_traits(wave, pack, slot);
        assert_eq!(blood_last_trap_code(), 0);
        (lane as i32, flags & 1 != 0, flags & 2 != 0)
    }
}
