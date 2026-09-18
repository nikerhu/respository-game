@warning_ignore("unused_parameter")
extends Node

# 游戏总控管理器 (GameManager)
# 统一管理时间日历、气候季节、玩家运行时数据、经济系统与任务状态
# 保持对原有 GameState 的 100% 兼容

signal objective_changed(text: String)
signal money_changed(new_amount: int)
signal time_changed(hour: int, minute: int)
signal day_advanced(day: int, season: String, year: int)

# 角色形象预设
const CHARACTER_PRESETS: Array[Dictionary] = [
	{
		"id": "male_1",
		"default_name": "阿山",
		"gender": "male",
		"role_label": "男主角",
		"title": "阳光青年",
		"tag": "棕发条纹衫 · 质朴沉稳",
		"desc": "失业归乡的青年大学生，性格坚毅踏实，带着重新开始的决心回到乡村。",
		"avatar_path": "res://assets/sprites/player/presets/male_1/avatar.png",
		"frames_path": "res://assets/sprites/player/presets/male_1/player_sprite_frames.tres",
		"sheet_path": "res://assets/sprites/player/presets/male_1/player_sprite_sheet.png"
	},
	{
		"id": "female_1",
		"default_name": "小禾",
		"gender": "female",
		"role_label": "女主角",
		"title": "田园少女",
		"tag": "双马尾黑裙 · 灵动坚韧",
		"desc": "返乡创业的坚韧少女，热爱田野与自然，性格活泼敏锐，善于打理庄稼。",
		"avatar_path": "res://assets/sprites/player/presets/female_1/avatar.png",
		"frames_path": "res://assets/sprites/player/presets/female_1/player_sprite_frames.tres",
		"sheet_path": "res://assets/sprites/player/presets/female_1/player_sprite_sheet.png"
	}
]

# 玩家角色档案数据
var selected_preset_index: int = 0
var player_name: String = "阿山"
var gender: String = "male"
var farm_name: String = "古文村农场"
var favorite_thing: String = "田园生活"
var animal_preference: String = "cat"
var skip_intro: bool = false

var player_avatar_path: String = "res://assets/sprites/player/presets/male_1/avatar.png"
var player_sheet_path: String = "res://assets/sprites/player/presets/male_1/player_sprite_sheet.png"
var player_frames_path: String = "res://assets/sprites/player/presets/male_1/player_sprite_frames.tres"
var objective: String = "找到自己的家。"
var father_talk_finished: bool = false

# 玩家数值状态
var stamina: float = 270.0
var max_stamina: float = 270.0
var health: float = 100.0
var max_health: float = 100.0

# 经济与背包
var money: int = 500
var inventory: RefCounted = preload("res://scripts/utils/inventory_manager.gd").new()

# 时间与历法系统 (星露谷规则: 每天 6:00 到 26:00 即凌晨 2:00, 每年四季, 每季28天)
var current_year: int = 1
var current_season_idx: int = 0
const SEASONS: Array[String] = ["春季", "夏季", "秋季", "冬季"]
var current_day: int = 1
var current_hour: int = 6
var current_minute: int = 0
var time_speed: float = 0.7 # 真实秒数对应的游戏时间流速
var is_time_paused: bool = false

# 任务进度字典
var completed_quests: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if is_time_paused:
		return
	# 时间递进逻辑由定时器或外部平滑更新
	pass

func add_money(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	money_changed.emit(money)
	if EventBus:
		EventBus.money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if amount <= 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	if EventBus:
		EventBus.money_changed.emit(money)
	return true

func consume_stamina(amount: float) -> bool:
	if stamina < amount:
		return false
	stamina = maxf(0.0, stamina - amount)
	if EventBus:
		EventBus.stamina_changed.emit(stamina, max_stamina)
	return true

func restore_stamina(amount: float) -> void:
	stamina = minf(max_stamina, stamina + amount)
	if EventBus:
		EventBus.stamina_changed.emit(stamina, max_stamina)

var _is_syncing: bool = false
func _sync_to_peer_singleton(method: String, args: Array) -> void:
	if _is_syncing:
		return
	_is_syncing = true
	var tree := get_tree()
	if tree and tree.root:
		var peer_gm = tree.root.get_node_or_null("GameManager")
		if peer_gm and peer_gm != self and peer_gm.has_method(method):
			peer_gm.callv(method, args)
		var peer_gs = tree.root.get_node_or_null("GameState")
		if peer_gs and peer_gs != self and peer_gs.has_method(method):
			peer_gs.callv(method, args)
	_is_syncing = false

func set_preset(idx: int) -> void:
	if idx < 0 or idx >= CHARACTER_PRESETS.size():
		idx = 0
	selected_preset_index = idx
	var p: Dictionary = CHARACTER_PRESETS[selected_preset_index]
	gender = str(p.get("gender", "male"))
	player_avatar_path = str(p.get("avatar_path", ""))
	player_sheet_path = str(p.get("sheet_path", ""))
	player_frames_path = str(p.get("frames_path", ""))
	_sync_to_peer_singleton("set_preset", [idx])

func start_custom_session(
	p_name: String,
	p_gender: String,
	p_farm: String = "古文村农场",
	p_favorite: String = "田园生活",
	p_animal: String = "cat",
	p_skin: int = 0,
	p_hair: int = 0,
	p_hair_col: int = 0,
	p_shirt: int = 0,
	p_shirt_col: int = 0,
	p_pants: int = 0,
	p_pants_col: int = 0,
	p_accessory: int = 0,
	p_skip_intro: bool = false
) -> void:
	gender = p_gender
	selected_preset_index = 1 if gender == "female" else 0
	var preset: Dictionary = CHARACTER_PRESETS[selected_preset_index]

	player_name = p_name.strip_edges()
	if player_name.is_empty():
		player_name = str(preset.get("default_name", "阿山"))

	farm_name = p_farm.strip_edges()
	if farm_name.is_empty():
		farm_name = "古文村农场"

	favorite_thing = p_favorite.strip_edges()
	if favorite_thing.is_empty():
		favorite_thing = "田园生活"

	animal_preference = p_animal
	skip_intro = p_skip_intro

	player_avatar_path = str(preset.get("avatar_path", ""))
	player_sheet_path = str(preset.get("sheet_path", ""))
	player_frames_path = str(preset.get("frames_path", ""))

	father_talk_finished = false
	set_objective("沿着村路找到自己的家，靠近门口按 E 进入。")
	_sync_to_peer_singleton("start_custom_session", [
		p_name, p_gender, p_farm, p_favorite, p_animal,
		p_skin, p_hair, p_hair_col, p_shirt, p_shirt_col,
		p_pants, p_pants_col, p_accessory, p_skip_intro
	])

func start_new_session(name_value: String, gender_value: String = "male") -> void:
	start_custom_session(name_value, gender_value, "古文村农场", "田园生活", "cat", 0, 0, 0, 0, 0, 0, 0, 0, false)

func set_objective(text: String) -> void:
	objective = text
	objective_changed.emit(text)

func get_custom_player_frames() -> SpriteFrames:
	var idx := selected_preset_index
	if idx < 0 or idx >= CHARACTER_PRESETS.size():
		idx = 1 if gender == "female" else 0
	var p: Dictionary = CHARACTER_PRESETS[idx]
	var path: String = str(p.get("frames_path", ""))
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is SpriteFrames:
			return res
	return load("res://assets/sprites/player/presets/male_1/player_sprite_frames.tres")

func get_current_preset() -> Dictionary:
	var idx := selected_preset_index
	if idx < 0 or idx >= CHARACTER_PRESETS.size():
		idx = 1 if gender == "female" else 0
	return CHARACTER_PRESETS[idx]

func get_current_season() -> String:
	return SEASONS[current_season_idx]
