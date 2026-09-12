extends Node

# 游戏运行时全局状态与角色 DIY 数据
signal objective_changed(text: String)

var player_name: String = "阿山"
var gender: String = "male" # female / male
var farm_name: String = "古文村农场"
var favorite_thing: String = "田园生活"
var animal_preference: String = "cat" # cat / dog
var skip_intro: bool = false

# DIY 组件配置 (8项完整参数)
var skin_id: int = 0
var hair_id: int = 0
var hair_color_id: int = 0
var shirt_id: int = 0
var shirt_color_id: int = 0
var pants_id: int = 0
var pants_color_id: int = 0
var accessory_id: int = 0

# 选项预设直接绑定至 CharacterCustomizer
var SKIN_OPTIONS: Array:
	get: return CharacterCustomizer.SKIN_PALETTES

var HAIR_OPTIONS: Array:
	get: return CharacterCustomizer.get_hair_styles(gender)

var HAIR_COLOR_OPTIONS: Array:
	get: return CharacterCustomizer.HAIR_PALETTES

var SHIRT_OPTIONS: Array:
	get: return CharacterCustomizer.SHIRT_STYLES

var SHIRT_COLOR_OPTIONS: Array:
	get: return CharacterCustomizer.SHIRT_PALETTES

var PANTS_OPTIONS: Array:
	get: return CharacterCustomizer.PANTS_STYLES

var PANTS_COLOR_OPTIONS: Array:
	get: return CharacterCustomizer.PANTS_PALETTES

var ACCESSORY_OPTIONS: Array:
	get: return CharacterCustomizer.ACCESSORY_STYLES

var player_sheet_path: String = "res://assets/sprites/player/player_sprite_sheet.png"
var player_frames_path: String = "res://assets/sprites/player/player_sprite_frames.tres"
var objective: String = "找到自己的家。"
var father_talk_finished: bool = false

# 经济与背包
signal money_changed(new_amount: int)
var money: int = 500 # 初始赠予 500 文铜钱
var inventory: InventoryManager = InventoryManager.new()

# 村务任务完成记录 (quest_id -> bool)
var completed_quests: Dictionary = {}

func add_money(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if amount <= 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true

func start_custom_session(
	p_name: String,
	p_gender: String,
	p_farm: String,
	p_favorite: String,
	p_animal: String,
	p_skin: int,
	p_hair: int,
	p_hair_col: int,
	p_shirt: int,
	p_shirt_col: int,
	p_pants: int,
	p_pants_col: int,
	p_accessory: int,
	p_skip_intro: bool
) -> void:
	player_name = p_name.strip_edges()
	if player_name.is_empty():
		player_name = "阿山"
	gender = p_gender
	farm_name = p_farm.strip_edges()
	if farm_name.is_empty():
		farm_name = "古文村农场"
	favorite_thing = p_favorite.strip_edges()
	if favorite_thing.is_empty():
		favorite_thing = "田园生活"
	animal_preference = p_animal
	skin_id = p_skin
	hair_id = p_hair
	hair_color_id = p_hair_col
	shirt_id = p_shirt
	shirt_color_id = p_shirt_col
	pants_id = p_pants
	pants_color_id = p_pants_col
	accessory_id = p_accessory
	skip_intro = p_skip_intro

	father_talk_finished = false
	set_objective("沿着村路找到自己的家，靠近门口按 E 进入。")

func start_new_session(name_value: String, gender_value: String = "male") -> void:
	start_custom_session(name_value, gender_value, "古文村农场", "田园生活", "cat", 0, 0, 0, 0, 0, 0, 0, 0, false)

func set_objective(text: String) -> void:
	objective = text
	objective_changed.emit(text)

func get_custom_player_frames() -> SpriteFrames:
	return CharacterCustomizer.generate_player_frames(
		skin_id, hair_id, hair_color_id,
		shirt_id, shirt_color_id,
		pants_id, pants_color_id,
		accessory_id,
		gender
	)

