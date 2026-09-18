class_name StartingFarmBuilder
extends RefCounted

const MailboxScript = preload("res://scenes/environment/props/mailbox.gd")
const ShippingBinScript = preload("res://scenes/environment/props/shipping_bin.gd")

# =============================================================================
# Stardew Valley Standard Farm Map (星露谷标准农场 - 64x52 瓦片, 2048x1664 px)
# - 忠实复刻星露谷原版标准农场开局全景地貌：
#   1. 北部岩壁与矿洞山穴 (x: 27, y: 4) 以及通往后山小径 (x: 31..33, y: 0..4)
#   2. 西北角先祖神龛圣地 (Grandpa's Shrine, x: 4, y: 5)
#   3. 温室废墟遗址 (Greenhouse Ruin, x: 22, y: 10)
#   4. 东北角自家庭院农舍 (Rural Farmhouse, x: 50, y: 11) + 出货木桶 + 邮箱 + 宠物水盆
#   5. 南部大池塘 (x: 26..37, y: 40..47) 与东部小池塘 (x: 56..61, y: 22..27)
#   6. 三大出入口：北向后山、东向鹈鹕镇主路 (x: 60..63, y: 15..17)、南向玛妮森林 (x: 31..33, y: 48..51)
#   7. 4大开局茂密杂草花丛区，以及点缀全图的硬木树桩、巨岩、枯木、小碎石与枯枝
#   8. 100% 纯正 16-bit 像素艺术质感树木 (Oak 橡树、Maple 枫树、Pine 松树、Peach 报春桃树)
# =============================================================================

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
	
	const MAP_COLS = 64
	const MAP_ROWS = 52 # 2048 x 1664 px
	
	# -------------------------------------------------------------------------
	# 1. 地貌底图层 (GROUND LAYER)
	# -------------------------------------------------------------------------
	# A. 广大开阔的沃土泥地 (Terrain 1: Dirt) 覆盖全图基础
	var all_cells: Array[Vector2i] = []
	for y in range(MAP_ROWS):
		for x in range(MAP_COLS):
			all_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(all_cells, 0, 1)

	# B. 北部连绵悬崖峭壁岩壁 (Terrain 6: Cliff, rows 0..4)
	var cliff_cells: Array[Vector2i] = []
	for y in range(0, 5):
		for x in range(MAP_COLS):
			if (x >= 31 and x <= 33):
				continue
			if (x == 27 and y == 4):
				continue
			cliff_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(cliff_cells, 0, 6)

	# C. 北向通往后山/木匠罗宾家的小径 (Terrain 1: Dirt)
	var north_path_cells: Array[Vector2i] = []
	for y in range(0, 6):
		for x in range(31, 34):
			north_path_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(north_path_cells, 0, 1)

	# D. 西北角“先祖青石神龛”草地高台 (x: 1..7, y: 2..7)
	var shrine_lawn: Array[Vector2i] = []
	for y in range(2, 8):
		for x in range(1, 8):
			shrine_lawn.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(shrine_lawn, 0, 0) # Terrain 0: Grass

	# E. 东北角自家庭院草坪 (x: 44..59, y: 5..15)
	var house_lawn: Array[Vector2i] = []
	for y in range(5, 16):
		for x in range(44, 60):
			house_lawn.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(house_lawn, 0, 0)

	# F. 农舍门前石板地坪与台阶 (x: 47..54, y: 12..14)
	var porch_stones: Array[Vector2i] = []
	for y in range(12, 15):
		for x in range(47, 55):
			porch_stones.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(porch_stones, 0, 3) # Terrain 3: Stone

	# G. 宠物水盆石基 (x: 42..44, y: 6..8)
	var pet_stones: Array[Vector2i] = []
	for y in range(6, 9):
		for x in range(42, 45):
			pet_stones.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(pet_stones, 0, 3)

	# H & I. 南部大池塘与东部小池塘采用高精度像素精灵渲染与物理阻挡，保持底层泥地过渡自然

	# J. 城镇主出入口平原大道 (x: 59..63, y: 15..17)
	var east_path_cells: Array[Vector2i] = []
	for y in range(15, 18):
		for x in range(59, 64):
			east_path_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(east_path_cells, 0, 1)

	# K. 南向通往玛妮牧场的小路 (x: 31..33, y: 48..51)
	var south_path_cells: Array[Vector2i] = []
	for y in range(48, 52):
		for x in range(31, 34):
			south_path_cells.append(Vector2i(x, y))
	ground.set_cells_terrain_connect(south_path_cells, 0, 1)

	# -------------------------------------------------------------------------
	# 2. 农舍主体与庭院互动设施 (保持原版乡村住宅风格)
	# -------------------------------------------------------------------------
	var house_base_pos := Vector2(1600, 350)
	var house_scale := Vector2(0.52, 0.52)
	
	var shadow_sprite := Sprite2D.new()
	var shadow_tex = load("res://assets/tiles/decor_village/house_shadow.png")
	shadow_sprite.texture = shadow_tex
	shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow_sprite.scale = house_scale
	shadow_sprite.position = Vector2(1600, 354)
	shadow_sprite.offset = Vector2(0, -170)
	shadow_sprite.z_index = -1
	village.add_child(shadow_sprite)
	
	var house_sprite := Sprite2D.new()
	house_sprite.name = "HouseSprite"
	var house_tex = load("res://assets/tiles/decor_village/rural_farmhouse.png")
	house_sprite.texture = house_tex
	house_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	house_sprite.scale = house_scale
	house_sprite.position = house_base_pos
	house_sprite.offset = Vector2(0, -177)
	house_sprite.z_index = 0
	house_sprite.y_sort_enabled = false
	village.add_child(house_sprite)

	var house_body := StaticBody2D.new()
	house_body.name = "HouseSolidBody"
	house_body.position = Vector2.ZERO
	house_body.collision_layer = 1
	house_body.collision_mask = 0
	var col_house := CollisionShape2D.new()
	var shape_house := RectangleShape2D.new()
	shape_house.size = Vector2(290, 180)
	col_house.shape = shape_house
	col_house.position = Vector2(1600, 262)
	house_body.add_child(col_house)
	village.add_child(house_body)

	var door_world_pos := Vector2(1600, 420)

	var mailbox = MailboxScript.new()
	mailbox.position = Vector2(1740, 420)
	village.add_child(mailbox)

	var shipping_bin = ShippingBinScript.new()
	shipping_bin.position = Vector2(1820, 420)
	village.add_child(shipping_bin)

	# -------------------------------------------------------------------------
	# 3. 温室废墟 (Greenhouse Ruin, x: 22, y: 10 -> Vector2(704, 320))
	# -------------------------------------------------------------------------
	var gh_body := StaticBody2D.new()
	gh_body.name = "GreenhouseRuinBody"
	gh_body.position = Vector2(704, 320)
	gh_body.collision_layer = 1
	gh_body.collision_mask = 0
	
	var gh_spr := Sprite2D.new()
	var gh_tex = load("res://assets/tiles/decor_village/stardew_greenhouse_ruin.png")
	gh_spr.texture = gh_tex
	gh_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gh_spr.position = Vector2(0, -20)
	gh_body.add_child(gh_spr)
	
	var gh_col := CollisionShape2D.new()
	var gh_shape := RectangleShape2D.new()
	gh_shape.size = Vector2(160, 130)
	gh_col.shape = gh_shape
	gh_col.position = Vector2(0, -20)
	gh_body.add_child(gh_col)
	village.add_child(gh_body)

	# -------------------------------------------------------------------------
	# 4. 北部岩壁山洞入口 (Cave Entrance, x: 27, y: 4 -> Vector2(864, 128))
	# -------------------------------------------------------------------------
	var cave_body := StaticBody2D.new()
	cave_body.name = "NorthCaveEntrance"
	cave_body.position = Vector2(864, 128)
	cave_body.collision_layer = 1
	cave_body.collision_mask = 0
	
	var cave_dark := ColorRect.new()
	cave_dark.color = Color(0.05, 0.03, 0.02, 1.0)
	cave_dark.size = Vector2(40, 36)
	cave_dark.position = Vector2(-20, -18)
	cave_dark.z_index = -1
	cave_body.add_child(cave_dark)
	
	var c_col1 := CollisionShape2D.new()
	var c_sh1 := RectangleShape2D.new()
	c_sh1.size = Vector2(16, 40)
	c_col1.shape = c_sh1
	c_col1.position = Vector2(-24, -2)
	cave_body.add_child(c_col1)
	
	var c_col2 := CollisionShape2D.new()
	var c_sh2 := RectangleShape2D.new()
	c_sh2.size = Vector2(16, 40)
	c_col2.shape = c_sh2
	c_col2.position = Vector2(24, -2)
	cave_body.add_child(c_col2)
	village.add_child(cave_body)

	# -------------------------------------------------------------------------
	# 5. 西北角先祖青石神龛 (Grandpa's Shrine, x: 4, y: 5 -> Vector2(128, 160))
	# -------------------------------------------------------------------------
	var shrine_body := StaticBody2D.new()
	shrine_body.name = "AncestralShrine"
	shrine_body.position = Vector2(128, 160)
	shrine_body.collision_layer = 1
	shrine_body.collision_mask = 0
	
	var shrine_spr := Sprite2D.new()
	shrine_spr.texture = load("res://assets/tiles/terrain_farm/boulder_large_moss.png")
	shrine_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shrine_spr.scale = Vector2(1.0, 1.0)
	shrine_spr.position = Vector2(0, -10)
	shrine_body.add_child(shrine_spr)
	
	var s_col := CollisionShape2D.new()
	var s_shape := RectangleShape2D.new()
	s_shape.size = Vector2(48, 48)
	s_col.shape = s_shape
	shrine_body.add_child(s_col)
	village.add_child(shrine_body)

	# -------------------------------------------------------------------------
	# 6. 南部大池塘与东部小池塘精灵与物理水体阻挡
	# -------------------------------------------------------------------------
	# A. 南部大池塘 (Vector2(1008, 1392))
	var south_pond_body := StaticBody2D.new()
	south_pond_body.name = "SouthBigPondBody"
	south_pond_body.position = Vector2(1008, 1392)
	south_pond_body.collision_layer = 1
	south_pond_body.collision_mask = 0
	
	var bp_spr := Sprite2D.new()
	bp_spr.texture = load("res://assets/tiles/decor_village/stardew_big_pond.png")
	bp_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bp_spr.z_index = -2
	south_pond_body.add_child(bp_spr)
	
	var bp_col := CollisionShape2D.new()
	var bp_shape := RectangleShape2D.new()
	bp_shape.size = Vector2(330, 210)
	bp_col.shape = bp_shape
	south_pond_body.add_child(bp_col)
	village.add_child(south_pond_body)

	# B. 东部小池塘 (Vector2(1872, 784))
	var east_pond_body := StaticBody2D.new()
	east_pond_body.name = "EastSmallPondBody"
	east_pond_body.position = Vector2(1872, 784)
	east_pond_body.collision_layer = 1
	east_pond_body.collision_mask = 0
	
	var ep_spr := Sprite2D.new()
	ep_spr.texture = load("res://assets/tiles/decor_village/stardew_small_pond.png")
	ep_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ep_spr.z_index = -2
	east_pond_body.add_child(ep_spr)
	
	var ep_col := CollisionShape2D.new()
	var ep_shape := RectangleShape2D.new()
	ep_shape.size = Vector2(150, 140)
	ep_col.shape = ep_shape
	east_pond_body.add_child(ep_col)
	village.add_child(east_pond_body)

	# -------------------------------------------------------------------------
	# 7. 像素树木生成系统 (融合星露谷野生松/橡树 + 经典像素大树: 银杏 Ginkgo, 苍绿圆冠 Round, 丹枫 Red Maple, 桃花 Peach)
	# -------------------------------------------------------------------------
	var tex_oak = load("res://assets/tiles/decor_village/tree_stardew_oak.png")
	var tex_maple = load("res://assets/tiles/decor_village/tree_stardew_maple.png")
	var tex_pine = load("res://assets/tiles/decor_village/tree_stardew_pine.png")
	var tex_round = load("res://assets/tiles/decor_village/tree_stardew_round.png")
	var tex_ginkgo = load("res://assets/tiles/decor_village/tree_stardew_ginkgo.png")
	var tex_red_maple = load("res://assets/tiles/decor_village/tree_stardew_red_maple.png")
	var tex_refined_peach = load("res://assets/tiles/decor_village/tree_stardew_refined_peach.png")
	var tex_tree_shadow = load("res://assets/tiles/decor_village/giant_tree_shadow.png")

	var spawn_tree = func(pos: Vector2, tree_type: int):
		var tex: Texture2D
		match tree_type:
			0: tex = tex_oak
			1: tex = tex_round          # 经典像素苍绿圆冠树 (之前生成)
			2: tex = tex_pine           # 星露谷松树
			3: tex = tex_ginkgo         # 经典像素金黄银杏 (之前生成)
			4: tex = tex_red_maple      # 经典像素红枫 (之前生成)
			5: tex = tex_refined_peach  # 经典像素粉桃 (之前生成)
			6: tex = tex_maple          # 星露谷高枫树
			_: tex = tex_round
		
		# 阴影
		var ts := Sprite2D.new()
		ts.texture = tex_tree_shadow
		ts.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ts.position = pos + Vector2(0, 4)
		ts.scale = Vector2(1.15, 1.15) if (tree_type == 1 or tree_type == 3 or tree_type == 4 or tree_type == 5) else Vector2(1.0, 1.0)
		ts.z_index = -1
		village.add_child(ts)
		
		# 实体
		var body := StaticBody2D.new()
		body.name = "Tree_%d_%d" % [int(pos.x), int(pos.y)]
		body.position = pos
		body.collision_layer = 1
		body.collision_mask = 0
		body.y_sort_enabled = false
		body.set_meta("health", 5)
		body.set_meta("max_health", 5)
		body.set_meta("tree_type", tree_type)
		
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var spr_h = tex.get_height() if tex else 150.0
		spr.position = Vector2(0, -spr_h / 2.0)
		body.add_child(spr)
		
		# 树干底部物理碰撞
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28, 20)
		col.shape = shape
		col.position = Vector2(0, -10)
		body.add_child(col)
		
		# 遮挡半透感应区 (适应各种树冠宽度)
		var area := Area2D.new()
		area.collision_layer = 0
		area.collision_mask = 1
		var a_col := CollisionShape2D.new()
		var a_shape := RectangleShape2D.new()
		var canopy_w = 110.0 if (tree_type == 1 or tree_type == 3 or tree_type == 4 or tree_type == 5) else 75.0
		a_shape.size = Vector2(canopy_w, 115.0)
		a_col.shape = a_shape
		a_col.position = Vector2(0, -85)
		area.add_child(a_col)
		
		area.body_entered.connect(func(b):
			if b is CharacterBody2D:
				var tw = body.create_tween()
				tw.tween_property(spr, "modulate:a", 0.45, 0.2)
		)
		area.body_exited.connect(func(b):
			if b is CharacterBody2D:
				var tw = body.create_tween()
				tw.tween_property(spr, "modulate:a", 1.0, 0.2)
		)
		body.add_child(area)
		body.add_to_group("farm_trees")
		body.set_meta("shadow", ts)
		village.add_child(body)

	# 树木分布：融合原版星露谷野生树与之前生成的经典像素树
	var tree_layout = [
		# 神龛周边护卫树林 (经典金黄银杏 + 报春粉桃 + 苍绿圆冠)
		{"pos": Vector2(64, 180), "type": 5},  # 经典粉桃
		{"pos": Vector2(220, 140), "type": 3},  # 经典银杏
		{"pos": Vector2(100, 270), "type": 1},  # 经典圆冠
		
		# 北部崖脚与矿洞两侧
		{"pos": Vector2(520, 160), "type": 1},  # 经典圆冠
		{"pos": Vector2(760, 150), "type": 2},  # 松树
		{"pos": Vector2(980, 160), "type": 3},  # 经典银杏
		{"pos": Vector2(1150, 150), "type": 2},  # 松树
		{"pos": Vector2(1360, 160), "type": 0},  # 橡树
		
		# 庭院外围与小道边缘 (银杏、圆冠、红枫、粉桃)
		{"pos": Vector2(1380, 320), "type": 1},  # 经典圆冠
		{"pos": Vector2(1920, 320), "type": 3},  # 经典银杏
		{"pos": Vector2(1980, 480), "type": 4},  # 经典红枫
		{"pos": Vector2(1420, 520), "type": 5},  # 经典粉桃
		
		# 温室废墟周边野生树
		{"pos": Vector2(560, 380), "type": 0},  # 橡树
		{"pos": Vector2(860, 420), "type": 1},  # 经典圆冠
		{"pos": Vector2(700, 560), "type": 2},  # 松树
		{"pos": Vector2(500, 680), "type": 4},  # 经典红枫
		
		# 西侧与西南侧林地
		{"pos": Vector2(120, 480), "type": 2},  # 松树
		{"pos": Vector2(260, 580), "type": 1},  # 经典圆冠
		{"pos": Vector2(140, 780), "type": 3},  # 经典银杏
		{"pos": Vector2(280, 920), "type": 2},  # 松树
		{"pos": Vector2(120, 1100), "type": 0},  # 橡树
		{"pos": Vector2(220, 1320), "type": 4},  # 经典红枫
		{"pos": Vector2(140, 1480), "type": 2},  # 松树
		
		# 中部沃土平原零散树木
		{"pos": Vector2(780, 780), "type": 1},  # 经典圆冠
		{"pos": Vector2(1020, 680), "type": 3},  # 经典银杏
		{"pos": Vector2(1220, 840), "type": 2},  # 松树
		{"pos": Vector2(920, 960), "type": 5},  # 经典粉桃
		{"pos": Vector2(1160, 1120), "type": 0},  # 橡树
		{"pos": Vector2(740, 1140), "type": 4},  # 经典红枫
		
		# 大池塘与东部小池塘周边
		{"pos": Vector2(800, 1380), "type": 2},  # 松树
		{"pos": Vector2(1240, 1420), "type": 0},  # 橡树
		{"pos": Vector2(1740, 980), "type": 3},  # 经典银杏
		{"pos": Vector2(1950, 1080), "type": 2},  # 松树
		{"pos": Vector2(1820, 1260), "type": 1},  # 经典圆冠
		
		# 南侧边界林带
		{"pos": Vector2(480, 1540), "type": 3},  # 经典银杏
		{"pos": Vector2(700, 1550), "type": 0},  # 橡树
		{"pos": Vector2(1380, 1560), "type": 2},  # 松树
		{"pos": Vector2(1620, 1540), "type": 1},  # 经典圆冠
		{"pos": Vector2(1860, 1550), "type": 4}   # 经典红枫
	]
	for t in tree_layout:
		spawn_tree.call(t["pos"], t["type"])

	# -------------------------------------------------------------------------
	# 8. 硬木树桩 (2x2)、大岩石巨石 (2x2) 与倒木 (2x1)
	# -------------------------------------------------------------------------
	var tex_stump = load("res://assets/tiles/decor_village/stardew_hardwood_stump.png")
	var tex_boulder = load("res://assets/tiles/terrain_farm/boulder_large.png")
	var tex_log = load("res://assets/tiles/terrain_farm/fallen_log.png")
	
	# 硬木树桩列表 (星露谷原版点位)
	var stumps = [
		Vector2(260, 240),
		Vector2(620, 480),
		Vector2(380, 820),
		Vector2(1480, 720),
		Vector2(1680, 1180),
		Vector2(420, 1360)
	]
	for sp in stumps:
		var s_body := StaticBody2D.new()
		s_body.name = "Stump_%d_%d" % [int(sp.x), int(sp.y)]
		s_body.position = sp
		s_body.collision_layer = 1
		s_body.collision_mask = 0
		var sspr := Sprite2D.new()
		sspr.texture = tex_stump
		sspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sspr.position = Vector2(0, -16)
		s_body.add_child(sspr)
		var scol := CollisionShape2D.new()
		var sshape := RectangleShape2D.new()
		sshape.size = Vector2(36, 32)
		scol.shape = sshape
		scol.position = Vector2(0, -10)
		s_body.add_child(scol)
		village.add_child(s_body)

	# 巨岩 (2x2 阻挡) - 采用全新 16-bit 像素巨石风格 (阶梯青苔巨岩 + 圆形风化巨岩)
	var tex_boulder_moss = load("res://assets/tiles/terrain_farm/boulder_large_moss.png")
	var tex_boulder_round = load("res://assets/tiles/terrain_farm/boulder_large_round.png")
	var boulders = [
		Vector2(460, 260),
		Vector2(880, 620),
		Vector2(1340, 960),
		Vector2(1580, 1420)
	]
	for b_idx in range(boulders.size()):
		var bp = boulders[b_idx]
		var b_body := StaticBody2D.new()
		b_body.name = "Boulder_%d_%d" % [int(bp.x), int(bp.y)]
		b_body.position = bp
		b_body.collision_layer = 1
		b_body.collision_mask = 0
		var bspr := Sprite2D.new()
		bspr.texture = tex_boulder_moss if (b_idx % 2 == 0) else tex_boulder_round
		bspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bspr.position = Vector2(0, -16)
		b_body.add_child(bspr)
		var bcol := CollisionShape2D.new()
		var bshape := RectangleShape2D.new()
		bshape.size = Vector2(40, 36)
		bcol.shape = bshape
		bcol.position = Vector2(0, -12)
		b_body.add_child(bcol)
		village.add_child(b_body)

	# 倒木 (2x1)
	var logs = [
		Vector2(200, 380),
		Vector2(1100, 480),
		Vector2(560, 1040),
		Vector2(1500, 1340)
	]
	for lp in logs:
		var l_body := StaticBody2D.new()
		l_body.name = "Log_%d_%d" % [int(lp.x), int(lp.y)]
		l_body.position = lp
		l_body.collision_layer = 1
		l_body.collision_mask = 0
		var lspr := Sprite2D.new()
		lspr.texture = tex_log
		lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lspr.position = Vector2(0, -12)
		l_body.add_child(lspr)
		var lcol := CollisionShape2D.new()
		var lshape := RectangleShape2D.new()
		lshape.size = Vector2(48, 24)
		lcol.shape = lshape
		lcol.position = Vector2(0, -8)
		l_body.add_child(lcol)
		village.add_child(l_body)

	# -------------------------------------------------------------------------
	# 9. 4 大开局茂密草丛花区 (Dense Grass Clumps)
	# -------------------------------------------------------------------------
	var tex_spring_dense = load("res://assets/tiles/terrain_farm/stardew_spring_dense_large.png")
	var tex_spring_tall = load("res://assets/tiles/terrain_farm/stardew_spring_tall_large.png")
	var tex_flower_large = load("res://assets/tiles/terrain_farm/stardew_flower_large.png")
	var tex_clover = load("res://assets/tiles/terrain_farm/stardew_clover_patch.png")
	
	var clump_boxes = [
		Rect2(1440, 576, 260, 192),
		Rect2(288, 320, 224, 256),
		Rect2(352, 960, 256, 256),
		Rect2(1280, 1216, 288, 224)
	]
	
	for cb in clump_boxes:
		for cy in range(int(cb.position.y), int(cb.position.y + cb.size.y), 24):
			for cx in range(int(cb.position.x), int(cb.position.x + cb.size.x), 24):
				var jx = cx + ((cx * 13 + cy * 7) % 15) - 7
				var jy = cy + ((cx * 9 + cy * 17) % 15) - 7
				var spr := Sprite2D.new()
				var pick = (cx + cy) % 4
				match pick:
					0: spr.texture = tex_spring_dense
					1: spr.texture = tex_spring_tall
					2: spr.texture = tex_flower_large
					_: spr.texture = tex_clover
				spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				spr.position = Vector2(jx, jy)
				spr.z_index = -1
				village.add_child(spr)

	# -------------------------------------------------------------------------
	# 10. 散落全图的开荒障碍物 (小石头、枯树枝、小杂草)
	# -------------------------------------------------------------------------
	var tex_stone_variants = [
		load("res://assets/tiles/decor_village/stardew_field_stone_1.png"),
		load("res://assets/tiles/decor_village/stardew_field_stone_2.png"),
		load("res://assets/tiles/decor_village/stardew_field_stone_3.png"),
		load("res://assets/tiles/decor_village/stardew_field_stone_4.png")
	]
	var tex_stone = tex_stone_variants[0]
	var tex_twig = load("res://assets/tiles/decor_village/stardew_field_twig.png")
	var tex_weed = load("res://assets/tiles/terrain_farm/weed_clump.png")
	
	var is_valid_debris_spot = func(pos: Vector2) -> bool:
		if pos.x >= 1420 and pos.x <= 1860 and pos.y >= 200 and pos.y <= 490:
			return false
		if pos.x >= 600 and pos.x <= 810 and pos.y >= 220 and pos.y <= 420:
			return false
		if pos.y < 160 or (pos.x < 240 and pos.y < 240):
			return false
		if pos.x >= 820 and pos.x <= 1200 and pos.y >= 1260 and pos.y <= 1520:
			return false
		if pos.x >= 1770 and pos.x <= 1970 and pos.y >= 680 and pos.y <= 890:
			return false
		if pos.x > 1900 and pos.y >= 460 and pos.y <= 580:
			return false
		if pos.x >= 980 and pos.x <= 1070 and pos.y > 1520:
			return false
		if pos.x >= 980 and pos.x <= 1070 and pos.y < 200:
			return false
		return true

	for ry in range(6, 48, 2):
		for rx in range(3, 61, 2):
			var pos := Vector2(rx * 32 + 16, ry * 32 + 16)
			if not is_valid_debris_spot.call(pos):
				continue
			
			var h = (rx * 73856093 ^ ry * 19349663) & 0x7fffffff
			var mod = h % 100
			if mod < 10:
				var ss := Sprite2D.new()
				ss.texture = tex_stone_variants[h % tex_stone_variants.size()]
				ss.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ss.position = pos
				ss.z_index = -1
				village.add_child(ss)
			elif mod < 20:
				var ts := Sprite2D.new()
				ts.texture = tex_twig
				ts.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ts.position = pos
				ts.z_index = -1
				village.add_child(ts)
			elif mod < 28:
				var ws := Sprite2D.new()
				ws.texture = tex_weed
				ws.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ws.position = pos
				ws.z_index = -1
				village.add_child(ws)

	# -------------------------------------------------------------------------
	# 11. 返回关键点位信息供 VillageMap 使用
	# -------------------------------------------------------------------------
	# 北部矿洞口玄武岩与深色结晶石摆件
	var tex_basalt_rock = load("res://assets/tiles/decor_village/stardew_basalt_rock.png")
	var tex_basalt_cluster = load("res://assets/tiles/decor_village/stardew_basalt_cluster.png")
	var basalt_spots = [
		{"pos": Vector2(830, 160), "tex": tex_basalt_rock},
		{"pos": Vector2(910, 160), "tex": tex_basalt_cluster}
	]
	for bspot in basalt_spots:
		var bs := StaticBody2D.new()
		bs.position = bspot["pos"]
		bs.collision_layer = 1
		bs.collision_mask = 0
		var b_spr := Sprite2D.new()
		b_spr.texture = bspot["tex"]
		b_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bs.add_child(b_spr)
		var b_col := CollisionShape2D.new()
		var b_cir := CircleShape2D.new()
		b_cir.radius = 14.0
		b_col.shape = b_cir
		bs.add_child(b_col)
		village.add_child(bs)

	return {
		"door_pos": door_world_pos,
		"spawn_pos": Vector2(1600, 450),
		"mailbox": mailbox,
		"shipping_bin": shipping_bin,
		"mailbox_pos": Vector2(1740, 420),
		"shipping_bin_pos": Vector2(1820, 420),
		"road_exit_pos": Vector2(2020, 520),
		"north_exit_pos": Vector2(1024, 60),
		"south_exit_pos": Vector2(1024, 1620),
		"map_size": Vector2i(MAP_COLS, MAP_ROWS),
		"pixel_size": Vector2(MAP_COLS * 32, MAP_ROWS * 32)
	}
