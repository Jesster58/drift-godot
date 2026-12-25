# Contributing

Start with the [walkthrough](WALKTHROUGH.md) and the [build instructions](README.md). For gameplay changes, include a short sequence of keys, the tick where the behavior changes and what you expected to see. A failing regression test makes the problem easier to review.

Keep each change focused. Preserve the deterministic step mode, keep rendering separate from simulation and explain any change to the opening shot at tick 14 or shield pickup at tick 54. Please keep generated binaries, caches and personal settings out of commits.

Run `cargo fmt --manifest-path rust/Cargo.toml --check` and `make test`. For visual changes, include a capture from a graphical session. For native changes, keep the Blood exports and Rust declarations consistent and regenerate the C header using `make native`.
