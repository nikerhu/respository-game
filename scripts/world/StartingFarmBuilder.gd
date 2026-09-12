class_name StartingFarmBuilder
extends RefCounted

const MailboxScript = preload("res://scripts/world/Mailbox.gd")
const ShippingBinScript = preload("res://scripts/world/ShippingBin.gd")

# Builds the Stardew-Valley-style Starting Farm:
# - Map dimensions: 40x64 tiles (1280x2048 px)
# - Vertical layout:
#   * Top 1/8th (~0..256px): House close to back background, towering bamboo grove, 1-2 trees, fence, lawn & east road.
#   * Bottom 7/8ths (~256..2048px): Vast wasteland dirt, scattered standing trees (oaks, pines, peach trees),
#     organic grass patches ("一块块草地"), boulders, field rocks, stumps, fallen logs, and wild weeds.
# - Boundaries ("最边界就是这的树木林"):
#   * South: Dense tree forest of peach blossoms, oaks, pines, and bushes.
#   * West: Continuous dense forest wall from top to bottom.
#   * East: Continuous dense forest wall, with open dirt road at Y = 250..310.
#   * North: Towering bamboo grove (taller than house, uneven heights) + boundary trees.

static func create_soil_tileset() -> TileSet:
	var soil_tileset := TileSet.new()
	soil_tileset.tile_size = Vector2i(32, 32)
	var tex_dry = load("res://assets/tiles/terrain_farm/farm_dry_center.png")
	var tex_wet = load("res://assets/tiles/terrain_farm/farm_wet_center.png")
	var s_dry := TileSetAtlasSource.new()
	s_dry.texture = tex_dry
	s_dry.texture_region_size = Vector2i(32, 32)
	s_dry.create_tile(Vector2i(0, 0))
	soil_tileset.add_source(s_dry, 0)
	var s_wet := TileSetAtlasSource.new()
	s_wet.texture = tex_wet
	s_wet.texture_region_size = Vector2i(32, 32)
	s_wet.create_tile(Vector2i(0, 0))
	soil_tileset.add_source(s_wet, 1)
	return soil_tileset

static func build_starting_farm(village: Node2D, ground: TileMapLayer, obstacles: TileMapLayer, tileset: TileSet) -> Dictionary:
	ground.tile_set = tileset
	obstacles.tile_set = tileset
	obstacles.y_sort_enabled = true
	
	const MAP_COLS = 40
	const MAP_ROWS = 64 # 2048 px tall (1/8th = 256 px; 7/8th = 1792 px)
	
	# -------------------------------------------------------------------------
	# 1. GROUND LAYER (Dirt Base + Behind-fence Grass + House Lawn + Grass Patches)
	# -------------------------------------------------------------------------
	# A. Base layer: Vast untilled dirt (Terrain 1: Dirt) across entire map
	var all_cells: Array[Vector2i] = []
	for y in range(MAP_ROWS):
		for x in range(MAP_COLS):
			all_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(all_cells, 0, 1) # Terrain 1: Dirt
	
	# B. Behind-fence northern border (y: -4..3) - Lush green grass under bamboo & pines
	var north_grass: Array[Vector2i] = []
	for y in range(-4, 4):
		for x in range(MAP_COLS):
			north_grass.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(north_grass, 0, 0) # Terrain 0: Grass

	# C. Cozy Grass Lawn around the Farmhouse (x: 13..24, y: 3..8)
	var lawn_cells: Array[Vector2i] = []
	for y in range(3, 9):
		for x in range(13, 25):
			lawn_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(lawn_cells, 0, 0) # Terrain 0: Grass

	# D. Road from House Doorstep out to the East Border (x: 23..39, y: 7..9)
	# An open, natural worn dirt road leading out to the right boundary (no gate!)
	var east_road: Array[Vector2i] = []
	for y in range(7, 10):
		for x in range(23, 40):
			east_road.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(east_road, 0, 1) # Terrain 1: Dirt

	# E. "一块块草地" - Natural organic green grass islands embedded in the wasteland field
	var grass_patch_zones = [
		{"x1": 3, "x2": 10, "y1": 12, "y2": 18},
		{"x1": 27, "x2": 36, "y1": 12, "y2": 18},
		{"x1": 4, "x2": 13, "y1": 23, "y2": 30},
		{"x1": 24, "x2": 34, "y1": 23, "y2": 31},
		{"x1": 5, "x2": 14, "y1": 35, "y2": 43},
		{"x1": 25, "x2": 35, "y1": 36, "y2": 44},
		{"x1": 13, "x2": 25, "y1": 46, "y2": 54},
		{"x1": 4, "x2": 12, "y1": 52, "y2": 58},
		{"x1": 26, "x2": 36, "y1": 51, "y2": 59}
	]
	var wasteland_grass_cells: Array[Vector2i] = []
	for zone in grass_patch_zones:
		var zx1: int = zone["x1"]
		var zx2: int = zone["x2"]
		var zy1: int = zone["y1"]
		var zy2: int = zone["y2"]
		for y in range(zy1, zy2 + 1):
			for x in range(zx1, zx2 + 1):
				if (x == zx1 or x == zx2) and (y == zy1 or y == zy2):
					continue
				wasteland_grass_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(wasteland_grass_cells, 0, 0) # Terrain 0: Grass

	# -------------------------------------------------------------------------
	# 2. FARMHOUSE (Stardew Scale 0.52: 250x184 px, Door: 34x72 px)
	# -------------------------------------------------------------------------
	# Placed at top 1/8th: house base at y = 250 (roof apex at 250 - 184 = 66px!)
	var house_base_pos := Vector2(580, 250)
	var house_scale := Vector2(0.52, 0.52)
	
	# A. Ground Shadow under House (Z-index -1)
	var shadow_sprite := Sprite2D.new()
	var shadow_tex = load("res://assets/tiles/decor_village/house_shadow.png")
	shadow_sprite.texture = shadow_tex
	shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow_sprite.scale = house_scale
	shadow_sprite.position = Vector2(580, 254)
	shadow_sprite.offset = Vector2(0, -170)
	shadow_sprite.z_index = -1
	village.add_child(shadow_sprite)
	
	# B. Farmhouse Sprite with ground Y-sort anchor
	var house_sprite := Sprite2D.new()
	house_sprite.name = "HouseSprite"
	var house_tex = load("res://assets/tiles/decor_village/rural_farmhouse.png")
	house_sprite.texture = house_tex
	house_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	house_sprite.scale = house_scale
	house_sprite.position = house_base_pos # Vector2(580, 250) - 真实地基接触线
	house_sprite.offset = Vector2(0, -177)
	house_sprite.z_index = 0
	house_sprite.y_sort_enabled = false # 铁律一：实体内部严禁开启y_sort，整体按地基250排序
	village.add_child(house_sprite)

	# C. Solid Physics Collision (Farmhouse is 100% solid - cannot be walked through from front, sides, or back!)
	var house_body := StaticBody2D.new()
	house_body.name = "HouseSolidBody"
	house_body.position = Vector2.ZERO
	house_body.collision_layer = 1
	house_body.collision_mask = 0
	
	# Solid house volume (Width: 290 px covering X: 435..725; Height: 180 px covering Y: 72..252)
	# This completely blocks the front, interior, sides, and roof of the house!
	var col_house := CollisionShape2D.new()
	var shape_house := RectangleShape2D.new()
	shape_house.size = Vector2(290, 180)
	col_house.shape = shape_house
	col_house.position = Vector2(580, 162)
	house_body.add_child(col_house)
	
	village.add_child(house_body)

	var door_world_pos := Vector2(580, 250)

	# -------------------------------------------------------------------------
	# 3. POST-AND-RAIL WOODEN FENCE BEHIND THE HOUSE (Stardew Style)
	# -------------------------------------------------------------------------
	# Placed at Y = 110 px directly behind the house walls
	var tex_fence_h = load("res://assets/tiles/decor_village/fence_wood_h.png")
	var tex_wild_flowers = load("res://assets/tiles/decor_nature/wild_flowers.png")
	
	var fence_body := StaticBody2D.new()
	fence_body.name = "NorthFenceBody"
	fence_body.position = Vector2(0, 110) # 铁律一：实体根坐标对齐Y=110，作为全局Y-Sort锚点
	fence_body.collision_layer = 1
	fence_body.collision_mask = 0
	fence_body.y_sort_enabled = false # 铁律一：作为原子实体整体排序
	
	for fx in range(0, 40):
		var fspr := Sprite2D.new()
		fspr.texture = tex_fence_h
		fspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fspr.position = Vector2(fx * 32 + 16, 0)
		fspr.y_sort_enabled = false
		fence_body.add_child(fspr)
		
		# Wild flowers along fence base (地面野花，置于底层)
		if fx % 3 == 1:
			var flwr := Sprite2D.new()
			flwr.texture = tex_wild_flowers
			flwr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			flwr.position = Vector2(fx * 32 + 16, 120)
			flwr.z_index = -1
			village.add_child(flwr)

	# Impassable northern background block (覆盖Y: -200..120，相对fence_body为 -310..10)
	# 铁律三：确保角色向北移动被坚固阻挡在Y >= 135，绝不能越过篱笆或穿入背景
	var bg_block := CollisionShape2D.new()
	var bg_shape := RectangleShape2D.new()
	bg_shape.size = Vector2(1340, 320)
	bg_block.shape = bg_shape
	bg_block.position = Vector2(640, -145) # 底部位于Y=125，阻止角色进入Y<138
	fence_body.add_child(bg_block)

	village.add_child(fence_body)

	# -------------------------------------------------------------------------
	# 4. BAMBOO CLUMPS BEHIND HOUSE (一簇一簇的，有大有小，像素风格，比房子高)
	# -------------------------------------------------------------------------
	var tex_bcl_l = load("res://assets/tiles/decor_nature/bamboo_clump_large.png")
	var tex_bcl_m = load("res://assets/tiles/decor_nature/bamboo_clump_medium.png")
	var tex_bcl_s = load("res://assets/tiles/decor_nature/bamboo_clump_small.png")

	var tex_giant_oak = load("res://assets/tiles/decor_village/tree_giant_oak.png")
	var tex_giant_pine = load("res://assets/tiles/decor_village/tree_giant_pine.png")
	var tex_peach_tree = load("res://assets/tiles/decor_village/tree_peach_blossom.png")
	var tex_stump = load("res://assets/tiles/decor_village/tree_stump.png")
	var tex_bush = load("res://assets/tiles/decor_village/bush_large.png")
	var tex_g_shadow = load("res://assets/tiles/decor_village/giant_tree_shadow.png")
	var tex_b_shadow = load("res://assets/tiles/decor_village/bush_shadow.png")

	var spawn_bamboo_clump = func(base_pos: Vector2, clump_size: int, b_scale: float = 1.0):
		var tex: Texture2D
		var tex_h: float
		match clump_size:
			0: # Large (120x240)
				tex = tex_bcl_l
				tex_h = 240.0
			1: # Medium (90x180)
				tex = tex_bcl_m
				tex_h = 180.0
			_: # 2: Small (60x120)
				tex = tex_bcl_s
				tex_h = 120.0
		var bspr := Sprite2D.new()
		bspr.texture = tex
		bspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bspr.scale = Vector2(b_scale, b_scale)
		bspr.position = base_pos
		bspr.offset = Vector2(0, -tex_h / 2.0)
		bspr.z_index = -1
		village.add_child(bspr)

	# Layer 1: Back row clumps (adds natural depth between gaps)
	var back_bamboo_clumps = [
		{"pos": Vector2(100, 78), "size": 1, "scale": 0.95},
		{"pos": Vector2(210, 74), "size": 0, "scale": 0.98},
		{"pos": Vector2(460, 72), "size": 0, "scale": 1.02},
		{"pos": Vector2(630, 70), "size": 0, "scale": 1.05},
		{"pos": Vector2(880, 74), "size": 0, "scale": 1.00},
		{"pos": Vector2(1060, 76), "size": 1, "scale": 0.96},
		{"pos": Vector2(1190, 72), "size": 0, "scale": 1.02}
	]
	for b in back_bamboo_clumps:
		spawn_bamboo_clump.call(b["pos"], b["size"], b["scale"])

	# Layer 2: Main organic clumps along the fence (一簇一簇的，有大有小)
	var main_bamboo_clumps = [
		# West section
		{"pos": Vector2(55, 96), "size": 0, "scale": 1.0},
		{"pos": Vector2(145, 102), "size": 2, "scale": 1.0},
		{"pos": Vector2(175, 94), "size": 1, "scale": 1.0},
		{"pos": Vector2(265, 92), "size": 0, "scale": 1.02},
		{"pos": Vector2(325, 100), "size": 2, "scale": 0.95},
		# Left of house (nestled tall pine is at 370)
		{"pos": Vector2(420, 94), "size": 1, "scale": 1.0},
		# Behind House (Roof apex is at X=580, Y=66. Large clumps tower to Y = -140 px!)
		{"pos": Vector2(495, 84), "size": 0, "scale": 1.05},
		{"pos": Vector2(555, 92), "size": 1, "scale": 0.95},
		{"pos": Vector2(615, 84), "size": 0, "scale": 1.05},
		{"pos": Vector2(675, 90), "size": 1, "scale": 1.0},
		{"pos": Vector2(725, 100), "size": 2, "scale": 1.0},
		# Right of house (nestled oak is at 790)
		{"pos": Vector2(845, 88), "size": 0, "scale": 1.0},
		{"pos": Vector2(915, 102), "size": 2, "scale": 0.95},
		{"pos": Vector2(965, 92), "size": 1, "scale": 1.0},
		{"pos": Vector2(1025, 86), "size": 0, "scale": 1.05},
		{"pos": Vector2(1110, 100), "size": 2, "scale": 1.0},
		{"pos": Vector2(1155, 92), "size": 1, "scale": 1.0},
		{"pos": Vector2(1230, 86), "size": 0, "scale": 1.02}
	]
	for m in main_bamboo_clumps:
		spawn_bamboo_clump.call(m["pos"], m["size"], m["scale"])

	var all_tree_positions: Array[Vector2] = []

	# Helper: spawn Stardew-Scale Tree (tree_type: 0 = Oak, 1 = Pine, 2 = Peach Blossom)
	var spawn_stardew_tree = func(base_pos: Vector2, tree_type: int, is_boundary: bool = false):
		all_tree_positions.append(base_pos)
		var tex: Texture2D
		var spr_scale: Vector2
		var spr_offset_y: float
		var trunk_w: float
		var trunk_h: float
		var can_w: float
		var can_h: float
		
		match tree_type:
			0: # Oak
				tex = tex_giant_oak
				spr_scale = Vector2(1.25, 1.25)
				spr_offset_y = -72.0
				trunk_w = 28.0
				trunk_h = 44.0
				can_w = 110.0
				can_h = 110.0
			1: # Pine
				tex = tex_giant_pine
				spr_scale = Vector2(1.28, 1.28)
				spr_offset_y = -72.0
				trunk_w = 22.0
				trunk_h = 44.0
				can_w = 76.0
				can_h = 120.0
			_: # 2: Peach Blossom Tree
				tex = tex_peach_tree
				spr_scale = Vector2(1.25, 1.25)
				spr_offset_y = -72.0
				trunk_w = 26.0
				trunk_h = 42.0
				can_w = 110.0
				can_h = 110.0
		
		# Shadow (Z-Index: -1)
		var ts := Sprite2D.new()
		ts.texture = tex_g_shadow
		ts.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ts.scale = spr_scale
		ts.position = base_pos + Vector2(0, 4)
		ts.z_index = -1
		village.add_child(ts)
		
		# Tree Body with Y-Sort anchored at ground baseline
		var body := StaticBody2D.new()
		body.name = "Tree_%d_%d" % [int(base_pos.x), int(base_pos.y)]
		body.position = base_pos
		body.collision_layer = 1
		body.collision_mask = 0
		body.y_sort_enabled = false # 铁律一：实体内部严禁开启y_sort，必须以树干根基全局Y整体排序
		body.set_meta("health", 5)
		body.set_meta("max_health", 5)
		body.set_meta("is_boundary", is_boundary)
		body.set_meta("tree_type", tree_type)
		
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = spr_scale
		spr.position = Vector2(0, spr_offset_y * spr_scale.y)
		body.add_child(spr)
		
		# Solid trunk collision
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(trunk_w, trunk_h)
		col.shape = shape
		col.position = Vector2(0, -trunk_h / 2.0)
		body.add_child(col)
		
		# Canopy Occlusion Area2D
		var area := Area2D.new()
		area.collision_layer = 0
		area.collision_mask = 1
		var a_col := CollisionShape2D.new()
		var a_shape := RectangleShape2D.new()
		a_shape.size = Vector2(can_w, can_h)
		a_col.position = Vector2(0, -110.0)
		a_col.shape = a_shape
		area.add_child(a_col)
		
		area.body_entered.connect(func(body_node):
			if body_node is CharacterBody2D:
				if spr.has_meta("fade_tween"):
					var prev_tw = spr.get_meta("fade_tween")
					if prev_tw and is_instance_valid(prev_tw):
						prev_tw.kill()
				var tw = body.create_tween()
				spr.set_meta("fade_tween", tw)
				tw.tween_property(spr, "modulate:a", 0.45, 0.2)
		)
		area.body_exited.connect(func(body_node):
			if body_node is CharacterBody2D:
				if spr.has_meta("fade_tween"):
					var prev_tw = spr.get_meta("fade_tween")
					if prev_tw and is_instance_valid(prev_tw):
						prev_tw.kill()
				var tw = body.create_tween()
				spr.set_meta("fade_tween", tw)
				tw.tween_property(spr, "modulate:a", 1.0, 0.2)
		)
		body.add_child(area)
		body.add_to_group("farm_trees")
		body.set_meta("shadow", ts)
		village.add_child(body)

	# Helper: spawn tree stump
	var spawn_stump = func(pos: Vector2):
		var body := StaticBody2D.new()
		body.position = pos
		body.collision_layer = 1
		body.collision_mask = 0
		body.y_sort_enabled = false # 铁律一：作为原子实体整体排序
		
		var spr := Sprite2D.new()
		spr.texture = tex_stump
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.85, 0.85)
		body.add_child(spr)
		
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(34, 18)
		col.shape = shape
		col.position = Vector2(0, 6)
		body.add_child(col)
		body.add_to_group("farm_stumps")
		village.add_child(body)

	# Helper: spawn large bush
	var spawn_bush = func(pos: Vector2):
		var bs := Sprite2D.new()
		bs.texture = tex_b_shadow
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bs.position = pos + Vector2(0, 16)
		bs.z_index = -1
		village.add_child(bs)
		
		var body := StaticBody2D.new()
		body.position = pos
		body.collision_layer = 1
		body.collision_mask = 0
		body.y_sort_enabled = false # 铁律一：作为原子实体整体排序
		
		var spr := Sprite2D.new()
		spr.texture = tex_bush
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		body.add_child(spr)
		
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(44, 20)
		col.shape = shape
		col.position = Vector2(0, 8)
		body.add_child(col)
		body.add_to_group("farm_bushes")
		body.set_meta("shadow", bs)
		village.add_child(body)

	# A. Exactly 2 trees nestled in the bamboo behind the fence ("然后有一两颗树"):
	spawn_stardew_tree.call(Vector2(370, 60), 1, true) # Tall pine tree (boundary)
	spawn_stardew_tree.call(Vector2(790, 60), 0, true) # Ancient oak tree (boundary)

	# B. Trees framing the Farmhouse
	spawn_stardew_tree.call(Vector2(400, 250), 1, false) # Left pine
	# (Note: Right peach blossom tree at (760, 250) is permanently REMOVED to keep mailbox and shipping bin 100% visible and unoccluded!)

	# -------------------------------------------------------------------------
	# 5. BOUNDARY FORESTS ("最边界就是这的树木林")
	# -------------------------------------------------------------------------
	# A. West Border (Dense continuous forest wall from top to bottom)
	var west_tree_ys = [
		140, 260, 380, 500, 620, 740, 860, 980, 
		1100, 1220, 1340, 1460, 1580, 1700, 1820, 1940
	]
	for idx in range(west_tree_ys.size()):
		var wy = west_tree_ys[idx]
		var wx = 55 + (idx % 2) * 35
		var t_type = idx % 3 # Alternates oak, pine, peach blossom
		spawn_stardew_tree.call(Vector2(wx, wy), t_type, true)
		if idx % 3 == 1:
			spawn_bush.call(Vector2(wx + 28, wy + 20))

	# B. East Border (Dense forest wall, leaving open road at Y = 250..310)
	# 铁律四：东侧边界绝不允许出现任何竖直木篱笆，全部由纯自然树木与灌木封闭
	spawn_stardew_tree.call(Vector2(1230, 80), 1, true)
	spawn_stardew_tree.call(Vector2(1240, 180), 0, true) # Oak framing top of road
	
	# Below the road:
	spawn_stardew_tree.call(Vector2(1235, 370), 2, true) # Peach blossom tree framing bottom of road
	spawn_bush.call(Vector2(1220, 410))
	
	var east_tree_ys = [
		460, 580, 700, 820, 940, 1060, 1180, 1300, 
		1420, 1540, 1660, 1780, 1900, 1980
	]
	for idx in range(east_tree_ys.size()):
		var ey = east_tree_ys[idx]
		var ex = 1225 - (idx % 2) * 30
		var t_type = (idx + 1) % 3
		spawn_stardew_tree.call(Vector2(ex, ey), t_type, true)
		if idx % 2 == 0:
			spawn_bush.call(Vector2(ex - 25, ey + 20))

	# C. South Border (Dense forest wall across the entire bottom boundary)
	# Prominently featuring pink peach blossom trees (古文村桃园), oaks, and pines!
	for sx in range(1, 39, 2):
		var tree_x = sx * 32 + 16
		var tree_y = 2000 + (sx % 3) * 14
		var t_type = (sx % 3) # 0 = Oak, 1 = Pine, 2 = Peach Blossom
		spawn_stardew_tree.call(Vector2(tree_x, tree_y), t_type, true)
		if sx % 4 == 1:
			spawn_bush.call(Vector2(tree_x + 16, tree_y - 20))

	# -------------------------------------------------------------------------
	# 6. WASTELAND TREES ("前面都是荒地和树木")
	# -------------------------------------------------------------------------
	# Standing full trees naturally scattered inside the 7/8th wasteland field
	var wasteland_tree_coords = [
		{"pos": Vector2(340, 390), "type": 0}, # Oak
		{"pos": Vector2(690, 530), "type": 2}, # Peach Blossom (moved south away from house courtyard)
		{"pos": Vector2(960, 440), "type": 1}, # Pine
		{"pos": Vector2(250, 580), "type": 2}, # Peach Blossom
		{"pos": Vector2(530, 560), "type": 0}, # Oak
		{"pos": Vector2(840, 600), "type": 1}, # Pine
		{"pos": Vector2(380, 760), "type": 1}, # Pine
		{"pos": Vector2(680, 740), "type": 2}, # Peach Blossom
		{"pos": Vector2(980, 780), "type": 0}, # Oak
		{"pos": Vector2(280, 950), "type": 0}, # Oak
		{"pos": Vector2(580, 930), "type": 1}, # Pine
		{"pos": Vector2(880, 960), "type": 2}, # Peach Blossom
		{"pos": Vector2(400, 1140), "type": 2},# Peach Blossom
		{"pos": Vector2(740, 1120), "type": 0},# Oak
		{"pos": Vector2(970, 1170), "type": 1},# Pine
		{"pos": Vector2(300, 1340), "type": 1},# Pine
		{"pos": Vector2(620, 1360), "type": 2},# Peach Blossom
		{"pos": Vector2(860, 1330), "type": 0},# Oak
		{"pos": Vector2(460, 1530), "type": 0},# Oak
		{"pos": Vector2(780, 1510), "type": 1},# Pine
		{"pos": Vector2(990, 1550), "type": 2},# Peach Blossom
		{"pos": Vector2(340, 1720), "type": 2},# Peach Blossom
		{"pos": Vector2(650, 1700), "type": 0},# Oak
		{"pos": Vector2(880, 1740), "type": 1},# Pine
		{"pos": Vector2(520, 1870), "type": 2} # Peach Blossom
	]
	for wt in wasteland_tree_coords:
		spawn_stardew_tree.call(wt["pos"], wt["type"], false)

	# -------------------------------------------------------------------------
	# 7. EAST OPEN ROAD (NO GATE! NO VERTICAL FENCES! PURE NATURAL ROAD)
	# -------------------------------------------------------------------------
	# 铁律四：东侧出路完全敞开自然，两侧由自然树林环抱，无任何栅栏障碍

	# -------------------------------------------------------------------------
	# 8. COURTYARD PROPS (已彻底清除突兀物件：水井、石磨、独轮车、晾晒架均已移除)
	# -------------------------------------------------------------------------

	# -------------------------------------------------------------------------
	# 9. 7/8 WASTELAND CLUTTER: BOULDERS, ROCKS, STUMPS, LOGS, BUSHES, WEEDS
	# -------------------------------------------------------------------------
	# 铁律五：杂物安全避让树木，严禁在站立大树树冠下生成穿插石桩
	var is_near_tree = func(pos: Vector2, min_dist: float = 72.0) -> bool:
		for tp in all_tree_positions:
			if pos.distance_to(tp) < min_dist:
				return true
		return false

	# A. Large Boulders (2x2 tiles)
	var boulder_positions = [
		Vector2(460, 480), Vector2(810, 500), Vector2(300, 690),
		Vector2(640, 710), Vector2(890, 830), Vector2(490, 890),
		Vector2(730, 1020), Vector2(350, 1220), Vector2(610, 1260),
		Vector2(850, 1420), Vector2(440, 1610), Vector2(760, 1650),
		Vector2(570, 1800), Vector2(380, 1920), Vector2(810, 1890)
	]
	var boulder_tex = load("res://assets/tiles/terrain_farm/boulder_large.png")
	for b_world in boulder_positions:
		if is_near_tree.call(b_world):
			continue
		var b_shad := Sprite2D.new()
		b_shad.texture = tex_b_shadow
		b_shad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b_shad.position = b_world + Vector2(0, 12)
		b_shad.scale = Vector2(0.9, 0.9)
		b_shad.z_index = -1
		village.add_child(b_shad)
		
		var b_body := StaticBody2D.new()
		b_body.position = b_world
		b_body.collision_layer = 1
		b_body.collision_mask = 0
		b_body.y_sort_enabled = false # 铁律一：原子整体排序
		var b_spr := Sprite2D.new()
		b_spr.texture = boulder_tex
		b_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b_body.add_child(b_spr)
		var b_col := CollisionShape2D.new()
		var b_shape := CircleShape2D.new()
		b_shape.radius = 18.0
		b_col.shape = b_shape
		b_body.add_child(b_col)
		b_body.add_to_group("farm_boulders")
		b_body.set_meta("shadow", b_shad)
		b_body.set_meta("health", 3)
		village.add_child(b_body)

	# B. Tree Stumps
	var stump_positions = [
		Vector2(310, 360), Vector2(830, 370), Vector2(470, 510),
		Vector2(770, 540), Vector2(350, 710), Vector2(870, 740),
		Vector2(610, 860), Vector2(440, 1010), Vector2(780, 1050),
		Vector2(320, 1280), Vector2(870, 1250), Vector2(510, 1440),
		Vector2(720, 1470), Vector2(390, 1640), Vector2(860, 1670),
		Vector2(600, 1830), Vector2(460, 1960), Vector2(740, 1940)
	]
	for spos in stump_positions:
		if is_near_tree.call(spos):
			continue
		spawn_stump.call(spos)

	# C. Bushes
	var bush_positions = [
		Vector2(250, 340), Vector2(910, 350), Vector2(410, 460),
		Vector2(710, 490), Vector2(270, 660), Vector2(970, 690),
		Vector2(520, 820), Vector2(780, 850), Vector2(370, 980),
		Vector2(670, 1040), Vector2(910, 1070), Vector2(260, 1200),
		Vector2(580, 1220), Vector2(820, 1240), Vector2(480, 1390),
		Vector2(740, 1410), Vector2(360, 1570), Vector2(920, 1590),
		Vector2(550, 1750), Vector2(800, 1780), Vector2(390, 1890)
	]
	for bpos in bush_positions:
		spawn_bush.call(bpos)

	# D. Field Rocks
	var rock_positions = [
		Vector2(450, 340), Vector2(670, 350), Vector2(850, 360),
		Vector2(340, 460), Vector2(550, 450), Vector2(750, 470), Vector2(950, 460),
		Vector2(260, 560), Vector2(480, 590), Vector2(660, 570), Vector2(830, 580),
		Vector2(370, 680), Vector2(580, 700), Vector2(770, 710), Vector2(910, 690),
		Vector2(280, 810), Vector2(460, 840), Vector2(700, 820), Vector2(860, 850),
		Vector2(400, 950), Vector2(610, 970), Vector2(810, 960), Vector2(970, 940),
		Vector2(520, 1070), Vector2(630, 1100), Vector2(350, 1150), Vector2(740, 1180),
		Vector2(480, 1290), Vector2(650, 1310), Vector2(830, 1300),
		Vector2(310, 1420), Vector2(530, 1450), Vector2(710, 1430), Vector2(920, 1460),
		Vector2(390, 1570), Vector2(610, 1590), Vector2(820, 1580),
		Vector2(280, 1690), Vector2(490, 1720), Vector2(730, 1700), Vector2(940, 1730),
		Vector2(410, 1830), Vector2(670, 1850), Vector2(850, 1840),
		Vector2(320, 1940), Vector2(590, 1970), Vector2(780, 1950)
	]
	var rock_tex = load("res://assets/tiles/terrain_farm/field_rock.png")
	var rock_shadow_tex = load("res://assets/tiles/terrain_farm/rock_shadow.png")
	for r_world in rock_positions:
		if is_near_tree.call(r_world):
			continue
		var r_shad := Sprite2D.new()
		r_shad.texture = rock_shadow_tex
		r_shad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r_shad.position = r_world + Vector2(2, 6)
		r_shad.z_index = -1
		village.add_child(r_shad)
		
		var rock := StaticBody2D.new()
		rock.position = r_world
		rock.collision_layer = 1
		rock.collision_mask = 0
		rock.y_sort_enabled = false # 铁律一：原子整体排序
		var r_spr := Sprite2D.new()
		r_spr.texture = rock_tex
		r_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rock.add_child(r_spr)
		var r_col := CollisionShape2D.new()
		var r_shape := CircleShape2D.new()
		r_shape.radius = 11.0
		r_col.shape = r_shape
		rock.add_child(r_col)
		rock.add_to_group("farm_rocks")
		rock.set_meta("shadow", r_shad)
		village.add_child(rock)

	# E. Fallen Logs
	var log_positions = [
		Vector2(500, 350), Vector2(720, 340), Vector2(380, 470),
		Vector2(620, 480), Vector2(870, 490), Vector2(300, 610),
		Vector2(530, 630), Vector2(720, 640), Vector2(900, 630),
		Vector2(420, 750), Vector2(650, 770), Vector2(840, 760),
		Vector2(310, 890), Vector2(550, 910), Vector2(760, 890),
		Vector2(470, 1020), Vector2(690, 1040), Vector2(890, 1030),
		Vector2(370, 1160), Vector2(570, 1180), Vector2(770, 1170),
		Vector2(440, 1310), Vector2(680, 1330), Vector2(910, 1320),
		Vector2(330, 1460), Vector2(580, 1480), Vector2(790, 1470),
		Vector2(460, 1610), Vector2(700, 1630), Vector2(920, 1620),
		Vector2(360, 1760), Vector2(590, 1780), Vector2(810, 1770),
		Vector2(480, 1910), Vector2(720, 1930)
	]
	var log_tex = load("res://assets/tiles/terrain_farm/fallen_log.png")
	var log_shadow_tex = load("res://assets/tiles/terrain_farm/log_shadow.png")
	for l_world in log_positions:
		if is_near_tree.call(l_world):
			continue
		var l_shad := Sprite2D.new()
		l_shad.texture = log_shadow_tex
		l_shad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		l_shad.position = l_world + Vector2(2, 5)
		l_shad.z_index = -1
		village.add_child(l_shad)
		
		var log_body := StaticBody2D.new()
		log_body.position = l_world
		log_body.collision_layer = 1
		log_body.collision_mask = 0
		log_body.y_sort_enabled = false # 铁律一：原子整体排序
		var l_spr := Sprite2D.new()
		l_spr.texture = log_tex
		l_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		log_body.add_child(l_spr)
		var l_col := CollisionShape2D.new()
		var l_shape := RectangleShape2D.new()
		l_shape.size = Vector2(24, 14)
		l_col.shape = l_shape
		log_body.add_child(l_col)
		log_body.add_to_group("farm_logs")
		log_body.set_meta("shadow", l_shad)
		village.add_child(log_body)

	# F. Wild Weeds and Flower Tufts
	var tex_weed_tall = load("res://assets/tiles/terrain_farm/wild_tall_grass.png")
	var tex_weed_patch = load("res://assets/tiles/terrain_farm/wild_weed_patch.png")
	var tex_weed_clump = load("res://assets/tiles/terrain_farm/weed_clump.png")
	var tex_weed_flower = load("res://assets/tiles/terrain_farm/wild_flower_weed.png")
	var weed_textures = [tex_weed_tall, tex_weed_patch, tex_weed_clump, tex_weed_flower]
	
	# Generate grid-based organic weeds throughout the 7/8th wasteland (Y: 280..1980)
	var rng = RandomNumberGenerator.new()
	rng.seed = 2026
	for wy in range(9, 62):
		for wx in range(3, 38):
			# Skip immediate house door clearing
			if wx >= 16 and wx <= 21 and wy <= 10:
				continue
			# Skip east road
			if wx >= 23 and wy >= 7 and wy <= 9:
				continue
			if rng.randf() < 0.28:
				var wpos = Vector2(wx * 32 + rng.randf_range(4, 28), wy * 32 + rng.randf_range(4, 28))
				var wspr := Sprite2D.new()
				wspr.texture = weed_textures[rng.randi() % weed_textures.size()]
				wspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				wspr.position = wpos
				wspr.z_index = -1
				wspr.add_to_group("farm_weeds")
				village.add_child(wspr)

	# -------------------------------------------------------------------------
	# 2.5 屋旁交互设施：邮筒 (Mailbox) 与 出货大木桶 (ShippingBin)
	# -------------------------------------------------------------------------
	var mailbox = MailboxScript.new()
	mailbox.position = Vector2(745, 248)
	village.add_child(mailbox)

	var shipping_bin = ShippingBinScript.new()
	shipping_bin.position = Vector2(810, 248)
	village.add_child(shipping_bin)

	print("Starting farmyard created: 1/8th House & Bamboo, 7/8th Vast Wasteland with Peach Blossom Forest Boundaries.")
	return {
		"door_pos": door_world_pos,
		"road_exit_pos": Vector2(1250, 275),
		"mailbox": mailbox,
		"shipping_bin": shipping_bin,
		"mailbox_pos": Vector2(745, 248),
		"shipping_bin_pos": Vector2(810, 248)
	}
