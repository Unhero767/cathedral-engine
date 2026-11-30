extends Node

@export var websocket_url: String = "ws://127.0.0.1:8766/ws/telemetry"
@export var target_mesh_instance: MeshInstance3D

var socket := WebSocketPeer.new()
var reconnect_timer: float = 0.0

func _ready() -> void:
    print("[TELEMETRY] Connecting to FastAPI FDE9 stream at: ", websocket_url)
    socket.connect_to_url(websocket_url)

func _process(delta: float) -> void:
    socket.poll()
    var state = socket.get_ready_state()
    
    if state == WebSocketPeer.STATE_OPEN:
        while socket.get_available_packet_count() > 0:
            var packet = socket.get_packet()
            var json_string = packet.get_string_from_utf-8()
            _process_telemetry_payload(json_string)
            
    elif state == WebSocketPeer.STATE_CLOSED:
        var code = socket.get_close_code()
        var reason = socket.get_close_reason()
        reconnect_timer += delta
        if reconnect_timer > 3.0:
            reconnect_timer = 0.0
            socket.connect_to_url(websocket_url)

func _process_telemetry_payload(json_str: String) -> void:
    var json = JSON.new()
    var error = json.parse(json_str)
    if error != OK:
        return
        
    var data = json.get_data() as Dictionary
    if not data.has("d_phi_dt"):
        return
        
    var d_phi_dt = float(data.get("d_phi_dt", 0.0))
    var tension = float(data.get("epistemic_tension", 0.0))
    var scars = int(data.get("active_harmonic_scars", 0))
    
    if target_mesh_instance and target_mesh_instance.material_override:
        var mat = target_mesh_instance.material_override as ShaderMaterial
        if mat:
            mat.set_shader_parameter("u_d_phi_dt", d_phi_dt)
            mat.set_shader_parameter("u_epistemic_tension", tension)
            mat.set_shader_parameter("u_harmonic_scar_count", float(scars))
