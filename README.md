# Drift II · Salvage Patrol

[![CI](https://github.com/Jesster58/drift-godot/actions/workflows/ci.yml/badge.svg)](https://github.com/Jesster58/drift-godot/actions/workflows/ci.yml)

A playable 2D shooter and a worked example of Godot, Rust and Blood sharing a single game. Play the original [terminal version of Drift](https://github.com/Jesster58/drift).

![Drift II title screen](docs/title.png)

**[Download the Linux x86-64 release](https://github.com/Jesster58/drift-godot/releases/latest)** · [Contributing](CONTRIBUTING.md)

## Play immediately

With the [build tools](#build-from-the-project-root) installed, run

```sh
git clone https://github.com/Jesster58/drift-godot.git
cd drift-godot
make test
make run
```

To explore the scene, run `make editor` and press F5. The graphical title and HUD appear in the 2D viewport. Press Enter or click Launch. F toggles automatic fire. Keep the ship aligned with a drone long enough to send a shot up its lane.

| Action | Keyboard | Controller |
|---|---|---|
| Launch / resume | Enter | Start |
| Move | A and D or arrows | D-pad |
| Fire | Space | A |
| Toggle automatic fire | F | X |
| Pause / resume | P or Esc | Y |
| Start paused / single step | N | Right shoulder |
| Restart while paused or after a flight | R | Back |
| Quit | Q | Window close |

Clear five waves of incoming squads. Dodge the coral shots by steering off the marked lanes. Every third slot in the drop pattern yields a gold cell. Catch it for 25 points, protection against one hit and double damage until that shield breaks. The last pack escorts a six-hit flagship. Later waves add crossfire. Your best score persists in Godot's local user data.

## Start with the walkthrough

[Watch the first projectile travel through all three languages](WALKTHROUGH.md). No code changes needed. Individual lessons link back to their actual implementations.

## Build from the project root

This project targets Linux x86-64. The tested setup uses Godot 4.8 standard, its matching Linux release template, Blood 0.0.21, Rust 1.99.1 with Clippy and rustfmt, a native linker and Make. The Rust dependency targets the Godot 4.6 extension API. Use Godot 4.8 for the project itself.

| Command | Result |
|---|---|
| `./dist/Drift-II` | Play the local release. Keep its PCK and both shared libraries beside it. |
| `make test` | Rebuild Blood and Rust, import, check both languages and run Godot’s headless integration test |
| `make run` | Rebuild and run the project |
| `make editor` | Rebuild and open Patrol in the editor |
| `make export` | Run all checks and create a Linux build under dist |

On a fresh checkout, run `make test` first. It creates the missing native libraries and preloads the extension before the first editor scan. Restart the open editor after a native rebuild. The in-memory extension stays loaded until that process exits. GDScript edits can normally be reloaded directly.

Optionally register this folder as a T3 project for editor tools and launch actions. Zed also has four [tasks](.zed/tasks.json). See [AI workflow](docs/06-editor.md) for the local MCP bridge.

## License

The original code and game assets are available under the [MIT License](LICENSE). Third-party components retain their own licenses. See the notices folder in each Linux download.
