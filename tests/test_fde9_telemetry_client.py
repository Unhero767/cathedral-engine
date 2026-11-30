#!/usr/bin/env python3
"""
test_fde9_telemetry_client.py
Async WebSocket client to test live FDE9 paraconsistent telemetry on port 8765 (/ws/manifold)
and log all incoming events to an append-only JSONL audit file.
"""
import asyncio
import json
import sys
from pathlib import Path

try:
    import websockets
except ImportError:
    print("[ERROR] The 'websockets' package is required. Install it via: pip install websockets", file=sys.stderr)
    sys.exit(1)

LOG_FILE = Path("fde9_telemetry_audit.jsonl")

async def listen_telemetry():
    uri = "ws://127.0.0.1:8765/ws/manifold"
    print(f"[CONNECTING] Connecting to FDE9 telemetry stream at {uri}...")
    print(f"[LOGGING] Appending raw telemetry records to: {LOG_FILE.resolve()}")
    
    async with websockets.connect(uri) as websocket:
        print("[CONNECTED] Receiving live paraconsistent bilattice tension updates (Press Ctrl+C to exit):\n")
        try:
            async for message in websocket:
                data = json.loads(message)
                
                try:
                    with open(LOG_FILE, "a", encoding="utf-8") as f:
                        f.write(json.dumps(data) + "\n")
                except Exception as log_err:
                    print(f"[WARN] Failed to write to JSONL log: {log_err}", file=sys.stderr)

                print(
                    f"[{data.get('timestamp', 'N/A')}] "
                    f"Logic: {data.get('bilattice_logic', 'N/A')} | "
                    f"Truth Value: {data.get('truth_value', 'N/A')} | "
                    f"Tension: {data.get('epistemic_tension', 0.0):.3f} | "
                    f"dΦ/dt: {data.get('d_phi_dt', 0.0):.3f} | "
                    f"Active Scars: {data.get('active_harmonic_scars', 0)}"
                )
        except websockets.ConnectionClosed:
            print("[DISCONNECTED] Telemetry WebSocket connection closed.")

if __name__ == "__main__":
    try:
        asyncio.run(listen_telemetry())
    except KeyboardInterrupt:
        print("\n[EXIT] Client stopped by user. Audit log saved to fde9_telemetry_audit.jsonl.")
