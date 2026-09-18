class_name FarmTree
extends StaticBody2D

# 树木实体脚本
# 支持树种外观切换、半透明遮挡、砍伐受击摇晃与木材掉落

@export var tree_type: String = "oak" # round, ginkgo, maple, red_maple, peach, pine, oak
@export var max_health: int = 5
var current_health: int = 5
var is_chopped: bool = false
var fade_tween: Tween = null

@onready var crown_sprite: Sprite2D = $CrownSprite
@onready var shadow_sprite: Sprite2D = $ShadowSprite
@onready var occlusion_area: Area2D = $OcclusionArea

const TREE_TEXTURES: Dictionary = {
	"round": "res://assets/tiles/decor_village/tree_stardew_round.png",
	"ginkgo": "res://assets/tiles/decor_village/tree_stardew_ginkgo.png",
	"maple": "res://assets/tiles/decor_village/tree_stardew_maple.png",
	"red_maple": "res://assets/tiles/decor_village/tree_stardew_red_maple.png",
	"peach": "res://assets/tiles/decor_village/tree_stardew_refined_peach.png",
	"pine": "res://assets/tiles/decor_village/tree_stardew_pine.png",
	"oak": "res://assets/tiles/decor_village/tree_stardew_oak.png"
}

func _ready() -> void:
	y_sort_enabled = false # 铁律一：实体内部严禁开启y_sort_enabled
	add_to_group("farm_trees")
	current_health = max_health
	update_texture()
	if occlusion_area:
		occlusion_area.collision_layer = 0
		occlusion_area.collision_mask = 1
		occlusion_area.body_entered.connect(_on_occlusion_body_entered)
		occlusion_area.body_exited.connect(_on_occlusion_body_exited)

func update_texture() -> void:
	if not crown_sprite:
		return
	var path: String = TREE_TEXTURES.get(tree_type, TREE_TEXTURES["oak"])
	if ResourceLoader.exists(path):
		crown_sprite.texture = load(path)

func _on_occlusion_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D or body.name == "Player":
		if fade_tween and is_instance_valid(fade_tween):
			fade_tween.kill()
		fade_tween = create_tween()
		fade_tween.tween_property(crown_sprite, "modulate:a", 0.45, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_occlusion_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D or body.name == "Player":
		if fade_tween and is_instance_valid(fade_tween):
			fade_tween.kill()
		fade_tween = create_tween()
		fade_tween.tween_property(crown_sprite, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func hit(damage: int = 1) -> void:
	if is_chopped:
		return
	current_health -= damage
	shake()
	if AudioManager:
		AudioManager.play_chop()
		
	if current_health <= 0:
		fall_and_drop()

func shake() -> void:
	var tween := create_tween()
	tween.tween_property(crown_sprite, "rotation_degrees", 4.0, 0.05)
	tween.tween_property(crown_sprite, "rotation_degrees", -4.0, 0.05)
	tween.tween_property(crown_sprite, "rotation_degrees", 2.0, 0.05)
	tween.tween_property(crown_sprite, "rotation_degrees", 0.0, 0.05)

func fall_and_drop() -> void:
	is_chopped = true
	if EventBus:
		EventBus.tree_chopped.emit(global_position, tree_type)
	var tween := create_tween()
	tween.tween_property(crown_sprite, "modulate:a", 0.0, 0.35)
	tween.tween_callback(func():
		queue_free()
	)
