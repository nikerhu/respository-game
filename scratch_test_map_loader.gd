@tool
class_name MapLoader
extends Node2D

## =============================================================================
## Godot 4 像素地图自动加载器 (MapLoader)
## 配套工具：E:\游戏开发\组件工具
## 支持在 Godot 编辑器内（@tool）一键构建地图节点，或在游戏运行时动态解析加载
## =============================================================================

@export_group("地图配置")
## 地图 JSON 配置文件路径 (由组件工具导出)
@export_file("*.json") var map_json_path: String = "":
	set(val):
		map_json_path = val

## 资源基础目录前缀 (若 JSON 中为相对路径，可在此指定前缀，例如 "res://assets/tiles/")
@export var asset_base_path: String = "res://":
	set(val):
		asset_base_path = val

## 是否在 _ready() 中自动加载地图
@export var auto_load_on_ready: bool = true

## 是否在加载新地图前清空当前子节点
@export var clear_on_load: bool = true

## 是否强制设置贴图为最近邻过滤 (Nearest，保持像素边缘锐利)
@export var force_nearest_filter: bool = true

@export_group("编辑器操作")
## 点击此项可直接在编辑器视口中生成地图
@export var generate_now: bool = false:
	set(val):
		if val:
			generate_now = false
			load_map(map_json_path)

## 点击此项可一键清空编辑器中已生成的地图节点
@export var clear_now: bool = false:
	set(val):
		if val:
			clear_now = false
			_clear_map_nodes()

func _ready() -> void:
	if not Engine.is_editor_hint() and auto_load_on_ready:
		if map_json_path != "":
			load_map(map_json_path)

## 加载并构建地图
func load_map(file_path: String = "") -> bool:
	if file_path == "":
		file_path = map_json_path
	if file_path == "":
		push_warning("[MapLoader] 未指定 map_json_path！")
		return false
	
	if not FileAccess.file_exists(file_path):
		push_error("[MapLoader] 找不到地图文件: %s" % file_path)
		return false
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		push_error("[MapLoader] 无法读取文件: %s" % file_path)
		return false
	
	var json_text = file.get_as_text()
	file.close()
	
	var test_json_conv = JSON.new()
	var error = test_json_conv.parse(json_text)
	if error != OK:
		push_error("[MapLoader] JSON 解析失败: %s" % test_json_conv.get_error_message())
		return false
	
	var map_data = test_json_conv.data
	if not (map_data is Dictionary):
		push_error("[MapLoader] 地图数据格式无效，应为 JSON Object")
		return false
	
	return build_map_from_dict(map_data)

## 根据解析好的字典数据构建场景节点树
func build_map_from_dict(data: Dictionary) -> bool:
	if clear_on_load:
		_clear_map_nodes()
	
	# 设置根节点 Y-Sort
	self.y_sort_enabled = data.get("y_sort_enabled", true)
	
	var layers_info: Array = data.get("layers", [
		{"id": 0, "name": "Ground", "y_sort": false},
		{"id": 1, "name": "Path", "y_sort": false},
		{"id": 2, "name": "Props", "y_sort": true},
		{"id": 3, "name": "Canopy", "y_sort": false}
	])
	
	# 创建或获取图层容器节点
	var layer_nodes: Dictionary = {}
	for layer_cfg in layers_info:
		var layer_id = int(layer_cfg.get("id", 0))
		var layer_name = str(layer_cfg.get("name", "Layer_%d" % layer_id))
		var is_y_sort = bool(layer_cfg.get("y_sort", false))
		
		var l_node = Node2D.new()
		l_node.name = layer_name
		l_node.y_sort_enabled = is_y_sort
		add_child(l_node)
		if Engine.is_editor_hint():
			l_node.owner = get_tree().edited_scene_root if get_tree() else self
		layer_nodes[layer_id] = l_node
	
	var objects: Array = data.get("objects", [])
	var loaded_textures: Dictionary = {}
	var success_count = 0
	
	for obj in objects:
		var layer_id = int(obj.get("layer", 0))
		var parent_node: Node2D = layer_nodes.get(layer_id, self)
		
		var res_path: String = obj.get("res_path", "")
		if res_path == "":
			res_path = obj.get("file_name", "")
		
		# 尝试处理路径前缀
		var full_res_path = res_path
		if not full_res_path.begins_with("res://"):
			full_res_path = asset_base_path.path_join(res_path)
		
		var tex: Texture2D = null
		if loaded_textures.has(full_res_path):
			tex = loaded_textures[full_res_path]
		else:
			if ResourceLoader.exists(full_res_path):
				tex = load(full_res_path)
				loaded_textures[full_res_path] = tex
			else:
				# 降级尝试：如果带了相对路径，去掉目录只按文件名在 asset_base_path 匹配
				var fallback_path = asset_base_path.path_join(res_path.get_file())
				if ResourceLoader.exists(fallback_path):
					tex = load(fallback_path)
					loaded_textures[full_res_path] = tex
				else:
					push_warning("[MapLoader] 无法找到贴图资源: %s (尝试过: %s)" % [full_res_path, fallback_path])
		
		var sprite = Sprite2D.new()
		sprite.name = obj.get("name", "Item_%d" % success_count).replace(" ", "_").replace(".", "_")
		if tex:
			sprite.texture = tex
		
		# 位置
		var pos_x = float(obj.get("x", 0.0))
		var pos_y = float(obj.get("y", 0.0))
		sprite.position = Vector2(pos_x, pos_y)
		
		# 缩放、旋转与翻转
		var scale_x = float(obj.get("scale_x", 1.0))
		var scale_y = float(obj.get("scale_y", 1.0))
		sprite.scale = Vector2(scale_x, scale_y)
		sprite.rotation_degrees = float(obj.get("rotation", 0.0))
		sprite.flip_h = bool(obj.get("flip_h", false))
		sprite.flip_v = bool(obj.get("flip_v", false))
		
		# 锚点对齐方式 (centered)
		sprite.centered = bool(obj.get("centered", false))
		
		# Z-Index
		if obj.has("z_index"):
			sprite.z_index = int(obj["z_index"])
		
		# 像素抗锯齿过滤
		if force_nearest_filter:
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		
		parent_node.add_child(sprite)
		if Engine.is_editor_hint():
			sprite.owner = get_tree().edited_scene_root if get_tree() else self
		
		success_count += 1
	
	print("[MapLoader] 地图构建完成！共加载 %d 个组件，涉及 %d 个图层。" % [success_count, layer_nodes.size()])
	return true

## 清空由 MapLoader 生成的子节点
func _clear_map_nodes() -> void:
	for child in get_children():
		child.queue_free()
