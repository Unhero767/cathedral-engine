extends Node

func _ready() -> void:
    print("[Bootstrap] Inspecting scene tree and forcing viewport illumination...")
    call_deferred("_override_scene_and_spawn")

func _override_scene_and_spawn() -> void:
    var root = get_tree().root
    
    # 1. Inspect and purge any full-screen black UI controls blocking the 3D viewport
    for child in root.get_children():
        if child != self and child is Control:
            print("[Bootstrap] Removing blocking UI Control overlay: ", child.name)
            child.queue_free()
        elif child != self and child is Window:
            for subchild in child.get_children():
                if subchild is Control:
                    print("[Bootstrap] Freeing subwindow UI overlay: ", subchild.name)
                    subchild.queue_free()

    # 2. Spawn definitive Camera3D
    var camera = Camera3D.new()
    camera.name = "ForcedBootstrapCamera"
    camera.current = true
    root.add_child(camera)
    camera.look_at_from_position(Vector3(0, 3, 6), Vector3(0, 0, 0), Vector3.UP)
    
    # 3. Spawn bright DirectionalLight3D
    var light = DirectionalLight3D.new()
    light.name = "ForcedBootstrapLight"
    light.rotation_degrees = Vector3(-60, 30, 0)
    light.light_color = Color(1.0, 0.95, 0.85)
    light.light_energy = 3.0
    root.add_child(light)
    
    # 4. Spawn WorldEnvironment with visible background color
    var env_node = WorldEnvironment.new()
    env_node.name = "ForcedBootstrapEnvironment"
    var env = Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.1, 0.15, 0.25) # Deep Portolan Teal-Navy
    env_node.environment = env
    root.add_child(env_node)
    
    # 5. Spawn glowing MeshInstance3D with unmissable Kintsugi Gold material
    var mesh_inst = MeshInstance3D.new()
    mesh_inst.name = "ForcedTestSphere"
    var sphere = SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    mesh_inst.mesh = sphere
    
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(1.0, 0.8, 0.2) # Burnished Gold
    mat.emission_enabled = true
    mat.emission = Color(1.0, 0.6, 0.1)
    mat.emission_energy_multiplier = 2.0
    mesh_inst.material_override = mat
    
    root.add_child(mesh_inst)
    
    print("[Bootstrap] Force-spawn complete. Emissive gold sphere rendered at origin.")
