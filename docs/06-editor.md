# 06 · Working with Zed, Godot and T3 Code

Open the **Drift II** project in T3 and **Drift II Editor** in the desktop launcher. The T3 project contains four actions for running the game, testing, exporting and opening Godot. The original scratch chat is separate. Open a thread in the registered project to use its MCP tools.

## Two connections do different jobs

Godot 4.8 uses Zed as its external script editor on this account. The Zed GDScript extension uses the local nc executable to connect to Godot's language server on 127.0.0.1 port 6005. Keep the editor open for completions. If Zed opens first, use its command palette to restart the language server after launching Godot. Rust uses rust-analyzer. The Blood code is built and checked through the CLI and the Make tasks.

Drift Link is a small MCP server for this project. T3 starts [editor_link.py](../tools/editor_link.py) over standard input and output in a dedicated Python environment. The [Godot plugin](../godot/addons/drift_link/link.gd) checks a local mailbox inside the ignored .godot folder five times per second. It skips headless runs, discards stale messages, and accepts four named operations in the open Patrol scene. It opens no network listener.

| Tool | Example request |
|---|---|
| inspect_scene | “Show me the live scene tree and explain which script draws the shield.” |
| select_node | “Select Field and explain how Godot exposes Star Count.” |
| play_game | “Launch Drift II in the editor so I can watch the opening.” |
| stop_game | “Stop the test flight.” |

Source changes go through ordinary project files. The bridge does not execute supplied scripts, change arbitrary properties or provide screen sharing. An agent can run the screenshot script to see reproducible game frames. Before changing a scene on disk, check for unsaved editor changes.

## Reproduce the connection

The Python environment and T3 registration live outside Git. From the project root on this machine, with Patrol open, run

```sh
~/.local/share/drift-link/venv/bin/python tools/check_link.py inspect_scene
```

On a new installation, create a venv with `uv venv ~/.local/share/drift-link/venv`, install `mcp==1.30.0` into that environment, then register its Python executable with the absolute path to tools/editor_link.py as the only argument of the project-scoped stdio server. The editor plugin is enabled by project.godot. To disconnect, disable Drift Link in Project Settings → Plugins and disable drift_godot in the T3 project's MCP settings.

## Check a change

Use `make test` after editing gameplay. The Godot smoke test synthesizes key presses and checks the opening formation, score, shield, movement, restart and auto-fire. It cannot check the appearance of a sprite. Run `godot --path godot --script res://tests/capture.gd` from a graphical session to refresh the two PNGs in docs. The capture and smoke scenes disable score persistence. Review the images before committing.

The native libraries are replaced atomically during a build. If changing Rust or Blood, close the editor and reopen it with `make editor` to load the new libraries. To ship a local Linux build, use `make export` and keep all four files from dist together.

## Further reading

- [Godot's introduction to 2D](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html)
- [Godot editor API](https://docs.godotengine.org/en/stable/classes/class_editorinterface.html)
- [Godot Rust book](https://godot-rust.github.io/book/)
- For the installed Blood compiler, run `blood guide ffi`.
