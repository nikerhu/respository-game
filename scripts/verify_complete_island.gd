extends Node2D

func _ready() -> void:
	print("=== Running Complete 7-Phase Island World Verification ===")
	var tileset: TileSet = load("res://resources/tilesets/world_tileset.tres")
	if not tileset:
		printerr("FAIL: Could not load world_tileset.tres")
		get_tree().quit(1)
		return
		
	print("Loaded world_tileset.tres successfully.")
	print("Terrains count: ", tileset.get_terrains_count(0))
	for i in range(tileset.get_terrains_count(0)):
		print(" - Terrain ", i, ": ", tileset.get_terrain_name(0, i))
	
	# Layer 0: Ground & Base Terrains (Ocean, Tidal, Sand, Cliff, Grass, Mountain, River, Road, Farm)
	var base_layer = TileMapLayer.new()
	base_layer.tile_set = tileset
	base_layer.name = "BaseLayer"
	add_child(base_layer)

	# Layer 1: Overlays & Structures (Bridges, House, Props, Trees, Boats)
	var deco_layer = TileMapLayer.new()
	deco_layer.tile_set = tileset
	deco_layer.name = "DecoLayer"
	deco_layer.y_sort_enabled = true
	add_child(deco_layer)

	# 1. Base Ocean (4) across entire 40x25 grid
	var ocean_cells: Array[Vector2i] = []
	for y in range(25):
		for x in range(40):
			ocean_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(ocean_cells, 0, 4)

	# 2. Tidal Shallows (7)
	var tidal_cells: Array[Vector2i] = []
	for y in range(2, 23):
		for x in range(2, 38):
			tidal_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(tidal_cells, 0, 7)

	# 3. Beach Sand (2)
	var sand_cells: Array[Vector2i] = []
	for y in range(4, 21):
		for x in range(4, 36):
			sand_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(sand_cells, 0, 2)

	# 4. Elevated Cliff Ridge (6)
	var cliff_cells: Array[Vector2i] = []
	for y in range(6, 19):
		for x in range(7, 33):
			cliff_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(cliff_cells, 0, 6)

	# 5. Plateau Grass (0)
	var grass_cells: Array[Vector2i] = []
	for y in range(7, 18):
		for x in range(9, 31):
			grass_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(grass_cells, 0, 0)

	# 6. Mountain Range (8) in the North
	var mountain_cells: Array[Vector2i] = []
	for y in range(7, 11):
		for x in range(12, 28):
			mountain_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(mountain_cells, 0, 8)

	# 7. Mountain Cave Entrance (2x2) at (15, 9)
	base_layer.set_cell(Vector2i(15, 9), 0, Vector2i(18, 8))
	base_layer.set_cell(Vector2i(16, 9), 0, Vector2i(19, 8))
	base_layer.set_cell(Vector2i(15, 10), 0, Vector2i(18, 9))
	base_layer.set_cell(Vector2i(16, 10), 0, Vector2i(19, 9))

	# 8. Waterfall at (22, 8..10)
	base_layer.set_cell(Vector2i(22, 8), 0, Vector2i(18, 4))
	base_layer.set_cell(Vector2i(22, 9), 0, Vector2i(18, 5))
	base_layer.set_cell(Vector2i(22, 10), 0, Vector2i(18, 6))

	# 9. River (5) flowing south through island
	var river_cells: Array[Vector2i] = []
	for y in range(11, 24):
		river_cells.append(Vector2i(22, y))
	base_layer.set_cells_terrain_connect(river_cells, 0, 5)

	# 10. Paved Village Main Street (Terrain 10)
	var paved_cells: Array[Vector2i] = []
	for x in range(10, 22):
		paved_cells.append(Vector2i(x, 14))
	for y in range(12, 17):
		paved_cells.append(Vector2i(13, y))
	base_layer.set_cells_terrain_connect(paved_cells, 0, 10)

	# 11. Wooden Bridge across river at (22, 14)
	deco_layer.set_cell(Vector2i(22, 14), 0, Vector2i(24, 8))
	deco_layer.set_cell(Vector2i(21, 14), 0, Vector2i(26, 8))
	deco_layer.set_cell(Vector2i(23, 14), 0, Vector2i(26, 8))

	# 12. Cliff Stairs (West Stone, East Wood)
	base_layer.set_cell(Vector2i(7, 14), 0, Vector2i(27, 8))
	base_layer.set_cell(Vector2i(32, 14), 0, Vector2i(28, 8))

	# 13. Wooden Pier / Dock extending into ocean from south beach
	var dock_cells: Array[Vector2i] = []
	for y in range(19, 24):
		dock_cells.append(Vector2i(15, y))
	base_layer.set_cells_terrain_connect(dock_cells, 0, 9)
	base_layer.set_cell(Vector2i(15, 24), 0, Vector2i(29, 8))

	# 14. PHASE 6: Agricultural Farmlands!
	# A. Dry Plowed Farmland (Terrain 11) on East side (x: 24..27, y: 12..14)
	var farm_dry_cells: Array[Vector2i] = []
	for y in range(12, 15):
		for x in range(24, 28):
			farm_dry_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(farm_dry_cells, 0, 11)

	# B. Watered Rich Farmland (Terrain 12) (x: 24..27, y: 15..17)
	var farm_wet_cells: Array[Vector2i] = []
	for y in range(15, 18):
		for x in range(24, 28):
			farm_wet_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(farm_wet_cells, 0, 12)

	# C. Flooded Rice Paddy Field (Terrain 13) on Southeast (x: 28..30, y: 13..16)
	var farm_paddy_cells: Array[Vector2i] = []
	for y in range(13, 17):
		for x in range(28, 31):
			farm_paddy_cells.append(Vector2i(x, y))
	base_layer.set_cells_terrain_connect(farm_paddy_cells, 0, 13)

	# D. Irrigation Ditch connecting river to farm plots
	base_layer.set_cell(Vector2i(23, 13), 0, Vector2i(37, 6)) # irrigation ditch horizontal
	deco_layer.set_cell(Vector2i(23, 13), 0, Vector2i(41, 4)) # wooden sluice gate controlling river intake!

	# 15. PHASE 7: Village Architecture & Living Props!
	# A. Traditional Rural House at (x: 10..12, y: 11..12)
	# Roof (3x1): (36..38, 1) eave
	deco_layer.set_cell(Vector2i(10, 11), 0, Vector2i(36, 1))
	deco_layer.set_cell(Vector2i(11, 11), 0, Vector2i(37, 1))
	deco_layer.set_cell(Vector2i(12, 11), 0, Vector2i(38, 1))
	# Walls (3x1): White wall, window, door
	deco_layer.set_cell(Vector2i(10, 12), 0, Vector2i(36, 2)) # plain white
	deco_layer.set_cell(Vector2i(11, 12), 0, Vector2i(37, 2)) # window
	deco_layer.set_cell(Vector2i(12, 12), 0, Vector2i(38, 2)) # door
	# Hanging red lantern beside entrance
	deco_layer.set_cell(Vector2i(13, 11), 0, Vector2i(40, 4))

	# B. Courtyard Props & Fences
	deco_layer.set_cell(Vector2i(9, 11), 0, Vector2i(39, 0)) # wood fence
	deco_layer.set_cell(Vector2i(9, 12), 0, Vector2i(40, 0)) # wood fence v
	deco_layer.set_cell(Vector2i(9, 13), 0, Vector2i(36, 4)) # stone water well
	deco_layer.set_cell(Vector2i(11, 13), 0, Vector2i(37, 4)) # stone millstone
	deco_layer.set_cell(Vector2i(14, 13), 0, Vector2i(38, 4)) # wooden wheelbarrow
	deco_layer.set_cell(Vector2i(14, 15), 0, Vector2i(39, 4)) # crop drying rack (chilis & corn)

	# 16. PHASE 7: Nature & Flora!
	# Fruit Tree (Peach) 2x2 at (x: 18..19, y: 11..12)
	deco_layer.set_cell(Vector2i(18, 11), 0, Vector2i(42, 0))
	deco_layer.set_cell(Vector2i(19, 11), 0, Vector2i(43, 0))
	deco_layer.set_cell(Vector2i(18, 12), 0, Vector2i(42, 1))
	deco_layer.set_cell(Vector2i(19, 12), 0, Vector2i(43, 1))

	# Bamboo Grove 1x2 at (x: 16, y: 11..12)
	deco_layer.set_cell(Vector2i(16, 11), 0, Vector2i(44, 0))
	deco_layer.set_cell(Vector2i(16, 12), 0, Vector2i(44, 1))

	# Riverside Weeping Willow 2x2 at river bend (x: 20..21, y: 16..17)
	deco_layer.set_cell(Vector2i(20, 16), 0, Vector2i(45, 0))
	deco_layer.set_cell(Vector2i(21, 16), 0, Vector2i(46, 0))
	deco_layer.set_cell(Vector2i(20, 17), 0, Vector2i(45, 1))
	deco_layer.set_cell(Vector2i(21, 17), 0, Vector2i(46, 1))

	# Wild flower clusters on grass
	deco_layer.set_cell(Vector2i(17, 14), 0, Vector2i(47, 0))
	deco_layer.set_cell(Vector2i(11, 16), 0, Vector2i(47, 0))

	# 17. PHASE 7: Marine & Coastline!
	# Traditional Chinese Wupeng Wooden Fishing Boat moored beside dock (x: 16..17, y: 22)
	deco_layer.set_cell(Vector2i(16, 22), 0, Vector2i(42, 4))
	deco_layer.set_cell(Vector2i(17, 22), 0, Vector2i(43, 4))

	# Drying Fishing Net on beach at (x: 12, y: 19)
	deco_layer.set_cell(Vector2i(12, 19), 0, Vector2i(44, 4))

	# Mountain pines on north ridge
	deco_layer.set_cell(Vector2i(13, 7), 0, Vector2i(20, 8))
	deco_layer.set_cell(Vector2i(26, 7), 0, Vector2i(20, 8))

	# Sea reefs
	base_layer.set_cell(Vector2i(1, 5), 0, Vector2i(12, 8))
	base_layer.set_cell(Vector2i(38, 19), 0, Vector2i(13, 8))
	base_layer.set_cell(Vector2i(37, 5), 0, Vector2i(15, 8))

	print("Successfully assembled complete 7-Phase island scene!")

	# Wait 2 frames for rendering
	await get_tree().process_frame
	await get_tree().process_frame
	
	var img = get_viewport().get_texture().get_image()
	if img:
		var save_path = "C:/Users/16979/.gemini/antigravity/brain/1a07d6ce-6ff2-4e49-895f-f43cca1b257d/verified_complete_island_render.png"
		var err = img.save_png(save_path)
		if err == OK:
			print("Saved Complete 7-Phase verification render to: ", save_path)
		else:
			printerr("Failed to save render, error: ", err)
	else:
		printerr("Viewport texture image was null!")
		
	get_tree().quit(0)
