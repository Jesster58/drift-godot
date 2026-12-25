# Drift II · Salvage Patrol

A playable 2D shooter and a worked example of Godot, Rust and Blood sharing a single game. The original terminal version remains in the neighboring drift folder.

![Drift II title screen](docs/title.png)

## Play immediately

Open **Drift II** in the desktop launcher. For the editor, open **Drift II Editor** and press F5. The graphical title and HUD appear in the 2D viewport. Press Enter or click Launch. F toggles automatic fire. Keep the ship aligned with a drone long enough to send a shot up its lane.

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

Protect the line through five waves. A drone costs one hull point anywhere along the bottom. Every third slot in the drop pattern yields a gold cell. Catch it for 25 points, protection against one breach and double damage until that shield breaks. The last pack escorts a six-hit flagship. Let it pass and the flight ends immediately. Your best score persists in Godot's local user data.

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

Use T3's **Drift II** project for its editor tools and launch actions. Zed also has four [tasks](.zed/tasks.json). See [AI workflow](docs/06-editor.md) for the local MCP bridge.
