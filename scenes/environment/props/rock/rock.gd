class_name FarmRock
extends StaticBody2D

# 矿石/石头道具脚本
# 支持镐子开采、耐久度与碎石掉落

@export var rock_type: String = "stone" # stone, basalt, boulder
@export var max_health: int = 3
var current_health: int = 3
var is_broken: bool = false

@onready var sprite: Sprite2D = $Sprite2D

const ROCK_TEXTURES = {
	"stone": "res://assets/tiles/decor_village/stardew_field_stone.png",
	"stone_1": "res://assets/tiles/decor_village/stardew_field_stone_1.png",
	"stone_2": "res://assets/tiles/decor_village/stardew_field_stone_2.png",
	"stone_3": "res://assets/tiles/decor_village/stardew_field_stone_3.png",
	"stone_4": "res://assets/tiles/decor_village/stardew_field_stone_4.png",
	"boulder": "res://assets/tiles/terrain_farm/boulder_large.png",
	"boulder_moss": "res://assets/tiles/terrain_farm/boulder_large_moss.png",
	"boulder_round": "res://assets/tiles/terrain_farm/boulder_large_round.png",
	"basalt": "res://assets/tiles/decor_village/stardew_basalt_rock.png",
	"basalt_cluster": "res://assets/tiles/decor_village/stardew_basalt_cluster.png"
}

func _ready() -> void:
	current_health = max_health
	if ROCK_TEXTURES.has(rock_type) and sprite:
		var tex = load(ROCK_TEXTURES[rock_type])
		if tex:
			sprite.texture = tex
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func hit(damage: int = 1) -> void:
	if is_broken:
		return
	current_health -= damage
	shake()
	if AudioManager:
		AudioManager.play_mine()
		
	if current_health <= 0:
		break_rock()

func shake() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "position:x", 3.0, 0.04)
	tween.tween_property(sprite, "position:x", -3.0, 0.04)
	tween.tween_property(sprite, "position:x", 0.0, 0.04)

func break_rock() -> void:
	is_broken = true
	if EventBus:
		EventBus.rock_mined.emit(global_position, rock_type)
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.25)
	tween.tween_callback(queue_free)
