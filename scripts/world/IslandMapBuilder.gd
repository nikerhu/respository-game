class_name IslandMapBuilder
extends RefCounted

# Builds the 56x42 Stardew-style Chinese Rural Island Map
static func build_island(ground: TileMapLayer, obstacles: TileMapLayer, tileset: TileSet) -> void:
	ground.tile_set = tileset
	obstacles.tile_set = tileset
	obstacles.y_sort_enabled = true
	
	# Terrains in Set 0:
	# 0: Grass, 1: Dirt, 2: Sand, 3: Stone, 4: Ocean, 5: River, 6: Cliff, 7: Tidal,
	# 8: Mountain, 9: Dock, 10: PavedRoad, 11: FarmDry, 12: FarmWet, 13: FarmPaddy,
	# 14: FarmVeggie, 15: FarmWheat

	# -------------------------------------------------------------------------
	# 1. NATURAL GEOGRAPHY (Ground Layer)
	# -------------------------------------------------------------------------
	# A. Outer Ocean across entire 56x42 map
	var ocean_cells: Array[Vector2i] = []
	for y in range(42):
		for x in range(56):
			ocean_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(ocean_cells, 0, 4)

	# B. Tidal shallows
	var tidal_cells: Array[Vector2i] = []
	for y in range(3, 39):
		for x in range(3, 53):
			tidal_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(tidal_cells, 0, 7)

	# C. Sandy beaches
	var sand_cells: Array[Vector2i] = []
	for y in range(5, 37):
		for x in range(5, 51):
			sand_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(sand_cells, 0, 2)

	# D. Elevated Rocky Cliff Ring
	var cliff_cells: Array[Vector2i] = []
	for y in range(7, 34):
		for x in range(8, 48):
			cliff_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(cliff_cells, 0, 6)

	# E. Plateau Grass
	var grass_cells: Array[Vector2i] = []
	for y in range(9, 33):
		for x in range(10, 46):
			grass_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(grass_cells, 0, 0)

	# F. North-West High Mountain (Terrain 8)
	var mountain_cells: Array[Vector2i] = []
	for y in range(8, 14):
		for x in range(10, 24):
			mountain_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(mountain_cells, 0, 8)

	# Mountain Cave Entrance (2x2) at (13..14, 11..12)
	obstacles.set_cell(Vector2i(13, 11), 0, Vector2i(18, 8))
	obstacles.set_cell(Vector2i(14, 11), 0, Vector2i(19, 8))
	obstacles.set_cell(Vector2i(13, 12), 0, Vector2i(18, 9))
	obstacles.set_cell(Vector2i(14, 12), 0, Vector2i(19, 9))

	# Waterfall at (17, 10..12)
	ground.set_cell(Vector2i(17, 10), 0, Vector2i(18, 4))
	ground.set_cell(Vector2i(17, 11), 0, Vector2i(18, 5))
	ground.set_cell(Vector2i(17, 12), 0, Vector2i(18, 6))

	# Mountain Pines
	obstacles.set_cell(Vector2i(11, 9), 0, Vector2i(20, 8))
	obstacles.set_cell(Vector2i(19, 9), 0, Vector2i(20, 8))
	obstacles.set_cell(Vector2i(22, 9), 0, Vector2i(20, 8))

	# G. River flowing down from waterfall through western valley
	var river_cells: Array[Vector2i] = []
	for y in range(13, 34):
		river_cells.append(Vector2i(17, y))
	# River mouth spilling into sea at south
	for y in range(34, 38):
		river_cells.append(Vector2i(17, y))
	ground.set_cells_terrain_connect(river_cells, 0, 5)

	# -------------------------------------------------------------------------
	# 2. WESTERN AGRICULTURAL VALLEY (matching reference picture)
	# -------------------------------------------------------------------------
	# A. Golden Wheat Fields (Terrain 15, FarmWheat) at (x: 11..15, y: 15..18)
	var wheat_cells: Array[Vector2i] = []
	for y in range(15, 19):
		for x in range(11, 16):
			wheat_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(wheat_cells, 0, 15)

	# B. Cabbage & Vegetable Beds (Terrain 14, FarmVeggie) at (x: 11..15, y: 20..23)
	var veggie_cells: Array[Vector2i] = []
	for y in range(20, 24):
		for x in range(11, 16):
			veggie_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(veggie_cells, 0, 14)

	# C. Watered Rich Soil (Terrain 12, FarmWet) at (x: 11..15, y: 25..27)
	var wet_cells: Array[Vector2i] = []
	for y in range(25, 28):
		for x in range(11, 16):
			wet_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(wet_cells, 0, 12)

	# D. Flooded Rice Paddy (Terrain 13, FarmPaddy) at (x: 11..15, y: 29..31)
	var paddy_cells: Array[Vector2i] = []
	for y in range(29, 32):
		for x in range(11, 16):
			paddy_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(paddy_cells, 0, 13)

	# E. Arched Agricultural Greenhouse (64x32) at (12..13, 14)
	obstacles.set_cell(Vector2i(12, 14), 0, Vector2i(16, 12))
	obstacles.set_cell(Vector2i(13, 14), 0, Vector2i(17, 12))

	# F. Aquaculture Fish Pond at (13, 32)
	obstacles.set_cell(Vector2i(13, 32), 0, Vector2i(21, 12))

	# G. Wooden Bridges crossing the river
	# Bridge 1 at (17, 17) connecting wheat field to village street
	obstacles.set_cell(Vector2i(17, 17), 0, Vector2i(24, 8))
	obstacles.set_cell(Vector2i(16, 17), 0, Vector2i(26, 8))
	obstacles.set_cell(Vector2i(18, 17), 0, Vector2i(26, 8))

	# Bridge 2 at (17, 26) connecting vegetable field to village square
	obstacles.set_cell(Vector2i(17, 26), 0, Vector2i(24, 8))
	obstacles.set_cell(Vector2i(16, 26), 0, Vector2i(26, 8))
	obstacles.set_cell(Vector2i(18, 26), 0, Vector2i(26, 8))

	# -------------------------------------------------------------------------
	# 3. NORTH & NORTHEAST: HILLTOP PAVILION, PASTURE & LIGHTHOUSE
	# -------------------------------------------------------------------------
	# Hilltop Gazebo Pavilion (64x64) at (25..26, 9..10)
	obstacles.set_cell(Vector2i(25, 9), 0, Vector2i(14, 12))
	obstacles.set_cell(Vector2i(26, 9), 0, Vector2i(15, 12))
	obstacles.set_cell(Vector2i(25, 10), 0, Vector2i(14, 13))
	obstacles.set_cell(Vector2i(26, 10), 0, Vector2i(15, 13))

	# Pasture area fences at x: 33..41, y: 10..14
	for x in range(33, 42):
		obstacles.set_cell(Vector2i(x, 10), 0, Vector2i(39, 0)) # wood fence h
	for y in range(11, 14):
		obstacles.set_cell(Vector2i(33, y), 0, Vector2i(40, 0)) # wood fence v
		obstacles.set_cell(Vector2i(41, y), 0, Vector2i(40, 0))
	# Orchard trees inside pasture
	obstacles.set_cell(Vector2i(35, 11), 0, Vector2i(42, 0))
	obstacles.set_cell(Vector2i(36, 11), 0, Vector2i(43, 0))
	obstacles.set_cell(Vector2i(35, 12), 0, Vector2i(42, 1))
	obstacles.set_cell(Vector2i(36, 12), 0, Vector2i(43, 1))

	obstacles.set_cell(Vector2i(38, 11), 0, Vector2i(42, 0))
	obstacles.set_cell(Vector2i(39, 11), 0, Vector2i(43, 0))
	obstacles.set_cell(Vector2i(38, 12), 0, Vector2i(42, 1))
	obstacles.set_cell(Vector2i(39, 12), 0, Vector2i(43, 1))

	# Rocky cape and Coastal Lighthouse (32x96) at (44, 9..11)
	obstacles.set_cell(Vector2i(44, 9), 0, Vector2i(12, 12))
	obstacles.set_cell(Vector2i(44, 10), 0, Vector2i(12, 13))
	obstacles.set_cell(Vector2i(44, 11), 0, Vector2i(12, 14))

	# -------------------------------------------------------------------------
	# 4. VILLAGE THOROUGHFARES & PROTAGONIST'S HOME
	# -------------------------------------------------------------------------
	# Paved village roads (Terrain 10)
	var paved_cells: Array[Vector2i] = []
	# East-west main street connecting bridges across village: y=21, x=18..40
	for x in range(18, 41):
		paved_cells.append(Vector2i(x, 21))
	# North-south harbor avenue from port: x=27, y=14..33
	for y in range(14, 34):
		paved_cells.append(Vector2i(27, y))
	# Fork to protagonist's home: x=22..26, y=19
	for x in range(22, 27):
		paved_cells.append(Vector2i(x, 19))
	ground.set_cells_terrain_connect(paved_cells, 0, 10)

	# PROTAGONIST'S FAMILY HOME at (x: 22..24, y: 17..18)
	# Roof (3x1):
	obstacles.set_cell(Vector2i(22, 17), 0, Vector2i(36, 1))
	obstacles.set_cell(Vector2i(23, 17), 0, Vector2i(37, 1))
	obstacles.set_cell(Vector2i(24, 17), 0, Vector2i(38, 1))
	# Walls (3x1):
	obstacles.set_cell(Vector2i(22, 18), 0, Vector2i(36, 2)) # plain white
	obstacles.set_cell(Vector2i(23, 18), 0, Vector2i(37, 2)) # window
	obstacles.set_cell(Vector2i(24, 18), 0, Vector2i(38, 2)) # front door! (HOME_DOOR is here!)
	# Red lantern by front door
	obstacles.set_cell(Vector2i(25, 17), 0, Vector2i(40, 4))
	# Courtyard fences & props:
	obstacles.set_cell(Vector2i(20, 18), 0, Vector2i(41, 0)) # bamboo fence
	obstacles.set_cell(Vector2i(20, 19), 0, Vector2i(41, 0))
	obstacles.set_cell(Vector2i(21, 18), 0, Vector2i(39, 4)) # crop drying rack (chilis & corn)
	obstacles.set_cell(Vector2i(21, 19), 0, Vector2i(36, 4)) # stone water well
	obstacles.set_cell(Vector2i(22, 19), 0, Vector2i(37, 4)) # stone millstone
	obstacles.set_cell(Vector2i(25, 19), 0, Vector2i(38, 4)) # wooden wheelbarrow

	# Other village houses
	# House 2: (x: 30..32, y: 17..18)
	obstacles.set_cell(Vector2i(30, 17), 0, Vector2i(36, 1))
	obstacles.set_cell(Vector2i(31, 17), 0, Vector2i(37, 1))
	obstacles.set_cell(Vector2i(32, 17), 0, Vector2i(38, 1))
	obstacles.set_cell(Vector2i(30, 18), 0, Vector2i(36, 2))
	obstacles.set_cell(Vector2i(31, 18), 0, Vector2i(37, 2))
	obstacles.set_cell(Vector2i(32, 18), 0, Vector2i(38, 2))

	# House 3: (x: 36..38, y: 17..18)
	obstacles.set_cell(Vector2i(36, 17), 0, Vector2i(36, 1))
	obstacles.set_cell(Vector2i(37, 17), 0, Vector2i(37, 1))
	obstacles.set_cell(Vector2i(38, 17), 0, Vector2i(38, 1))
	obstacles.set_cell(Vector2i(36, 18), 0, Vector2i(36, 2))
	obstacles.set_cell(Vector2i(37, 18), 0, Vector2i(37, 2))
	obstacles.set_cell(Vector2i(38, 18), 0, Vector2i(38, 2))

	# House 4: (x: 31..33, y: 24..25)
	obstacles.set_cell(Vector2i(31, 24), 0, Vector2i(36, 1))
	obstacles.set_cell(Vector2i(32, 24), 0, Vector2i(37, 1))
	obstacles.set_cell(Vector2i(33, 24), 0, Vector2i(38, 1))
	obstacles.set_cell(Vector2i(31, 25), 0, Vector2i(36, 2))
	obstacles.set_cell(Vector2i(32, 25), 0, Vector2i(37, 2))
	obstacles.set_cell(Vector2i(33, 25), 0, Vector2i(38, 2))

	# Bamboo grove at (28, 17..18)
	obstacles.set_cell(Vector2i(28, 17), 0, Vector2i(44, 0))
	obstacles.set_cell(Vector2i(28, 18), 0, Vector2i(44, 1))

	# Riverside Weeping Willow (2x2) at (19..20, 22..23)
	obstacles.set_cell(Vector2i(19, 22), 0, Vector2i(45, 0))
	obstacles.set_cell(Vector2i(20, 22), 0, Vector2i(46, 0))
	obstacles.set_cell(Vector2i(19, 23), 0, Vector2i(45, 1))
	obstacles.set_cell(Vector2i(20, 23), 0, Vector2i(46, 1))

	# -------------------------------------------------------------------------
	# 5. SOUTH: HARBOR PORT, STAIRS, DOCKS & FISHING BOATS
	# -------------------------------------------------------------------------
	# Cliff Stairs connecting plateau to beach:
	# West stone stairs at (19, 33)
	ground.set_cell(Vector2i(19, 33), 0, Vector2i(27, 8))
	# East wood stairs at (36, 33)
	ground.set_cell(Vector2i(36, 33), 0, Vector2i(28, 8))

	# Harbor Market Stalls along waterfront:
	obstacles.set_cell(Vector2i(24, 32), 0, Vector2i(18, 12)) # blue stall
	obstacles.set_cell(Vector2i(26, 32), 0, Vector2i(19, 12)) # red stall
	obstacles.set_cell(Vector2i(30, 32), 0, Vector2i(20, 12)) # yellow stall

	# Harbor Wooden Docks & Pier (Terrain 9, Dock)
	var dock_cells: Array[Vector2i] = []
	# Waterfront boardwalk: y=34, x=23..35
	for x in range(23, 36):
		dock_cells.append(Vector2i(x, 34))
	# Main pier extending south into ocean: x=27..28, y=35..38
	for y in range(35, 39):
		dock_cells.append(Vector2i(27, y))
		dock_cells.append(Vector2i(28, y))
	ground.set_cells_terrain_connect(dock_cells, 0, 9)

	# Dock ends with bollard at (27, 39) and (28, 39)
	ground.set_cell(Vector2i(27, 39), 0, Vector2i(29, 8))
	ground.set_cell(Vector2i(28, 39), 0, Vector2i(29, 8))

	# Traditional Wupeng Wooden Fishing Boats (64x32) moored beside pier:
	# Boat 1 on left of pier: at (25..26, 37)
	obstacles.set_cell(Vector2i(25, 37), 0, Vector2i(42, 4))
	obstacles.set_cell(Vector2i(26, 37), 0, Vector2i(43, 4))
	# Boat 2 on right of pier: at (29..30, 37)
	obstacles.set_cell(Vector2i(29, 37), 0, Vector2i(42, 4))
	obstacles.set_cell(Vector2i(30, 37), 0, Vector2i(43, 4))

	# Drying fishing nets on sandy beach at (21, 35) and (34, 35)
	obstacles.set_cell(Vector2i(21, 35), 0, Vector2i(44, 4))
	obstacles.set_cell(Vector2i(34, 35), 0, Vector2i(44, 4))

	# Sea Reefs in surrounding ocean
	ground.set_cell(Vector2i(2, 6), 0, Vector2i(12, 8))
	ground.set_cell(Vector2i(52, 28), 0, Vector2i(13, 8))
	ground.set_cell(Vector2i(22, 40), 0, Vector2i(15, 8))
	ground.set_cell(Vector2i(35, 40), 0, Vector2i(13, 8))
	ground.set_cell(Vector2i(42, 38), 0, Vector2i(12, 8))

	print("Island map generation complete (56x42 tiles = 1792x1344 px).")
