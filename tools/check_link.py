"""Exercise the same stdio protocol used by T3. Requires the open editor."""
import asyncio
import sys
from pathlib import Path
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def main():
    process = StdioServerParameters(command=sys.executable, args=[str(Path(__file__).with_name("editor_link.py"))])
    async with stdio_client(process) as (rx, tx), ClientSession(rx, tx) as client:
        await client.initialize()
        print([tool.name for tool in (await client.list_tools()).tools])
        for action in sys.argv[1:] or ["inspect_scene"]:
            response = await client.call_tool(action, {"path": "Field"} if action == "select_node" else {})
            print(response.content[0].text)
            if response.isError:
                sys.exit(1)
            if action in ["play_game", "stop_game"]:
                await asyncio.sleep(1.5)


asyncio.run(main())
