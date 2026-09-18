class_name ToolManager
extends RefCounted

# 6 大经典星露谷农场工具定义
enum ToolType {
	AXE = 1,          # 🪓 斧头
	PICKAXE = 2,      # ⛏️ 镐头
	WATERING_CAN = 3, # 💧 喷壶
	SWORD = 4,        # ⚔️ 剑/武器
	HOE = 5,          # 🔨 锄头
	SCYTHE = 6        # 🌾 镰刀
}

const TOOLS_CONFIG: Dictionary = {
	ToolType.AXE: {
		"id": ToolType.AXE,
		"key": "1",
		"icon_path": "res://assets/ui/tools/tool_axe.png",
		"name": "铁斧",
		"role": "砍伐树木、树桩和木材",
		"purpose": "清理农场、获得木材",
		"color": Color("#c68c53")
	},
	ToolType.PICKAXE: {
		"id": ToolType.PICKAXE,
		"key": "2",
		"icon_path": "res://assets/ui/tools/tool_pickaxe.png",
		"name": "铁镐",
		"role": "挖掘/敲碎石头、矿石等",
		"purpose": "清理石头、采矿、复原耕地",
		"color": Color("#a9bac7")
	},
	ToolType.WATERING_CAN: {
		"id": ToolType.WATERING_CAN,
		"key": "3",
		"icon_path": "res://assets/ui/tools/tool_watering_can.png",
		"name": "喷壶",
		"role": "给作物浇水",
		"purpose": "农作物日常灌溉 (土地变深褐色)",
		"color": Color("#5ca9ff")
	},
	ToolType.SWORD: {
		"id": ToolType.SWORD,
		"key": "4",
		"icon_path": "res://assets/ui/tools/tool_sword.png",
		"name": "精钢剑",
		"role": "攻击敌人",
		"purpose": "近身防卫、矿洞战斗、挥剑斩草",
		"color": Color("#e0e8f0")
	},
	ToolType.HOE: {
		"id": ToolType.HOE,
		"key": "5",
		"icon_path": "res://assets/ui/tools/tool_hoe.png",
		"name": "铁锄",
		"role": "耕地、翻土",
		"purpose": "开垦农田、挖掘特定地面",
		"color": Color("#d48842")
	},
	ToolType.SCYTHE: {
		"id": ToolType.SCYTHE,
		"key": "6",
		"icon_path": "res://assets/ui/tools/tool_scythe.png",
		"name": "月牙镰刀",
		"role": "割草、收割部分植物",
		"purpose": "清理荒草杂物、收集干草纤维",
		"color": Color("#7ec965")
	}
}

# 工具执行主入口
static func execute_tool(
	tool_id: int,
	target_tile: Vector2i,
	target_center: Vector2,
	hit_pos: Vector2,
	soil_layer: TileMapLayer,
	village: Node2D,
	player: CharacterBody2D
) -> Dictionary:
	match tool_id:
		ToolType.HOE:
			return _action_hoe(target_tile, target_center, soil_layer, village)
		ToolType.WATERING_CAN:
			return _action_watering(target_tile, target_center, soil_layer, village)
		ToolType.PICKAXE:
			return _action_pickaxe(target_tile, target_center, hit_pos, soil_layer, village)
		ToolType.AXE:
			return _action_axe(target_center, hit_pos, village)
		ToolType.SCYTHE:
			return _action_scythe(target_center, hit_pos, village)
		ToolType.SWORD:
			return _action_sword(target_center, hit_pos, village, player)
		_:
			return {"success": false, "message": "未知工具"}

# 🔨 锄头逻辑：开垦荒地/草地 ➔ 干农田 (Tile ID 0)
static func _action_hoe(tile: Vector2i, pos: Vector2, soil_layer: TileMapLayer, village: Node2D) -> Dictionary:
	# 边界检查：全幅地图开阔区域均可开垦
	if tile.x < 1 or tile.x > 38 or tile.y < 7 or tile.y > 62:
		return {"success": false, "message": "此处超出可开垦田野范围"}
	# 房屋内部区域避让 (x: 15..21, y: 3..7)
	if tile.x >= 15 and tile.x <= 21 and tile.y <= 7:
		return {"success": false, "message": "房屋地基不可开垦"}

	# 核心规则：地块有杂物（石头、杂草、树桩、落木等）时，严禁锄地！
	var clutter_check: Dictionary = _check_tile_has_clutter(village, pos)
	if clutter_check["has_clutter"]:
		_spawn_particles(village, clutter_check["pos"], Color("#d9534f"), 10)
		return {
			"success": false,
			"message": "土地上有【%s】阻碍，需先清理杂物！" % clutter_check["name"],
			"type": "clutter_blocked"
		}

	var cur_source: int = soil_layer.get_cell_source_id(tile)
	if cur_source == 0:
		_spawn_particles(village, pos, Color("#a87342"), 6)
		return {"success": true, "message": "此处已被翻松，请用【喷壶】浇水", "type": "soil_tilled"}
	if cur_source == 1:
		_spawn_particles(village, pos, Color("#3a2412"), 6)
		return {"success": true, "message": "此处已是深褐色湿田", "type": "soil_watered"}

	# 设置干耕地 (Source ID 0: farm_dry_center.png)
	soil_layer.set_cell(tile, 0, Vector2i(0, 0))
	_spawn_particles(village, pos, Color("#a87342"), 12)
	return {"success": true, "message": "翻土开垦成功 (起垄干土)", "type": "soil_tilled"}

# 💧 喷壶逻辑：给干农田浇水 ➔ 深褐色湿农田 (Tile ID 1)
static func _action_watering(tile: Vector2i, pos: Vector2, soil_layer: TileMapLayer, village: Node2D) -> Dictionary:
	var cur_source: int = soil_layer.get_cell_source_id(tile)
	if cur_source == 0:
		# 干农田 -> 浸湿变为深褐色湿农田 (Source ID 1: farm_wet_center.png)
		soil_layer.set_cell(tile, 1, Vector2i(0, 0))
		_spawn_particles(village, pos, Color("#4da6ff"), 16)
		return {"success": true, "message": "浇灌成功 (湿润深褐色土地)", "type": "soil_watered"}
	elif cur_source == 1:
		_spawn_particles(village, pos, Color("#4da6ff"), 8)
		return {"success": true, "message": "泥土已充分湿润 (深褐色)", "type": "soil_watered"}
	else:
		_spawn_particles(village, pos, Color("#66b3ff"), 6)
		return {"success": false, "message": "地面尚未耕作，请先使用【铁锄】开垦"}

# ⛏️ 镐头逻辑：敲碎石头、敲击巨石、敲平耕地
static func _action_pickaxe(tile: Vector2i, center_pos: Vector2, hit_pos: Vector2, soil_layer: TileMapLayer, village: Node2D) -> Dictionary:
	# 1. 优先检测散落石头 (检测半径扩大至 46px)
	var rock = _find_closest_node_in_group(village, "farm_rocks", hit_pos, 46.0)
	if not rock:
		rock = _find_closest_node_in_group(village, "farm_rocks", center_pos, 46.0)
	if rock:
		var shad = rock.get_meta("shadow", null)
		if shad and is_instance_valid(shad):
			shad.queue_free()
		rock.queue_free()
		_spawn_particles(village, rock.global_position, Color("#9e9c9b"), 14)
		var gain_msg := "+石头 x1 (已存入背包)"
		if GameState.inventory:
			var res: Dictionary = GameState.inventory.add_item("stone", 1)
			if not res["success"]:
				gain_msg = "碎石成功，但背包已满！"
		return {"success": true, "message": gain_msg, "type": "item_gained"}

	# 2. 检测巨石 (检测半径 54px)
	var boulder = _find_closest_node_in_group(village, "farm_boulders", hit_pos, 54.0)
	if not boulder:
		boulder = _find_closest_node_in_group(village, "farm_boulders", center_pos, 54.0)
	if boulder:
		var hp: int = boulder.get_meta("health", 3) - 1
		boulder.set_meta("health", hp)
		_spawn_particles(village, boulder.global_position, Color("#7a736d"), 10)
		if hp <= 0:
			var b_shad = boulder.get_meta("shadow", null)
			if b_shad and is_instance_valid(b_shad):
				b_shad.queue_free()
			boulder.queue_free()
			var gain_msg := "+玄武岩 x3 (已存入背包)"
			if GameState.inventory:
				var res: Dictionary = GameState.inventory.add_item("basalt", 3)
				if not res["success"]:
					gain_msg = "击碎巨石，但背包已满！"
			return {"success": true, "message": gain_msg, "type": "item_gained"}
		else:
			return {"success": true, "message": "巨石出现裂痕 (%d/3)..." % (3 - hp), "type": "hit"}

	# 3. 敲平耕地恢复原样
	var cur_source: int = soil_layer.get_cell_source_id(tile)
	if cur_source >= 0:
		soil_layer.erase_cell(tile)
		_spawn_particles(village, center_pos, Color("#80766c"), 8)
		return {"success": true, "message": "敲平耕地，恢复原野", "type": "soil_cleared"}

	# 4. 敲击普通地面
	_spawn_particles(village, hit_pos, Color("#cfc5b8"), 6)
	return {"success": true, "message": "镐头敲击地面...", "type": "hit"}

# 🪓 斧头逻辑：砍伐树桩、落木与大树
static func _action_axe(center_pos: Vector2, hit_pos: Vector2, village: Node2D) -> Dictionary:
	# 1. 树桩 (检测半径 46px)
	var stump = _find_closest_node_in_group(village, "farm_stumps", hit_pos, 46.0)
	if not stump:
		stump = _find_closest_node_in_group(village, "farm_stumps", center_pos, 46.0)
	if stump:
		stump.queue_free()
		_spawn_particles(village, stump.global_position, Color("#b37a44"), 16)
		var gain_msg := "+木材 x2 (已存入背包)"
		if GameState.inventory:
			var res: Dictionary = GameState.inventory.add_item("wood", 2)
			if not res["success"]:
				gain_msg = "劈开树桩，但背包已满！"
		return {"success": true, "message": gain_msg, "type": "item_gained"}

	# 2. 落木 (检测半径 46px)
	var log_node = _find_closest_node_in_group(village, "farm_logs", hit_pos, 46.0)
	if not log_node:
		log_node = _find_closest_node_in_group(village, "farm_logs", center_pos, 46.0)
	if log_node:
		var l_shad = log_node.get_meta("shadow", null)
		if l_shad and is_instance_valid(l_shad):
			l_shad.queue_free()
		log_node.queue_free()
		_spawn_particles(village, log_node.global_position, Color("#965b2a"), 16)
		var gain_msg := "+优质硬木 x3 (已存入背包)"
		if GameState.inventory:
			var res: Dictionary = GameState.inventory.add_item("hardwood", 3)
			if not res["success"]:
				gain_msg = "清理落木，但背包已满！"
		return {"success": true, "message": gain_msg, "type": "item_gained"}

	# 3. 大树树干 (检测点击落在树干或树冠下半部)
	var trees = village.get_tree().get_nodes_in_group("farm_trees")
	for tr in trees:
		if not is_instance_valid(tr) or not (tr is Node2D) or tr.is_queued_for_deletion():
			continue
		var tp: Vector2 = tr.global_position
		# 树干与树冠点击宽容检测 (宽 48px，高 120px)
		var hit_in_tree: bool = (abs(hit_pos.x - tp.x) <= 48.0 and hit_pos.y <= tp.y + 16.0 and hit_pos.y >= tp.y - 120.0) or (abs(center_pos.x - tp.x) <= 48.0 and center_pos.y <= tp.y + 16.0 and center_pos.y >= tp.y - 120.0)
		if hit_in_tree:
			# A. 边界树林受保护不可砍伐
			if tr.get_meta("is_boundary", false):
				_spawn_particles(village, Vector2(tp.x, tp.y - 20.0), Color("#7cb342"), 6)
				return {"success": true, "message": "🌲 边界防护林枝繁叶茂，不可砍伐！", "type": "boundary_tree"}
			
			# B. 树木生命值递减 (默认需砍 5 下)
			var cur_hp: int = tr.get_meta("health", 5)
			var new_hp: int = cur_hp - 1
			tr.set_meta("health", new_hp)
			
			if new_hp > 0:
				# 树木摇晃动画反馈
				var tw = tr.create_tween()
				var orig_x = tr.position.x
				tw.tween_property(tr, "position:x", orig_x - 4.0, 0.04)
				tw.tween_property(tr, "position:x", orig_x + 4.0, 0.04)
				tw.tween_property(tr, "position:x", orig_x - 2.0, 0.04)
				tw.tween_property(tr, "position:x", orig_x, 0.04)
				_spawn_particles(village, Vector2(tp.x, tp.y - 32.0), Color("#7cb342"), 10)
				_spawn_particles(village, Vector2(tp.x, tp.y - 12.0), Color("#a06a38"), 10)
				# 铁律：未砍倒时绝不产生木材！
				var hit_msg := "砍伐树木中... (还需 %d 下砍倒)" % new_hp
				if new_hp == 1:
					hit_msg = "树干剧烈晃动... (再砍 1 下即可砍倒！)"
				return {"success": true, "message": hit_msg, "type": "tree_hit"}
			else:
				# 🌲 树木彻底砍倒（Fell Tree）！
				tr.remove_from_group("farm_trees") # 立即移出树木组，避免重复受击
				tr.collision_layer = 0
				tr.collision_mask = 0
				
				# 砍倒倒伏物理动画：根据玩家站位向相反方向倾斜倒伏并渐隐
				var fall_dir: float = 1.0 if center_pos.x <= tp.x else -1.0
				var fall_tw = tr.create_tween().set_parallel(true)
				fall_tw.tween_property(tr, "rotation_degrees", fall_dir * 78.0, 0.50).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				fall_tw.tween_property(tr, "modulate:a", 0.0, 0.50).set_delay(0.15)
				fall_tw.chain().tween_callback(func():
					if is_instance_valid(tr):
						tr.queue_free()
				)
				
				# 移除旧树地面投影
				var ts = tr.get_meta("shadow", null)
				if ts and is_instance_valid(ts):
					ts.queue_free()
				
				# 在树根位置留下新树桩（供玩家后续继续劈砍）
				var stump_body := StaticBody2D.new()
				stump_body.name = "Stump_%d_%d" % [int(tp.x), int(tp.y)]
				stump_body.position = tp
				stump_body.collision_layer = 1
				stump_body.collision_mask = 0
				stump_body.y_sort_enabled = false # 铁律一：原子整体排序
				
				var tex_stump = load("res://assets/tiles/decor_village/tree_stump.png")
				var spr_stump := Sprite2D.new()
				spr_stump.texture = tex_stump
				spr_stump.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				spr_stump.scale = Vector2(0.85, 0.85)
				stump_body.add_child(spr_stump)
				
				var col_stump := CollisionShape2D.new()
				var shape_stump := RectangleShape2D.new()
				shape_stump.size = Vector2(34, 18)
				col_stump.shape = shape_stump
				col_stump.position = Vector2(0, 6)
				stump_body.add_child(col_stump)
				
				stump_body.add_to_group("farm_stumps")
				village.add_child(stump_body)
				
				# 产生大量木屑与落叶飞溅
				_spawn_particles(village, Vector2(tp.x, tp.y - 12.0), Color("#b37a44"), 24)
				_spawn_particles(village, Vector2(tp.x, tp.y - 32.0), Color("#7cb342"), 24)
				
				# 树木砍倒才产生木材与优质硬木并入包！
				var wood_count := 5
				var hardwood_count := 1
				var gain_msg := "🌲 树木倒下了！+木材 x%d, +优质硬木 x%d (已存入背包)" % [wood_count, hardwood_count]
				if GameState.inventory:
					var r1 = GameState.inventory.add_item("wood", wood_count)
					var r2 = GameState.inventory.add_item("hardwood", hardwood_count)
					if not r1["success"] or not r2["success"]:
						gain_msg = "🌲 树木倒下了！但背包空间不足！"
				return {"success": true, "message": gain_msg, "type": "tree_felled"}
	
	_spawn_particles(village, hit_pos, Color("#b37a44"), 6)
	return {"success": true, "message": "斧头挥砍...", "type": "hit"}

# 🌾 镰刀逻辑：大范围挥割收割荒草
static func _action_scythe(center_pos: Vector2, hit_pos: Vector2, village: Node2D) -> Dictionary:
	var weeds = village.get_tree().get_nodes_in_group("farm_weeds")
	var cut_count := 0
	for w in weeds:
		if not is_instance_valid(w) or not (w is Node2D) or w.is_queued_for_deletion():
			continue
		var wp: Vector2 = w.global_position
		if wp.distance_to(hit_pos) <= 48.0 or wp.distance_to(center_pos) <= 48.0:
			w.queue_free()
			cut_count += 1
			_spawn_particles(village, wp, Color("#7cb342"), 8)

	_spawn_scythe_arc(village, hit_pos)
	if cut_count > 0:
		var gain_msg := "+纤维干草 x%d (已存入背包)" % cut_count
		if GameState.inventory:
			var res: Dictionary = GameState.inventory.add_item("fiber", cut_count)
			if not res["success"]:
				gain_msg = "割草成功，但背包已满！"
		return {"success": true, "message": gain_msg, "type": "item_gained"}
	return {"success": true, "message": "挥割草地...", "type": "hit"}

# ⚔️ 剑/武器逻辑：近战挥砍与弧光
static func _action_sword(center_pos: Vector2, hit_pos: Vector2, village: Node2D, player: CharacterBody2D) -> Dictionary:
	_spawn_sword_slash(village, hit_pos, player.facing)
	# 顺带斩断近距离杂草
	var weeds = village.get_tree().get_nodes_in_group("farm_weeds")
	var cut_count := 0
	for w in weeds:
		if not is_instance_valid(w) or not (w is Node2D):
			continue
		if w.global_position.distance_to(hit_pos) <= 44.0:
			w.queue_free()
			cut_count += 1
			_spawn_particles(village, w.global_position, Color("#8bc34a"), 8)

	if cut_count > 0:
		var gain_msg := "剑光斩破杂草 (+纤维干草 x%d 入包)" % cut_count
		if GameState.inventory:
			GameState.inventory.add_item("fiber", cut_count)
		return {"success": true, "message": gain_msg, "type": "item_gained"}
	return {"success": true, "message": "剑气横扫！", "type": "sword_swing"}

# 辅助函数：检测瓦片中心周围是否有杂物阻碍开垦
static func _check_tile_has_clutter(village: Node2D, pos: Vector2) -> Dictionary:
	var clutter_groups = [
		{"group": "farm_rocks", "name": "石头"},
		{"group": "farm_boulders", "name": "巨石"},
		{"group": "farm_stumps", "name": "树桩"},
		{"group": "farm_logs", "name": "落木"},
		{"group": "farm_weeds", "name": "杂草"},
		{"group": "farm_trees", "name": "大树"}
	]
	for cg in clutter_groups:
		var node = _find_closest_node_in_group(village, cg["group"], pos, 22.0)
		if node:
			return {"has_clutter": true, "name": cg["name"], "pos": node.global_position}
	return {"has_clutter": false, "name": "", "pos": Vector2.ZERO}

# 辅助函数：寻找最近的组内节点
static func _find_closest_node_in_group(village: Node2D, group_name: String, target_pos: Vector2, max_dist: float) -> Node2D:
	var nodes := village.get_tree().get_nodes_in_group(group_name)
	var closest: Node2D = null
	var min_d: float = max_dist
	for n in nodes:
		if not is_instance_valid(n) or not (n is Node2D) or n.is_queued_for_deletion():
			continue
		var d: float = n.global_position.distance_to(target_pos)
		if d < min_d:
			min_d = d
			closest = n
	return closest

# 轻量像素粒子反馈
static func _spawn_particles(village: Node2D, pos: Vector2, color: Color, count: int) -> void:
	var root := Node2D.new()
	root.position = pos
	root.z_index = 28
	root.y_sort_enabled = false
	village.add_child(root)

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(count):
		var p := Sprite2D.new()
		var img := Image.create(3, 3, false, Image.FORMAT_RGBA8)
		img.fill(color)
		p.texture = ImageTexture.create_from_image(img)
		p.position = Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6))
		root.add_child(p)

		var target_offset := Vector2(rng.randf_range(-22, 22), rng.randf_range(-22, 14))
		var tw := root.create_tween().set_parallel(true)
		tw.tween_property(p, "position", p.position + target_offset, 0.28)
		tw.tween_property(p, "modulate:a", 0.0, 0.28)

	village.get_tree().create_timer(0.35).timeout.connect(func():
		if is_instance_valid(root):
			root.queue_free()
	)

# 镰刀挥舞月牙弧光
static func _spawn_scythe_arc(village: Node2D, pos: Vector2) -> void:
	var arc_node := Node2D.new()
	arc_node.position = pos
	arc_node.z_index = 26
	arc_node.y_sort_enabled = false
	village.add_child(arc_node)

	var line := Line2D.new()
	line.width = 3.5
	line.default_color = Color(0.85, 0.95, 0.8, 0.85)
	for a in range(-60, 65, 15):
		var rad = deg_to_rad(a)
		line.add_point(Vector2(cos(rad) * 24.0, sin(rad) * 24.0))
	arc_node.add_child(line)

	var tw := arc_node.create_tween().set_parallel(true)
	tw.tween_property(line, "scale", Vector2(1.2, 1.2), 0.16)
	tw.tween_property(line, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(arc_node.queue_free)

# 剑光挥砍弧光特效
static func _spawn_sword_slash(village: Node2D, pos: Vector2, facing: Vector2) -> void:
	var slash := Node2D.new()
	slash.position = pos
	slash.z_index = 27
	slash.y_sort_enabled = false
	slash.rotation = facing.angle()
	village.add_child(slash)

	var arc := Line2D.new()
	arc.width = 4.5
	arc.default_color = Color(1.0, 1.0, 1.0, 0.95)
	for a in range(-50, 55, 12):
		var rad = deg_to_rad(a)
		arc.add_point(Vector2(cos(rad) * 26.0, sin(rad) * 26.0))
	slash.add_child(arc)

	var tw := slash.create_tween().set_parallel(true)
	tw.tween_property(arc, "scale", Vector2(1.3, 1.3), 0.15)
	tw.tween_property(arc, "modulate:a", 0.0, 0.15)
	tw.chain().tween_callback(slash.queue_free)
