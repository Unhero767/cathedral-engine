extends SceneTree

func _initialize() -> void:
    print("[HEADLESS] Initializing Cathedral-Engine CathedralAvatarDemo preview...")
    var scene_path = "res://scenes/CathedralAvatarDemo.tscn"
    
    if not FileAccess.file_exists(scene_path):
        scene_path = "res://scenes/chambers/chamber_v.tscn"
        
    print("[HEADLESS] Loading scene from: ", scene_path)
    var packed_scene = load(scene_path)
    if packed_scene == null:
        printerr("[HEADLESS-ERROR] Failed to load packed scene at: ", scene_path)
        quit(1)
        return
        
    var instance = packed_scene.instantiate()
    if instance == null:
        printerr("[HEADLESS-ERROR] Failed to instantiate scene.")
        quit(1)
        return
        
    root.add_child(instance)
    print("[HEADLESS-PASS] Scene instantiated successfully with node count: ", instance.get_child_count(true))
    quit(0)
