.PHONY: native run editor test export import
native:
	cd blood && blood build patterns --release --emit cdylib --emit-header ../rust/patterns.h -o ../godot/bin/libpatterns.next.so
	mv godot/bin/libpatterns.next.so godot/bin/libpatterns.so
	cargo build --release --locked --manifest-path rust/Cargo.toml
	install -m755 rust/target/release/libdrift_core.so godot/bin/libdrift_core.next.so
	mv godot/bin/libdrift_core.next.so godot/bin/libdrift_core.so
import: native
	# Load the extension before Godot's first file scan, including on clean clones.
	mkdir -p godot/.godot
	test -s godot/.godot/extension_list.cfg || echo 'res://bin/drift.gdextension' > godot/.godot/extension_list.cfg
	godot --headless --path godot --import
run: import
	godot --path godot
editor: import
	godot --editor --path godot res://scenes/patrol.tscn
test: import
	cd blood && blood test && blood check && blood lint
	cargo test --locked --manifest-path rust/Cargo.toml
	cargo clippy --locked --manifest-path rust/Cargo.toml --all-targets -- -D warnings
	timeout 15 godot --headless --path godot --script res://tests/smoke.gd
export: test
	mkdir -p dist
	godot --headless --path godot --export-release Linux ../dist/Drift-II
