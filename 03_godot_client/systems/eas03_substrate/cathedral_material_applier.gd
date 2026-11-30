extends Node3D

@export var target_mesh: MeshInstance3D

func _ready() -> void:
    if not target_mesh:
        target_mesh = _find_mesh_instance(self)
        
    if not target_mesh:
        printerr("[SHADER] No target MeshInstance3D found for cathedral manifold override.")
        return
        
    var shader_path = "res://shaders/cathedral_manifold.gdshader"
    var shader = load(shader_path) as Shader
    if not shader:
        printerr("[SHADER] Failed to load shader from: ", shader_path)
        return
        
    var material = ShaderMaterial.new()
    material.shader = shader
    
    material.set_shader_parameter("u_d_phi_dt", 1.25)
    material.set_shader_parameter("u_epistemic_tension", 0.45)
    material.set_shader_parameter("u_harmonic_scar_count", 2.0)
    material.set_shader_parameter("u_gold_emission_color", Color(1.0, 0.75, 0.2, 1.0))
    
    target_mesh.material_override = material
    print("[PASS] Cathedral manifold material override applied to: ", target_mesh.name)

func _find_mesh_instance(node: Node) -> MeshInstance3D:
    if node is MeshInstance3D:
        return node as MeshInstance3D
    for child in node.get_children():
        var found = _find_mesh_instance(child)
        if found:
            return found
    return null
