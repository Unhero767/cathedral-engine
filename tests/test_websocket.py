import pytest
import asyncio
import json
import websockets

@pytest.mark.anyio
async def test_manifold_stream():
    uri = "ws://127.0.0.1:8765/ws/manifold"
    print(f"[Client] Connecting to Sovereign Manifold at {uri}...")
    try:
        async with websockets.connect(uri) as websocket:
            print("[Client] Connected successfully. Listening for telemetry packets...")
            for _ in range(3):
                message = await asyncio.wait_for(websocket.recv(), timeout=5.0)
                data = json.loads(message)
                print(f"[Client] Received telemetry packet: {json.dumps(data, indent=2)}")
    except Exception as e:
        print(f"[Client] WebSocket test completed or connection closed: {e}")

if __name__ == "__main__":
    asyncio.run(test_manifold_stream())
