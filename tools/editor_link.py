"""Drift II's local Godot editor tools. Run as a stdio MCP server."""
import json
import time
import uuid
from pathlib import Path

from mcp.server.fastmcp import FastMCP

server = FastMCP("Drift II")
box = Path(__file__).resolve().parents[1] / "godot/.godot/drift_link"


def request(action: str, path: str = "") -> dict:
    if not box.is_dir():
        raise RuntimeError("Open Drift II in Godot with Drift Link enabled.")
    req = box / (uuid.uuid4().hex + ".req")
    out = req.with_suffix(".req.out")
    temp = req.with_suffix(".part")
    try:
        temp.write_text(json.dumps(dict(time=time.time(), action=action, path=path)))
        temp.replace(req)
        end = time.monotonic() + 5
        while time.monotonic() < end:
            if out.exists():
                result = json.loads(out.read_text())
                if "error" in result:
                    raise RuntimeError(result["error"])
                return result
            time.sleep(0.05)
        raise TimeoutError("Open Drift II's Patrol scene and check the Drift Link plugin.")
    finally:
        for file in (temp, req, out):
            file.unlink(missing_ok=True)


@server.tool()
def inspect_scene() -> dict:
    """Inspect the live Drift II Patrol scene, scripts and play status."""
    return request("inspect")


@server.tool()
def select_node(path: str) -> dict:
    """Select a Drift II node in Godot. Use '.', 'Field', 'Horizon' or 'Console'."""
    return request("select", path)


@server.tool()
def play_game() -> dict:
    """Start Drift II in the open Godot editor."""
    return request("play")


@server.tool()
def stop_game() -> dict:
    """Stop the running Drift II game in the Godot editor."""
    return request("stop")


if __name__ == "__main__":
    server.run(transport="stdio")
