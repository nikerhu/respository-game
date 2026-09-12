extends Node2D

func _ready() -> void:
	print("Capturing full overview of Stardew-style TileMap island...")
	var village_scene: PackedScene = load("res://scenes/world/VillageMap.tscn")
	var village = village_scene.instantiate()
	add_child(village)
	
	# Adjust camera or viewport to show the entire 1792x1344 map
	var cam = Camera2D.new()
	cam.position = Vector2(896, 672)
	cam.zoom = Vector2(1280.0 / 1792.0, 720.0 / 1344.0)
	cam.make_current()
	add_child(cam)

	# Wait 2 frames for rendering
	await get_tree().process_frame
	await get_tree().process_frame

	var img = get_viewport().get_texture().get_image()
	if img:
		var save_path = "C:/Users/16979/.gemini/antigravity/brain/1a07d6ce-6ff2-4e49-895f-f43cca1b257d/verified_stardew_island_full.png"
		img.save_png(save_path)
		print("Saved full overview screenshot to: ", save_path)
	
	get_tree().quit(0)
