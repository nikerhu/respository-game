class_name FarmMapLoader
extends RefCounted

## =============================================================================
## 《古文村桃园》像素农场大地图加载器 (FarmMapLoader)
## 基于 farm_map_custom.json 与 assets/map_components 构建
## 支持分层渲染 (Ground / Path / Props)、最近邻像素硬边、Y-Sort深度排序与物理碰撞
## 支持高大立景（树木、房屋、棚屋、石井等）在角色处于背面时的动态平滑半透明遮挡
## =============================================================================

const MailboxScript = preload("res://scenes/environment/props/mailbox.gd")
const ShippingBinScript = preload("res://scenes/environment/props/shipping_bin.gd")

static func build_farm_map(village: Node2D, map_json_path: String = "res://data/farm_map_custom.json") -> Dictionary:
	var result := {
		"door_pos": Vector2(1350, 420),
		"player_spawn_pos": Vector2(1350, 480),
		"road_exit_pos": Vector2(2010, 300),
		"mailbox": null,
		"shipping_bin": null,
		"mailbox_pos": Vector2(1440, 440),
		"shipping_bin_pos": Vector2(1510, 440)
	}

	if not FileAccess.file_exists(map_json_path):
		printerr("[FarmMapLoader] 未找到地图配置文件: ", map_json_path)
		return result

	var file := FileAccess.open(map_json_path, FileAccess.READ)
	if file == null:
		printerr("[FarmMapLoader] 无法读取文件: ", map_json_path)
		return result

	var json_str := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_str)
	if err != OK:
		printerr("[FarmMapLoader] JSON 解析失败: ", json.get_error_message())
		return result

	var map_data: Dictionary = json.data
	var objects: Array = map_data.get("objects", [])

	# 1. 创建三层容器节点
	var ground_layer := Node2D.new()
	ground_layer.name = "GroundLayer"
	ground_layer.z_index = -100
	ground_layer.y_sort_enabled = false
	village.add_child(ground_layer)

	var path_layer := Node2D.new()
	path_layer.name = "PathLayer"
	path_layer.z_index = -50
	path_layer.y_sort_enabled = false
	village.add_child(path_layer)

	var props_layer := Node2D.new()
	props_layer.name = "PropsLayer"
	props_layer.z_index = 0
	props_layer.y_sort_enabled = true
	village.add_child(props_layer)

	var layers_map := {
		0: ground_layer,
		1: path_layer,
		2: props_layer
	}

	# 纹理加载缓存
	var tex_cache: Dictionary = {}
	var loaded_count := 0

	# 用于生成树木与障碍物物理碰撞的列表
	var tree_colliders: Array[Dictionary] = []
	var stump_colliders: Array[Dictionary] = []
	var bench_colliders: Array[Dictionary] = []
	var well_colliders: Array[Dictionary] = []

	for obj in objects:
		var res_path: String = obj.get("res_path", "")
		if res_path == "":
			continue

		var tex: Texture2D = null
		if tex_cache.has(res_path):
			tex = tex_cache[res_path]
		else:
			if ResourceLoader.exists(res_path):
				tex = load(res_path)
				tex_cache[res_path] = tex
			else:
				push_warning("[FarmMapLoader] 贴图资源不存在: %s" % res_path)
				continue

		var layer_idx: int = int(obj.get("layer", 0))
		var parent: Node2D = layers_map.get(layer_idx, props_layer)

		var sprite := Sprite2D.new()
		sprite.name = str(obj.get("name", "Item_%d" % loaded_count)).replace(".", "_")
		sprite.texture = tex
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false

		var pos_x: float = float(obj.get("x", 0.0))
		var pos_y: float = float(obj.get("y", 0.0))

		var sx: float = float(obj.get("scale_x", 1.0))
		var sy: float = float(obj.get("scale_y", 1.0))
		sprite.scale = Vector2(sx, sy)

		sprite.rotation_degrees = float(obj.get("rotation", 0.0))
		sprite.flip_h = bool(obj.get("flip_h", false))
		sprite.flip_v = bool(obj.get("flip_v", false))

		if obj.has("z_index"):
			sprite.z_index = int(obj["z_index"])

		var w: float = float(obj.get("width", 32.0))
		var h: float = float(obj.get("height", 32.0))
		var orig_w: float = float(obj.get("orig_width", w))
		var orig_h: float = float(obj.get("orig_height", h))
		var cat: String = str(obj.get("category", ""))

		parent.add_child(sprite)

		# Layer 2 (立景层) 关键核心：节点坐标设在物体脚底，offset向上偏移，实现完美的深度遮挡排序
		if layer_idx == 2:
			sprite.position = Vector2(pos_x, pos_y + h)
			sprite.offset = Vector2(0, -orig_h)

			var is_tree: bool = "tree" in res_path or "trees" in res_path or "farm_trees" in cat or "background_trees" in cat
			var is_house: bool = "32_houses" in cat or "house" in res_path
			var is_shed: bool = "29_open_wooden_shed" in cat or "shed" in res_path
			var is_well: bool = "27_roofed_stone_well" in cat or "well" in res_path
			var is_lantern: bool = "18_stone_lantern_post" in cat or "lantern" in res_path
			var is_stump: bool = "25_wide_stump" in cat or "stump" in res_path
			var is_bench: bool = "26_mossy_log_bench" in cat or "bench" in res_path
			var is_rock: bool = "rock" in cat or "rock" in res_path or "stone" in res_path

			# 统计需要物理碰撞的立景并注册农具交互组
			if is_tree:
				tree_colliders.append({"x": pos_x, "y": pos_y, "w": w, "h": h, "path": res_path})
				sprite.add_to_group("farm_trees")
				var is_boundary := "background_trees" in cat
				sprite.set_meta("health", 999 if is_boundary else 5)
				sprite.set_meta("is_boundary", is_boundary)
			elif is_stump:
				stump_colliders.append({"x": pos_x, "y": pos_y, "w": w, "h": h})
				sprite.add_to_group("farm_stumps")
			elif is_bench:
				bench_colliders.append({"x": pos_x, "y": pos_y, "w": w, "h": h})
			elif is_well:
				well_colliders.append({"x": pos_x, "y": pos_y, "w": w, "h": h})
			elif is_rock:
				sprite.add_to_group("farm_rocks")

			# 为所有高大立景自动绑定遮挡感应区，角色身处物体背面时呈现半透明透视效果
			if is_tree or is_house or is_shed or is_well or is_lantern or (h >= 54.0 and not is_bench and not is_stump):
				_setup_occlusion_area(sprite, orig_w, orig_h, sx, sy, is_house)
		else:
			sprite.position = Vector2(pos_x, pos_y)
			sprite.offset = Vector2.ZERO

		loaded_count += 1

	print("[FarmMapLoader] 地图构建成功！已加载 %d 个像素物件。" % loaded_count)

	# 2. 物理碰撞体系搭建 (平滑阻碍与无死角防卡)
	_build_collisions(village, tree_colliders, stump_colliders, bench_colliders, well_colliders)

	# 3. 部署庭院信箱与出货木桶
	var mailbox = MailboxScript.new()
	mailbox.position = result["mailbox_pos"]
	village.add_child(mailbox)
	result["mailbox"] = mailbox

	var shipping_bin = ShippingBinScript.new()
	shipping_bin.position = result["shipping_bin_pos"]
	village.add_child(shipping_bin)
	result["shipping_bin"] = shipping_bin

	return result

## 为立景绑定遮挡感应区：玩家走进物体背后时自动平滑半透明 (0.45)，走出恢复 1.0
static func _setup_occlusion_area(
	sprite: Sprite2D,
	orig_w: float,
	orig_h: float,
	_sx: float,
	sy: float,
	is_house: bool = false
) -> void:
	var area := Area2D.new()
	area.name = "OcclusionArea"
	area.collision_layer = 0
	area.collision_mask = 1 # 仅感应主角 (Layer 1)
	area.monitoring = true
	area.monitorable = false

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()

	# 避开物体脚底接触线，确保角色在正前方站立时保持纯实心不透明
	var ground_clearance := 22.0 / sy if is_house else 16.0 / sy
	var zone_h := maxf(orig_h - ground_clearance, 16.0)
	shape.size = Vector2(orig_w * 0.96, zone_h)
	col.shape = shape
	# 在 sprite 局部坐标中，顶部为 -orig_h，向上居中
	col.position = Vector2(orig_w * 0.5, -orig_h + zone_h * 0.5)
	area.add_child(col)
	sprite.add_child(area)

	sprite.set_meta("overlap_count", 0)
	sprite.set_meta("fade_tween", null)

	area.body_entered.connect(func(body: Node2D):
		if not (body is CharacterBody2D or body.name == "Player"):
			return
		var cur_count: int = int(sprite.get_meta("overlap_count", 0)) + 1
		sprite.set_meta("overlap_count", cur_count)
		_tween_sprite_transparency(sprite, 0.45)
	)

	area.body_exited.connect(func(body: Node2D):
		if not (body is CharacterBody2D or body.name == "Player"):
			return
		var cur_count: int = max(0, int(sprite.get_meta("overlap_count", 0)) - 1)
		sprite.set_meta("overlap_count", cur_count)
		if cur_count == 0:
			_tween_sprite_transparency(sprite, 1.0)
	)

static func _tween_sprite_transparency(sprite: Sprite2D, target_alpha: float) -> void:
	if not is_instance_valid(sprite):
		return
	if sprite.has_meta("fade_tween"):
		var old_tw = sprite.get_meta("fade_tween")
		if old_tw is Tween and is_instance_valid(old_tw):
			old_tw.kill()
	var tw := sprite.create_tween()
	tw.tween_property(sprite, "modulate:a", target_alpha, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	sprite.set_meta("fade_tween", tw)

## 物理阻挡构建 (四周封闭边界、实心农舍、木棚、西北瀑布池塘、围栏、树木根部)
static func _build_collisions(
	village: Node2D,
	trees: Array[Dictionary],
	stumps: Array[Dictionary],
	benches: Array[Dictionary],
	wells: Array[Dictionary]
) -> void:
	var body := StaticBody2D.new()
	body.name = "FarmPhysicsColliders"
	body.collision_layer = 1
	body.collision_mask = 0
	village.add_child(body)

	# A. 农场四周封闭式外围木栅栏物理阻挡 (围栏外为纯观赏区，角色不可越出)
	# 1. 底侧整圈木栅栏 (y = 1515, 步长86无缝贯通)
	_add_rect(body, Vector2(1016, 1540), Vector2(1840, 26))
	# 2. 左侧垂直木栅栏 (x = 96, y = 160..1520)
	_add_rect(body, Vector2(110, 840), Vector2(26, 1360))
	# 3. 右侧垂直木栅栏 (x = 1910)，避开村道出入口 (y = 250..350)
	# 上截 (y = 182..260)
	_add_rect(body, Vector2(1925, 221), Vector2(26, 78))
	# 下截 (y = 350..1520)
	_add_rect(body, Vector2(1925, 935), Vector2(26, 1170))
	# 4. 顶侧西北连接栅栏 (x = 96..192, y = 160)
	_add_rect(body, Vector2(144, 175), Vector2(96, 24))
	# 5. 顶侧东北木栅栏 (x = 1558..1925, y = 224)
	_add_rect(body, Vector2(1741.5, 235), Vector2(367, 24))

	# B. 新中式传统农舍 (x: 1142, y: 186, w: 418, h: 280)
	# 后墙与屋顶实心阻挡 (y: 190..320)
	_add_rect(body, Vector2(1142 + 209, 255), Vector2(410, 130))
	# 左翼房间完整前墙 (y: 320..445, x: 1142..1315)
	_add_rect(body, Vector2(1228, 382), Vector2(172, 125))
	# 右翼房间完整前墙 (y: 320..445, x: 1385..1560)
	_add_rect(body, Vector2(1472, 382), Vector2(172, 125))
	# 中间为开敞正门通道 (x: 1315..1385, y: 320..445 允许角色自然走到门前并在 Y=420 触发交互)

	# C. 开放木棚 (x: 1600, y: 280, w: 128, h: 128)
	# 后墙阻挡 (y: 280..325)
	_add_rect(body, Vector2(1664, 305), Vector2(120, 35))
	# 左柱阻挡
	_add_rect(body, Vector2(1608, 355), Vector2(16, 60))
	# 右柱阻挡
	_add_rect(body, Vector2(1720, 355), Vector2(16, 60))

	# D. 西北角岩岸池塘与瀑布水域阻挡 (x: 192, y: 32)
	# 瀑布岩壁 (192..360, 32..130)
	_add_rect(body, Vector2(276, 80), Vector2(170, 100))
	# 池塘深水区 (留出码头 416, 288 可供登临)
	_add_rect(body, Vector2(300, 240), Vector2(220, 180))

	# E. 庭院内部木栅栏阻挡 (y: 224, 中央留出宽畅门扉通道 x: 798..877 供角色无阻碍通行)
	# 西段栅栏阻挡 (x: 525..798)
	_add_rect(body, Vector2(661.5, 235), Vector2(273, 20))
	# 东段栅栏阻挡 (x: 877..1142, 紧密连接农舍左山墙，绝不穿入屋内)
	_add_rect(body, Vector2(1009.5, 235), Vector2(265, 20))

	# F. 树木根部阻挡 (精准阻挡脚底树干触地点，半径 8.5~11px，保证林间穿行平滑不卡人)
	for t in trees:
		var foot_x = t["x"] + t["w"] * 0.5
		var foot_y = t["y"] + t["h"] - 12.0
		var r = 11.0 if t["w"] > 140 else 8.5
		_add_circle(body, Vector2(foot_x, foot_y), r)

	# G. 树桩阻挡 (留出适当通过余量)
	for s in stumps:
		var cx = s["x"] + s["w"] * 0.5
		var cy = s["y"] + s["h"] * 0.5 + 4.0
		_add_circle(body, Vector2(cx, cy), 13.0)

	# H. 倒木长椅阻挡
	for b in benches:
		var cx = b["x"] + b["w"] * 0.5
		var cy = b["y"] + b["h"] * 0.5 + 2.0
		_add_rect(body, Vector2(cx, cy), Vector2(b["w"] * 0.75, 14.0))

	# I. 院内石井阻挡 (底部圆形基座)
	for w in wells:
		var cx = w["x"] + w["w"] * 0.5
		var cy = w["y"] + w["h"] - 18.0
		_add_circle(body, Vector2(cx, cy), 19.0)

static func _add_rect(parent: Node2D, center: Vector2, size: Vector2) -> void:
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	col.shape = shape
	col.position = center
	parent.add_child(col)

static func _add_circle(parent: Node2D, center: Vector2, radius: float) -> void:
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	col.shape = shape
	col.position = center
	parent.add_child(col)
