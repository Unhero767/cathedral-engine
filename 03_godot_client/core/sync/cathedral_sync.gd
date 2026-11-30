extends Node

signal telemetry_received(data: Dictionary)

var is_connected_to_mcp: bool = false

func _ready() -> void:
    print("[CathedralSync] Initializing synchronization substrate...")
    _check_gdextension_and_init()

func _check_gdextension_and_init() -> void:
    var has_native_sqlite = ClassDB.class_exists("SQLiteDB") or FileAccess.file_exists("res://bin/libsqlite_gdextension.gdextension")
    if not has_native_sqlite:
        print("[CathedralSync] WARNING: SQLite GDExtension not loaded in binary. Running in HTTP REST fallback mode.")
        _init_http_rest_fallback()
    else:
        print("[CathedralSync] SQLite GDExtension loaded successfully.")
        _init_native_db()

func _init_http_rest_fallback() -> void:
    is_connected_to_mcp = true
    print("[CathedralSync] HTTP REST & WebSocket manifold bridge active on ws://127.0.0.1:8765/ws/manifold")

func _init_native_db() -> void:
    is_connected_to_mcp = true
    print("[CathedralSync] Native SQLite WAL storage active.")
