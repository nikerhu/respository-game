extends Node2D

func _ready() -> void:
	print("=== Running Phase 5 Road & Transit Verification ===")
	var tileset: TileSet = load("res://resources/tilesets/world_tileset.tres")
	if not tileset:
		printerr("FAIL: Could not load world_tileset.tres")
		get_tree().quit(1)
		return
		
	print("Loaded world_tileset.tres successfully.")
	print("Terrains in Set 0: ", tileset.get_terrains_count(0))
	for i in range(tileset.get_terrains_count(0)):
		print(" - Terrain ", i, ": ", tileset.get_terrain_name(0, i))
	
	var layer = TileMapLayer.new()
	layer.tile_set = tileset
	add_child(layer)
	
	# Map grid: 40 columns x 25 rows
	# Terrain IDs:
	# 0: Grass, 1: Dirt, 2: Sand, 3: Stone, 4: Ocean, 5: River, 6: Cliff, 7: Tidal, 8: Mountain, 9: Dock, 10: PavedRoad

	# 1. Base: Ocean (4) across entire map
	var ocean_cells: Array[Vector2i] = []
	for y in range(25):
		for x in range(40):
			ocean_cells.append(Vector2i(x, y))
	layer.set_cells_terrain_connect(ocean_cells, 0, 4)

	# 2. Tidal Shallows (7)
	var tidal_cells: Array[Vector2i] = []
	for y in range(2, 23):
		for x in range(2, 38):
			tidal_cells.append(Vector2i(x, y))
	layer.set_cells_terrain_connect(tidal_cells, 0, 7)

	# 3. Beach Sand (2)
	var sand_cells: Array[Vector2i] = []
	for y in range(4, 21):
		for x in range(4, 36):
			sand_cells.append(Vector2i(x, y))
	layer.set_cells_terrain_connect(sand_cells, 0, 2)

	# 4. Elevated Cliff Ridge (6)
	var cliff_cells: Array[Vector2i] = []
	for y in range(6, 19):
		for x in range(7, 33):
			cliff_cells.append(Vector2i(x, y))
	layer.set_cells_terrain_connect(cliff_cells, 0, 6)

	# 5. Plateau Grass (0)
	var grass_cells: Array[Vector2i] = []
	for y in range(7, 18):
		for x in range(9, 31):
			grass_cells.append(Vector2i(x, y))
	layer.set_cells_terrain_connect(grass_cells, 0, 0)

	# 6. Mountain (8) in the North
	var mountain_cells: Array[Vector2i] = []
	for y in range(7, 11):
		for x in range(12, 28):
			mountain_cells.append(Vector2i(x, y))
	layer.set_cells_terrain_connect(mountain_cells, 0, 8)

	# 7. Mountain Cave Entrance (2x2) at (15, 9)
	layer.set_cell(Vector2i(15, 9), 0, Vector2i(18, 8))
	layer.set_cell(Vector2i(16, 9), 0, Vector2i(19, 8))
	layer.set_cell(Vector2i(15, 10), 0, Vector2i(18, 9))
	layer.set_cell(Vector2i(16, 10), 0, Vector2i(19, 9))

	# 8. Waterfall at (22, 8..10)
	layer.set_cell(Vector2i(22, 8), 0, Vector2i(18, 4))
	layer.set_cell(Vector2i(22, 9), 0, Vector2i(18, 5))
	layer.set_cell(Vector2i(22, 10), 0, Vector2i(18, 6))

	# 9. River (5) flowing south
	var river_cells: Array[Vector2i] = []
	for y in range(11, 24):
		river_cells.append(Vector2i(22, y))
	layer.set_cells_terrain_connect(river_cells, 0, 5)

	# 10. PHASE 5: Paved Village Main Street (Terrain 10)
	# Runs east-west across plateau from x=10 to x=21
	var paved_cells: Array[Vector2i] = []
	for x in range(10, 22):
		paved_cells.append(Vector2i(x, 14))
	# A perpendicular fork in the village center
	for y in range(11, 17):
		paved_cells.append(Vector2i(13, y))
	layer.set_cells_terrain_connect(paved_cells, 0, 10)

	# 11. PHASE 5: Wooden Bridge crossing the river at (22, 14)
	# bridge_wood_horizontal at atlas coord (24, 8)
	layer.set_cell(Vector2i(22, 14), 0, Vector2i(24, 8))
	# Bridge bridgehead ramps on left & right
	layer.set_cell(Vector2i(21, 14), 0, Vector2i(26, 8))
	layer.set_cell(Vector2i(23, 14), 0, Vector2i(26, 8))

	# 12. PHASE 5: Cliff Stairs connecting plateau grass to beach sand
	# West stairs (Stone cliff stairs) at (7, 14)
	layer.set_cell(Vector2i(7, 14), 0, Vector2i(27, 8))
	# East stairs (Wood cliff stairs) at (32, 14)
	layer.set_cell(Vector2i(32, 14), 0, Vector2i(28, 8))

	# 13. PHASE 5: Wooden Dock / Pier extending into Ocean from south beach
	# Terrain 9 (Dock Autotile) from (14..15, y: 19..23)
	var dock_cells: Array[Vector2i] = []
	for y in range(19, 24):
		dock_cells.append(Vector2i(15, y))
	layer.set_cells_terrain_connect(dock_cells, 0, 9)
	# End of dock with mooring post at (15, 24)
	layer.set_cell(Vector2i(15, 24), 0, Vector2i(29, 8))

	# 14. Mountain Pines & Sea Reefs decoration
	layer.set_cell(Vector2i(13, 7), 0, Vector2i(20, 8))
	layer.set_cell(Vector2i(26, 7), 0, Vector2i(20, 8))
	layer.set_cell(Vector2i(1, 5), 0, Vector2i(12, 8))
	layer.set_cell(Vector2i(38, 19), 0, Vector2i(13, 8))
	layer.set_cell(Vector2i(37, 5), 0, Vector2i(15, 8))

	print("Autotiled island landscape with Phase 5 Roads, Bridge, Stairs, and Pier!")
	
	# Wait 2 frames for rendering
	await get_tree().process_frame
	await get_tree().process_frame
	
	var img = get_viewport().get_texture().get_image()
	if img:
		var save_path = "C:/Users/16979/.gemini/antigravity/brain/1a07d6ce-6ff2-4e49-895f-f43cca1b257d/verified_phase5_render.png"
		var err = img.save_png(save_path)
		if err == OK:
			print("Saved Phase 5 verification render to: ", save_path)
		else:
			printerr("Failed to save render, error: ", err)
	else:
		printerr("Viewport texture image was null!")
		
	get_tree().quit(0)
