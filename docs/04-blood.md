# 04 · How Blood places a drone

Open [patterns.blood](../blood/patterns.blood). The first export accepts three unsigned 32-bit integers. Its formation formula is

```blood
1 + slot * 3 + (wave + pack * 2) % 3
```

For the first wave, pack zero and slot two, that becomes 1 + 6 + 1 = **8**. Adjacent slots differ by three lanes. The remainder moves each pack as a group. The input guard runs first so out-of-range values return zero, a lane that formations never use.

The second export returns a bit mask. The low bit means armor and the next bit means salvage. For (1, 0, 2), the result is two. The center drone has a cell and no armor. This is the same idea as storing two Boolean columns in a compact numeric field.

## Follow the native boundary

1. [package.blood](../blood/package.blood) permits two exported C symbols. `@export` gives each a predictable name.
2. The Makefile builds a shared library and [C header](../rust/patterns.h). The header is generated. Change Blood and rebuild to update it.
3. [patterns.rs](../rust/src/patterns.rs) declares matching functions. Only this adapter needs unsafe calls. Its contract is scalar arguments and results, matching widths and a check of Blood's thread-local trap status after each call.
4. [build.rs](../rust/build.rs) links the shared library and uses the loader's $ORIGIN expansion so the release library can find its neighbor after export.
5. [drift.gdextension](../godot/bin/drift.gdextension) identifies Rust's entry point and includes the Blood library in the Linux export.

The integration presently exchanges integers only. Passing strings, object pointers or Rust-owned collections would require a separate ownership and lifetime design. Keep the current interface small.

[Next · Rendering](05-rendering.md)
