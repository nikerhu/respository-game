extends SceneTree

func _init() -> void:
	print("[Test] Starting farm map headless verification...")
	var village = Node2D.new()
	village.name = "VillageRoot"
	root.add_child(village)
	
	var res = FarmMapLoader.build_farm_map(village)
	print("[Test] Map build completed!")
	print("[Test] Door pos: ", res["door_pos"])
	print("[Test] Player spawn pos: ", res["player_spawn_pos"])
	
	var props_layer = village.get_node_or_null("PropsLayer")
	if props_layer:
		var fence_count = 0
		for child in props_layer.get_children():
			if "fence" in child.name.to_lower():
				fence_count += 1
		print("[Test] PropsLayer children count: ", props_layer.get_child_count())
		print("[Test] Fence sprites count: ", fence_count)
	else:
		printerr("[Test] Error: PropsLayer not found!")
		quit(1)
		return
		
	var physics_body = village.get_node_or_null("FarmPhysicsColliders")
	if physics_body:
		print("[Test] FarmPhysicsColliders created successfully with ", physics_body.get_child_count(), " collision shapes.")
	else:
		printerr("[Test] Error: FarmPhysicsColliders not found!")
		quit(1)
		return

	print("[Test] Verification passed successfully! Exiting.")
	quit(0)
